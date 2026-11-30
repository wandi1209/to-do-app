import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/task_status.dart';
import 'package:to_do_app/models/todo.dart';

void main() {
  group('Todo', () {
    test('copyWith keeps id and createdAt', () {
      final created = DateTime(2026, 9, 18);
      final todo = Todo(id: 'a1', title: 'Buy milk', createdAt: created);

      final moved = todo.copyWith(status: TaskStatus.inProgress);

      expect(moved.id, 'a1');
      expect(moved.title, 'Buy milk');
      expect(moved.status, TaskStatus.inProgress);
      expect(moved.createdAt, created);
    });

    test('equality is value based', () {
      final created = DateTime(2026, 9, 18);
      expect(
        Todo(id: 'a1', title: 'x', createdAt: created),
        Todo(id: 'a1', title: 'x', createdAt: created),
      );
    });

    test('isDone only for the done status', () {
      for (final status in TaskStatus.values) {
        final todo = Todo(id: 'a1', title: 'x', status: status);
        expect(todo.isDone, status == TaskStatus.done, reason: status.label);
      }
    });
  });

  group('TaskStatus', () {
    test('fromId round-trips every status', () {
      for (final status in TaskStatus.values) {
        expect(TaskStatus.fromId(status.id), status);
      }
    });

    test('unknown or missing id falls back to the default', () {
      expect(TaskStatus.fromId('nope'), TaskStatus.defaultStatus);
      expect(TaskStatus.fromId(null), TaskStatus.defaultStatus);
    });

    test('board is every status except archive', () {
      expect(TaskStatus.board, isNot(contains(TaskStatus.archived)));
      expect(TaskStatus.board.length, TaskStatus.values.length - 1);
    });

    test('next walks the board and stops at done', () {
      expect(TaskStatus.backlog.next, TaskStatus.todo);
      expect(TaskStatus.todo.next, TaskStatus.inProgress);
      expect(TaskStatus.inProgress.next, TaskStatus.done);
      expect(TaskStatus.done.next, isNull);
      expect(TaskStatus.archived.next, isNull);
    });

    test('new tasks default to backlog', () {
      expect(TaskStatus.defaultStatus, TaskStatus.backlog);
      expect(const Todo(id: 'a1', title: 'x').status, TaskStatus.backlog);
    });

    test('ids match what firestore.rules allows', () {
      expect(
        TaskStatus.ids,
        ['backlog', 'todo', 'in_progress', 'done', 'archived'],
      );
    });
  });
}
