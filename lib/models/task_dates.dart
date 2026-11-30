const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Strips the time so two deadlines on the same day always compare equal.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// A short, human label for a deadline. Formatted by hand rather than pulling
/// in intl: the app needs exactly one date format.
String formatDeadline(DateTime deadline, {DateTime? now}) {
  final today = dateOnly(now ?? DateTime.now());
  final day = dateOnly(deadline);
  final delta = day.difference(today).inDays;

  if (delta == 0) return 'Today';
  if (delta == 1) return 'Tomorrow';
  if (delta == -1) return 'Yesterday';

  final month = _months[day.month - 1];
  return day.year == today.year
      ? '${day.day} $month'
      : '${day.day} $month ${day.year}';
}

bool isOverdue(DateTime deadline, {DateTime? now}) =>
    dateOnly(deadline).isBefore(dateOnly(now ?? DateTime.now()));

/// When to remind about [deadline], or null when there is nothing left to
/// schedule: no deadline, or the chosen slot has already passed.
DateTime? reminderTimeFor(
  DateTime? deadline, {
  required int daysBefore,
  required int hour,
  DateTime? now,
}) {
  if (deadline == null) return null;

  final day = dateOnly(deadline).subtract(Duration(days: daysBefore));
  final fireAt = DateTime(day.year, day.month, day.day, hour);

  return fireAt.isAfter(now ?? DateTime.now()) ? fireAt : null;
}
