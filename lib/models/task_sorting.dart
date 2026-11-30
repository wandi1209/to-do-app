import 'task_dates.dart';
import 'task_status.dart';
import 'todo.dart';

/// Board order: deadlines first, soonest at the top, then everything undated
/// by newest. Creation time alone would bury a task due tomorrow under one
/// due next month simply because it was written down later.
List<Todo> sortForBoard(List<Todo> todos) {
  final sorted = [...todos];
  sorted.sort((a, b) {
    final aDue = a.deadline;
    final bDue = b.deadline;

    if (aDue != null && bDue != null) {
      final byDate = dateOnly(aDue).compareTo(dateOnly(bDue));
      if (byDate != 0) return byDate;
      return _byNewest(a, b);
    }
    if (aDue != null) return -1;
    if (bDue != null) return 1;
    return _byNewest(a, b);
  });
  return sorted;
}

int _byNewest(Todo a, Todo b) {
  final aAt = a.createdAt;
  final bAt = b.createdAt;
  if (aAt == null && bAt == null) return 0;
  // A task still awaiting its server timestamp is the one just added.
  if (aAt == null) return -1;
  if (bAt == null) return 1;
  return bAt.compareTo(aAt);
}

enum DueBucket {
  overdue('Overdue'),
  today('Today'),
  tomorrow('Tomorrow');

  const DueBucket(this.label);
  final String label;
}

/// Groups the tasks worth acting on now. Anything further out than tomorrow
/// is not yet due, and finished work is not due at all.
Map<DueBucket, List<Todo>> dueBuckets(List<Todo> todos, {DateTime? now}) {
  final today = dateOnly(now ?? DateTime.now());
  final tomorrow = today.add(const Duration(days: 1));

  final buckets = <DueBucket, List<Todo>>{
    for (final bucket in DueBucket.values) bucket: <Todo>[],
  };

  for (final todo in sortForBoard(todos)) {
    final deadline = todo.deadline;
    if (deadline == null) continue;
    if (todo.status == TaskStatus.done || todo.status == TaskStatus.archived) {
      continue;
    }

    final day = dateOnly(deadline);
    if (day.isBefore(today)) {
      buckets[DueBucket.overdue]!.add(todo);
    } else if (day == today) {
      buckets[DueBucket.today]!.add(todo);
    } else if (day == tomorrow) {
      buckets[DueBucket.tomorrow]!.add(todo);
    }
  }

  buckets.removeWhere((_, todos) => todos.isEmpty);
  return buckets;
}
