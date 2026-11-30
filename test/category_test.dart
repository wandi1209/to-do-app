import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/blocs/category/category_bloc.dart';
import 'package:to_do_app/blocs/todo/todo_bloc.dart';
import 'package:to_do_app/models/category.dart';
import 'package:to_do_app/models/task_status.dart';
import 'package:to_do_app/models/todo.dart';

void main() {
  const work = Category(id: 'c1', name: 'Kampus');

  group('TodoState filter', () {
    const kampus = Todo(
      id: 't1',
      title: 'Bikin slide',
      categoryId: 'c1',
      categoryName: 'Kampus',
    );
    const personal = Todo(
      id: 't2',
      title: 'Beli kopi',
      categoryId: 'c2',
      categoryName: 'Personal',
    );
    const loose = Todo(id: 't3', title: 'Tanpa kategori');
    const all = [kampus, personal, loose];

    test('shows everything when no category is picked', () {
      const state = TodoState(todos: all);
      expect(state.visible, all);
      expect(state.countOf(TaskStatus.backlog), 3);
    });

    test('narrows to the picked category', () {
      const state = TodoState(todos: all, filterCategory: work);
      expect(state.visible, [kampus]);
      expect(state.countOf(TaskStatus.backlog), 1);
      expect(state.openCount, 1);
    });

    test('totals and archive stay unfiltered', () {
      const state = TodoState(todos: all, filterCategory: work);
      expect(state.totalCountOf(TaskStatus.backlog), 3);
      expect(state.allByStatus(TaskStatus.backlog), all);
    });

    test('per-category counts ignore the filter and the other statuses', () {
      const state = TodoState(
        todos: [
          Todo(id: 'a', title: 'x', status: TaskStatus.todo,
              categoryId: 'c1', categoryName: 'Kampus'),
          Todo(id: 'b', title: 'y', status: TaskStatus.inProgress,
              categoryId: 'c1', categoryName: 'Kampus'),
          Todo(id: 'c', title: 'z', status: TaskStatus.done,
              categoryId: 'c1', categoryName: 'Kampus'),
          Todo(id: 'd', title: 'w', status: TaskStatus.todo,
              categoryId: 'c2', categoryName: 'Personal'),
        ],
        filterCategory: Category(id: 'c2', name: 'Personal'),
      );

      expect(state.countInCategory('c1', TaskStatus.todo), 1);
      expect(state.countInCategory('c1', TaskStatus.inProgress), 1);
      expect(state.countInCategory('c1', TaskStatus.backlog), 0);
      expect(state.countInCategory('c2', TaskStatus.todo), 1);
    });

    test('clearFilter drops it', () {
      const state = TodoState(todos: all, filterCategory: work);
      expect(state.copyWith(clearFilter: true).visible, all);
    });

    test('a new snapshot keeps the filter', () {
      const state = TodoState(todos: all, filterCategory: work);
      expect(state.copyWith(todos: all).filterCategory, work);
    });
  });

  group('CategoryState.defaultCategory', () {
    test('picks the flagged one wherever it sits in the list', () {
      const state = CategoryState(
        categories: [
          Category(id: 'c1', name: 'Beinsoft'),
          Category(id: 'c2', name: 'Personal', isDefault: true),
          Category(id: 'c3', name: 'WRI'),
        ],
      );

      expect(state.defaultCategory?.id, 'c2');
    });

    test('falls back to the first when nothing is flagged yet', () {
      const state = CategoryState(
        categories: [Category(id: 'c1', name: 'Beinsoft')],
      );

      expect(state.defaultCategory?.id, 'c1');
    });

    test('is null before the first snapshot', () {
      expect(const CategoryState().defaultCategory, isNull);
    });

    test('a renamed default is still the default', () {
      const renamed = Category(id: 'c2', name: 'Pribadi', isDefault: true);
      const state = CategoryState(categories: [renamed]);

      expect(state.defaultCategory, renamed);
      expect(state.defaultCategory?.name, 'Pribadi');
    });
  });

  group('Todo category', () {
    test('carries the name, not just the id', () {
      final todo = const Todo(id: 't1', title: 'x').copyWith(category: work);

      expect(todo.categoryId, 'c1');
      expect(todo.categoryName, 'Kampus');
      expect(todo.hasCategory, isTrue);
    });

    test('keeps its label once the category is gone', () {
      // Deleting a category removes only the category document. The task
      // document is untouched, so re-reading it still yields the name.
      const stored = Todo(
        id: 't1',
        title: 'x',
        status: TaskStatus.done,
        categoryId: 'c1',
        categoryName: 'Kampus',
      );

      expect(stored.categoryName, 'Kampus');
      expect(stored.hasCategory, isTrue);
    });

    test('clearCategory drops both fields', () {
      const stored = Todo(
        id: 't1',
        title: 'x',
        categoryId: 'c1',
        categoryName: 'Kampus',
      );

      final cleared = stored.copyWith(clearCategory: true);

      expect(cleared.categoryId, isNull);
      expect(cleared.categoryName, isNull);
      expect(cleared.hasCategory, isFalse);
    });

    test('a task with no category reports none', () {
      expect(const Todo(id: 't1', title: 'x').hasCategory, isFalse);
    });

    test('changing status leaves the category alone', () {
      const stored = Todo(
        id: 't1',
        title: 'x',
        categoryId: 'c1',
        categoryName: 'Kampus',
      );

      expect(stored.copyWith(status: TaskStatus.done).categoryName, 'Kampus');
    });
  });
}
