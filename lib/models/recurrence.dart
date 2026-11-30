import 'task_dates.dart';

/// How often a task comes back. [id] is what lands in Firestore, so it must
/// stay stable.
enum Recurrence {
  none('none', 'Never'),
  daily('daily', 'Every day'),
  weekly('weekly', 'Every week'),
  monthly('monthly', 'Every month');

  const Recurrence(this.id, this.label);

  final String id;
  final String label;

  bool get repeats => this != Recurrence.none;

  static Recurrence fromId(String? id) {
    for (final value in values) {
      if (value.id == id) return value;
    }
    return Recurrence.none;
  }

  static List<String> get ids => values.map((r) => r.id).toList();
}

/// The deadline of the next occurrence after [deadline].
///
/// Keeps stepping until it lands after [notBefore], so a weekly task finished
/// three weeks late comes back due this week rather than in the past.
DateTime? nextDeadline(
  Recurrence recurrence,
  DateTime? deadline, {
  DateTime? notBefore,
}) {
  if (!recurrence.repeats || deadline == null) return null;

  final floor = dateOnly(notBefore ?? DateTime.now());
  var next = dateOnly(deadline);

  // Bounded so a corrupt date can never spin forever.
  for (var step = 0; step < 1000; step++) {
    next = _advance(recurrence, next);
    if (!next.isBefore(floor) && next != dateOnly(deadline)) return next;
  }
  return next;
}

DateTime _advance(Recurrence recurrence, DateTime from) => switch (recurrence) {
      Recurrence.daily => from.add(const Duration(days: 1)),
      Recurrence.weekly => from.add(const Duration(days: 7)),
      Recurrence.monthly => _addMonth(from),
      Recurrence.none => from,
    };

/// Adds one calendar month, clamping to the last day when the target month is
/// shorter — 31 January repeats on 28 February, not 3 March.
DateTime _addMonth(DateTime from) {
  final month = from.month == 12 ? 1 : from.month + 1;
  final year = from.month == 12 ? from.year + 1 : from.year;
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, from.day < lastDay ? from.day : lastDay);
}
