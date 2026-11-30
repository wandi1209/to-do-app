import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/progress_stats.dart';
import 'package:to_do_app/models/task_status.dart';
import 'package:to_do_app/models/todo.dart';

void main() {
  final now = DateTime(2026, 9, 19, 16);

  Todo doneOn(String id, DateTime when) => Todo(
        id: id,
        title: id,
        status: TaskStatus.done,
        completedAt: when,
      );

  group('computeProgress', () {
    test('counts nothing when no task was ever completed', () {
      final stats = computeProgress(
        const [Todo(id: 'a', title: 'x')],
        now: now,
      );

      expect(stats.doneToday, 0);
      expect(stats.doneThisWeek, 0);
      expect(stats.streakDays, 0);
      expect(stats.lastSevenDays, [0, 0, 0, 0, 0, 0, 0]);
    });

    test('counts today regardless of the hour', () {
      final stats = computeProgress(
        [doneOn('a', DateTime(2026, 9, 19, 1)), doneOn('b', now)],
        now: now,
      );

      expect(stats.doneToday, 2);
      expect(stats.lastSevenDays.last, 2);
    });

    test('the seven-day window is oldest first and ends today', () {
      final stats = computeProgress(
        [doneOn('a', DateTime(2026, 9, 13)), doneOn('b', now)],
        now: now,
      );

      expect(stats.lastSevenDays, [1, 0, 0, 0, 0, 0, 1]);
      expect(stats.doneThisWeek, 2);
    });

    test('ignores completions older than the window', () {
      final stats = computeProgress(
        [doneOn('a', DateTime(2026, 9, 1))],
        now: now,
      );

      expect(stats.doneThisWeek, 0);
    });

    test('a streak runs back through consecutive days', () {
      final stats = computeProgress(
        [
          doneOn('a', now),
          doneOn('b', DateTime(2026, 9, 18)),
          doneOn('c', DateTime(2026, 9, 17)),
        ],
        now: now,
      );

      expect(stats.streakDays, 3);
    });

    test('a quiet today does not break a streak yet', () {
      final stats = computeProgress(
        [
          doneOn('b', DateTime(2026, 9, 18)),
          doneOn('c', DateTime(2026, 9, 17)),
        ],
        now: now,
      );

      expect(stats.doneToday, 0);
      expect(stats.streakDays, 2);
    });

    test('a gap does break it', () {
      final stats = computeProgress(
        [doneOn('a', now), doneOn('c', DateTime(2026, 9, 17))],
        now: now,
      );

      expect(stats.streakDays, 1);
    });
  });
}
