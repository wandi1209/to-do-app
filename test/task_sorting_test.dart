import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/task_sorting.dart';
import 'package:to_do_app/models/task_status.dart';
import 'package:to_do_app/models/todo.dart';

void main() {
  final now = DateTime(2026, 9, 20, 10);

  Todo task(
    String id, {
    DateTime? due,
    DateTime? created,
    TaskStatus status = TaskStatus.todo,
  }) =>
      Todo(
        id: id,
        title: id,
        status: status,
        deadline: due,
        createdAt: created ?? DateTime(2026, 9, 1),
      );

  group('sortForBoard', () {
    test('soonest deadline comes first', () {
      final sorted = sortForBoard([
        task('later', due: DateTime(2026, 10, 5)),
        task('soon', due: DateTime(2026, 9, 21)),
      ]);

      expect(sorted.map((t) => t.id), ['soon', 'later']);
    });

    test('overdue sits above everything', () {
      final sorted = sortForBoard([
        task('today', due: DateTime(2026, 9, 20)),
        task('late', due: DateTime(2026, 9, 12)),
      ]);

      expect(sorted.first.id, 'late');
    });

    test('dated tasks come before undated ones', () {
      final sorted = sortForBoard([
        task('undated', created: DateTime(2026, 9, 19)),
        task('dated', due: DateTime(2026, 12, 1)),
      ]);

      expect(sorted.map((t) => t.id), ['dated', 'undated']);
    });

    test('undated tasks keep newest-first order', () {
      final sorted = sortForBoard([
        task('old', created: DateTime(2026, 9, 1)),
        task('new', created: DateTime(2026, 9, 19)),
      ]);

      expect(sorted.map((t) => t.id), ['new', 'old']);
    });

    test('the time of day does not affect deadline order', () {
      final sorted = sortForBoard([
        task('b', due: DateTime(2026, 9, 21, 1), created: DateTime(2026, 9, 1)),
        task('a', due: DateTime(2026, 9, 21, 23), created: DateTime(2026, 9, 5)),
      ]);

      // Same day, so the newer task wins the tie.
      expect(sorted.map((t) => t.id), ['a', 'b']);
    });

    test('leaves the input list alone', () {
      final input = [task('a'), task('b')];
      sortForBoard(input);
      expect(input.map((t) => t.id), ['a', 'b']);
    });
  });

  group('dueBuckets', () {
    test('splits overdue, today and tomorrow', () {
      final buckets = dueBuckets([
        task('late', due: DateTime(2026, 9, 18)),
        task('now', due: DateTime(2026, 9, 20)),
        task('next', due: DateTime(2026, 9, 21)),
      ], now: now);

      expect(buckets[DueBucket.overdue]!.single.id, 'late');
      expect(buckets[DueBucket.today]!.single.id, 'now');
      expect(buckets[DueBucket.tomorrow]!.single.id, 'next');
    });

    test('ignores anything further out than tomorrow', () {
      final buckets = dueBuckets([
        task('far', due: DateTime(2026, 9, 25)),
      ], now: now);

      expect(buckets, isEmpty);
    });

    test('ignores undated, done and archived tasks', () {
      final buckets = dueBuckets([
        task('undated'),
        task('finished', due: DateTime(2026, 9, 18), status: TaskStatus.done),
        task('filed', due: DateTime(2026, 9, 18), status: TaskStatus.archived),
      ], now: now);

      expect(buckets, isEmpty);
    });

    test('empty buckets are dropped rather than left blank', () {
      final buckets = dueBuckets([
        task('now', due: DateTime(2026, 9, 20)),
      ], now: now);

      expect(buckets.keys, [DueBucket.today]);
    });
  });
}
