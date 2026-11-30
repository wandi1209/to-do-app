import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/recurrence.dart';
import 'package:to_do_app/models/todo.dart';

void main() {
  final today = DateTime(2026, 9, 20);

  group('Recurrence', () {
    test('fromId round-trips and falls back to none', () {
      for (final value in Recurrence.values) {
        expect(Recurrence.fromId(value.id), value);
      }
      expect(Recurrence.fromId('weekly-ish'), Recurrence.none);
      expect(Recurrence.fromId(null), Recurrence.none);
    });

    test('ids match what firestore.rules allows', () {
      expect(Recurrence.ids, ['none', 'daily', 'weekly', 'monthly']);
    });
  });

  group('Todo.repeatsOnCompletion', () {
    test('needs both a recurrence and a deadline', () {
      expect(
        const Todo(id: 'a', title: 'x', repeat: Recurrence.weekly)
            .repeatsOnCompletion,
        isFalse,
      );
      expect(
        Todo(id: 'a', title: 'x', deadline: today).repeatsOnCompletion,
        isFalse,
      );
      expect(
        Todo(
          id: 'a',
          title: 'x',
          repeat: Recurrence.weekly,
          deadline: today,
        ).repeatsOnCompletion,
        isTrue,
      );
    });
  });

  group('nextDeadline', () {
    test('is null without a recurrence or a deadline', () {
      expect(nextDeadline(Recurrence.none, today, notBefore: today), isNull);
      expect(nextDeadline(Recurrence.weekly, null, notBefore: today), isNull);
    });

    test('steps by day, week and month', () {
      expect(
        nextDeadline(Recurrence.daily, today, notBefore: today),
        DateTime(2026, 9, 21),
      );
      expect(
        nextDeadline(Recurrence.weekly, today, notBefore: today),
        DateTime(2026, 9, 27),
      );
      expect(
        nextDeadline(Recurrence.monthly, today, notBefore: today),
        DateTime(2026, 10, 20),
      );
    });

    test('catches up past an overdue deadline instead of staying behind', () {
      // Weekly task due three weeks ago, finished today.
      final result = nextDeadline(
        Recurrence.weekly,
        DateTime(2026, 8, 30),
        notBefore: today,
      );

      expect(result, DateTime(2026, 9, 20));
      expect(result!.isBefore(today), isFalse);
    });

    test('clamps to the last day when the next month is shorter', () {
      expect(
        nextDeadline(
          Recurrence.monthly,
          DateTime(2026, 1, 31),
          notBefore: DateTime(2026, 1, 31),
        ),
        DateTime(2026, 2, 28),
      );
    });

    test('rolls over the year boundary', () {
      expect(
        nextDeadline(
          Recurrence.monthly,
          DateTime(2026, 12, 15),
          notBefore: DateTime(2026, 12, 15),
        ),
        DateTime(2027, 1, 15),
      );
    });

    test('ignores the time of day on the deadline', () {
      expect(
        nextDeadline(
          Recurrence.daily,
          DateTime(2026, 9, 20, 23, 30),
          notBefore: today,
        ),
        DateTime(2026, 9, 21),
      );
    });
  });
}
