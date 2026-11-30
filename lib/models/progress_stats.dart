import 'task_dates.dart';
import 'todo.dart';

class ProgressStats {
  const ProgressStats({
    required this.doneToday,
    required this.doneThisWeek,
    required this.streakDays,
    required this.lastSevenDays,
  });

  final int doneToday;

  /// The rolling seven days ending today, not a calendar week.
  final int doneThisWeek;

  /// Consecutive days with at least one completion. Today counts if anything
  /// is done; if not, the streak is measured to yesterday so an unfinished
  /// day does not read as a broken one until it is actually over.
  final int streakDays;

  /// Oldest first, seven entries, ending today.
  final List<int> lastSevenDays;

  int get bestDay =>
      lastSevenDays.isEmpty ? 0 : lastSevenDays.reduce((a, b) => a > b ? a : b);
}

ProgressStats computeProgress(List<Todo> todos, {DateTime? now}) {
  final today = dateOnly(now ?? DateTime.now());

  final perDay = <DateTime, int>{};
  for (final todo in todos) {
    final completedAt = todo.completedAt;
    if (completedAt == null) continue;
    final day = dateOnly(completedAt);
    perDay[day] = (perDay[day] ?? 0) + 1;
  }

  final lastSeven = <int>[
    for (var i = 6; i >= 0; i--)
      perDay[today.subtract(Duration(days: i))] ?? 0,
  ];

  var streak = 0;
  // Start at today when it has a completion, otherwise at yesterday.
  var cursor = (perDay[today] ?? 0) > 0
      ? today
      : today.subtract(const Duration(days: 1));
  while ((perDay[cursor] ?? 0) > 0) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  return ProgressStats(
    doneToday: perDay[today] ?? 0,
    doneThisWeek: lastSeven.fold(0, (sum, n) => sum + n),
    streakDays: streak,
    lastSevenDays: lastSeven,
  );
}
