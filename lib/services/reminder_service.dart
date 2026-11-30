import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder_settings.dart';
import '../models/task_dates.dart';
import '../models/task_status.dart';
import '../models/todo.dart';

const _channel = AndroidNotificationChannel(
  'deadlines',
  'Deadline reminders',
  description: 'The morning before a task is due.',
  importance: Importance.defaultImportance,
);

class ReminderService {
  ReminderService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  /// What the last sync was built from. Every task change used to trigger a
  /// cancelAll plus a reschedule of everything — a burst of platform calls on
  /// the main thread that stalled whatever was animating, most visibly a
  /// bottom sheet trying to close. Deleting a task with no deadline cannot
  /// change the schedule at all, so it should cost nothing.
  String? _signature;
  bool _running = false;

  /// How many reminders are currently armed. A notifier rather than a one-off
  /// read: every screen is built on the first frame, long before the first
  /// sync has run, so a Future captured at build time always reads zero.
  final ValueNotifier<int> scheduledCount = ValueNotifier<int>(0);

  Future<void> init() async {
    if (_ready) return;

    tzdata.initializeTimeZones();
    tz.setLocalLocation(
      tz.getLocation(await FlutterTimezone.getLocalTimezone()),
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(_channel);
    await android?.requestNotificationsPermission();

    _ready = true;
    await _refreshCount();
  }

  /// Rebuilds the whole schedule from the current task list.
  ///
  /// Cancel-all then re-add, rather than diffing: the task list is small, and
  /// a deadline, a status or a title can each change what should be pending.
  /// Reconciling wholesale means the schedule cannot drift out of sync.
  Future<void> sync(List<Todo> todos, ReminderSettings settings) async {
    if (!_ready || _running) return;

    final signature = _signatureFor(todos, settings);
    if (signature == _signature) return;

    _running = true;
    try {
      await _reschedule(todos, settings);
      _signature = signature;
    } finally {
      _running = false;
    }
  }

  /// Only the fields a reminder is built from. A title edit changes the
  /// notification text, so it counts; a status move between Backlog and To Do
  /// does not.
  String _signatureFor(List<Todo> todos, ReminderSettings settings) {
    if (!settings.enabled) return 'off';

    final parts = <String>[
      '${settings.daysBefore}@${settings.hour}',
      for (final todo in todos)
        if (todo.deadline != null &&
            todo.status != TaskStatus.done &&
            todo.status != TaskStatus.archived)
          '${todo.id}|${todo.title}|${todo.deadline!.toIso8601String()}'
              '|${todo.categoryName ?? ''}',
    ]..sort();

    return parts.join(';');
  }

  Future<void> _reschedule(
    List<Todo> todos,
    ReminderSettings settings,
  ) async {
    await _plugin.cancelAll();

    if (!settings.enabled) {
      await _refreshCount();
      return;
    }

    final now = tz.TZDateTime.now(tz.local);

    for (final todo in todos) {
      final when = _fireTimeFor(todo, settings, now);
      if (when == null) continue;

      await _plugin.zonedSchedule(
        id: _idFor(todo.id),
        scheduledDate: when,
        title: todo.title,
        body: todo.hasCategory
            ? '${_dueLabel(settings)} · ${todo.categoryName}'
            : _dueLabel(settings),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'deadlines',
            'Deadline reminders',
            channelDescription: 'The morning before a task is due.',
          ),
        ),
        // Inexact keeps this off the exact-alarm permission, which Android
        // reserves for alarms and timers. A reminder can slide a few minutes.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }

    await _refreshCount();
  }

  Future<void> _refreshCount() async {
    scheduledCount.value =
        (await _plugin.pendingNotificationRequests()).length;
  }

  String _dueLabel(ReminderSettings settings) => switch (settings.daysBefore) {
        0 => 'Due today',
        1 => 'Due tomorrow',
        _ => 'Due in ${settings.daysBefore} days',
      };

  tz.TZDateTime? _fireTimeFor(
    Todo todo,
    ReminderSettings settings,
    tz.TZDateTime now,
  ) {
    // Finished work does not nag.
    if (todo.status == TaskStatus.done || todo.status == TaskStatus.archived) {
      return null;
    }

    final fireAt = reminderTimeFor(
      todo.deadline,
      daysBefore: settings.daysBefore,
      hour: settings.hour,
      now: now,
    );
    if (fireAt == null) return null;

    return tz.TZDateTime(
      tz.local,
      fireAt.year,
      fireAt.month,
      fireAt.day,
      fireAt.hour,
    );
  }

  /// A stable non-negative id per task, so rescheduling replaces rather than
  /// duplicates.
  int _idFor(String todoId) => todoId.hashCode & 0x7fffffff;
}
