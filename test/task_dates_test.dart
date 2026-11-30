import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/task_dates.dart';

void main() {
  final now = DateTime(2026, 9, 19, 14, 30);

  group('formatDeadline', () {
    test('names the days around today', () {
      expect(formatDeadline(DateTime(2026, 9, 19), now: now), 'Today');
      expect(formatDeadline(DateTime(2026, 9, 20), now: now), 'Tomorrow');
      expect(formatDeadline(DateTime(2026, 9, 18), now: now), 'Yesterday');
    });

    test('ignores the time of day', () {
      expect(formatDeadline(DateTime(2026, 9, 19, 23, 59), now: now), 'Today');
    });

    test('drops the year when it matches', () {
      expect(formatDeadline(DateTime(2026, 12, 1), now: now), '1 Dec');
    });

    test('keeps the year when it differs', () {
      expect(formatDeadline(DateTime(2027, 1, 8), now: now), '8 Jan 2027');
    });
  });

  group('reminderTimeFor', () {
    test('fires at 08:00 the morning before', () {
      expect(
        reminderTimeFor(
          DateTime(2026, 9, 25),
          daysBefore: 1,
          hour: 8,
          now: now,
        ),
        DateTime(2026, 9, 24, 8),
      );
    });

    test('is null without a deadline', () {
      expect(
        reminderTimeFor(null, daysBefore: 1, hour: 8, now: now),
        isNull,
      );
    });

    test('is null once the slot has passed', () {
      // Due tomorrow, but this morning's 08:00 is already behind us.
      for (final due in [
        DateTime(2026, 9, 20),
        DateTime(2026, 9, 19),
        DateTime(2026, 9, 1),
      ]) {
        expect(
          reminderTimeFor(due, daysBefore: 1, hour: 8, now: now),
          isNull,
        );
      }
    });

    test('honours a custom lead time and hour', () {
      expect(
        reminderTimeFor(
          DateTime(2026, 9, 25),
          daysBefore: 3,
          hour: 19,
          now: now,
        ),
        DateTime(2026, 9, 22, 19),
      );
    });

    test('zero days before means the morning of the deadline', () {
      expect(
        reminderTimeFor(
          DateTime(2026, 9, 25),
          daysBefore: 0,
          hour: 7,
          now: now,
        ),
        DateTime(2026, 9, 25, 7),
      );
    });

    test('still fires when the slot is later the same day', () {
      final earlyMorning = DateTime(2026, 9, 19, 6);
      expect(
        reminderTimeFor(
          DateTime(2026, 9, 20),
          daysBefore: 1,
          hour: 8,
          now: earlyMorning,
        ),
        DateTime(2026, 9, 19, 8),
      );
    });
  });

  group('isOverdue', () {
    test('is false for today, whatever the clock says', () {
      expect(isOverdue(DateTime(2026, 9, 19, 0, 1), now: now), isFalse);
    });

    test('is true only once the day has passed', () {
      expect(isOverdue(DateTime(2026, 9, 18, 23, 59), now: now), isTrue);
      expect(isOverdue(DateTime(2026, 9, 20), now: now), isFalse);
    });
  });
}
