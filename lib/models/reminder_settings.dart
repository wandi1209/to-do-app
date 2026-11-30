import 'package:equatable/equatable.dart';

class ReminderSettings extends Equatable {
  const ReminderSettings({
    this.enabled = true,
    this.daysBefore = 1,
    this.hour = 8,
  });

  final bool enabled;

  /// 0 means the morning of the deadline itself.
  final int daysBefore;

  /// Hour of day, 0–23. Minutes are not offered: a reminder this coarse does
  /// not earn a second picker.
  final int hour;

  static const defaults = ReminderSettings();
  static const maxDaysBefore = 7;

  factory ReminderSettings.fromMap(Map<String, dynamic>? data) {
    if (data == null) return defaults;
    return ReminderSettings(
      enabled: data['enabled'] as bool? ?? defaults.enabled,
      daysBefore: _clamp(data['daysBefore'], defaults.daysBefore, maxDaysBefore),
      hour: _clamp(data['hour'], defaults.hour, 23),
    );
  }

  static int _clamp(Object? raw, int fallback, int max) {
    final value = raw is int ? raw : null;
    if (value == null || value < 0 || value > max) return fallback;
    return value;
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'enabled': enabled,
        'daysBefore': daysBefore,
        'hour': hour,
      };

  ReminderSettings copyWith({bool? enabled, int? daysBefore, int? hour}) =>
      ReminderSettings(
        enabled: enabled ?? this.enabled,
        daysBefore: daysBefore ?? this.daysBefore,
        hour: hour ?? this.hour,
      );

  String get daysLabel => switch (daysBefore) {
        0 => 'On the day',
        1 => '1 day before',
        _ => '$daysBefore days before',
      };

  String get hourLabel => '${hour.toString().padLeft(2, '0')}:00';

  @override
  List<Object?> get props => [enabled, daysBefore, hour];
}
