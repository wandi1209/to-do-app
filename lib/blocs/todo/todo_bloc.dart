import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/category.dart';
import '../../models/recurrence.dart';
import '../../models/task_sorting.dart';
import '../../models/task_split.dart';
import '../../models/task_status.dart';
import '../../models/todo.dart';
import '../../repositories/todo_repository.dart';

part 'todo_event.dart';
part 'todo_feedback.dart';
part 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  TodoBloc({required this._todoRepository, required this._uid})
      : super(const TodoState()) {
    on<TodoSubscriptionRequested>(_onSubscriptionRequested);
    on<TodoFilterChanged>(_onFilterChanged);
    on<TodoAdded>(_onAdded);
    on<TodoTitleChanged>(_onTitleChanged);
    on<TodoStatusChanged>(_onStatusChanged);
    on<TodoCategoryChanged>(_onCategoryChanged);
    on<TodoDescriptionChanged>(_onDescriptionChanged);
    on<TodoDeadlineChanged>(_onDeadlineChanged);
    on<TodoRepeatChanged>(_onRepeatChanged);
    on<TodoSplit>(_onSplit);
    on<TodoDeleted>(_onDeleted);
    on<TodoRestored>(_onRestored);
    on<_TodosUpdated>(_onTodosUpdated);
    on<_TodosFailed>(_onTodosFailed);
  }

  final TodoRepository _todoRepository;
  final String _uid;
  StreamSubscription<List<Todo>>? _subscription;

  /// Firestore writes are fire-and-forget everywhere else in this bloc, which
  /// means a rejected write would vanish without trace: the optimistic row
  /// disappears on the next snapshot and nothing explains why. Every write
  /// goes through here so a failure always reaches the user.
  Future<void> _write(
    Emitter<TodoState> emit,
    String whatFailed,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on Object {
      emit(state.copyWith(feedback: TodoActionFailed(whatFailed)));
    }
  }

  void _onSubscriptionRequested(
    TodoSubscriptionRequested event,
    Emitter<TodoState> emit,
  ) {
    emit(state.copyWith(loadStatus: TodoLoadStatus.loading));
    _subscription?.cancel();
    _subscription = _todoRepository.watchTodos(event.uid).listen(
          (todos) => add(_TodosUpdated(todos)),
          onError: (Object e) => add(_TodosFailed(e.toString())),
        );
  }

  void _onTodosUpdated(_TodosUpdated event, Emitter<TodoState> emit) {
    // copyWith, not a fresh TodoState: a snapshot arriving must not silently
    // drop the active filter.
    emit(
      state.copyWith(
        loadStatus: TodoLoadStatus.success,
        todos: event.todos,
      ),
    );
  }

  void _onTodosFailed(_TodosFailed event, Emitter<TodoState> emit) {
    emit(
      state.copyWith(
        loadStatus: TodoLoadStatus.failure,
        errorMessage: event.message,
      ),
    );
  }

  void _onFilterChanged(TodoFilterChanged event, Emitter<TodoState> emit) {
    emit(
      event.category == null
          ? state.copyWith(clearFilter: true)
          : state.copyWith(filterCategory: event.category),
    );
  }

  Future<void> _onAdded(TodoAdded event, Emitter<TodoState> emit) async {
    final title = event.title.trim();
    if (title.isEmpty) return;
    await _write(emit, 'Could not add the task.', () {
      return _todoRepository.addTodo(
        _uid,
        title,
        event.status,
        category: event.category,
        description: event.description,
        deadline: event.deadline,
      );
    });
  }

  Future<void> _onTitleChanged(
    TodoTitleChanged event,
    Emitter<TodoState> emit,
  ) async {
    final title = event.title.trim();
    if (title.isEmpty || title == event.todo.title) return;
    await _write(emit, 'Could not rename the task.', () {
      return _todoRepository.setTitle(_uid, event.todo.id, title);
    });
  }

  Future<void> _onStatusChanged(
    TodoStatusChanged event,
    Emitter<TodoState> emit,
  ) async {
    if (event.todo.status == event.status) return;

    // Finishing a repeating task is what opens the next one.
    if (event.status == TaskStatus.done && event.todo.repeatsOnCompletion) {
      final next = nextDeadline(event.todo.repeat, event.todo.deadline);
      if (next != null) {
        await _write(emit, 'Could not close out the repeat.', () {
          return _todoRepository.completeRecurring(_uid, event.todo, next);
        });
        return;
      }
    }

    await _write(emit, 'Could not move the task.', () {
      return _todoRepository.setStatus(_uid, event.todo.id, event.status);
    });
  }

  Future<void> _onRepeatChanged(
    TodoRepeatChanged event,
    Emitter<TodoState> emit,
  ) async {
    await _write(emit, 'Could not change the repeat.', () {
      return _todoRepository.setRepeat(_uid, event.todo.id, event.repeat);
    });
  }

  Future<void> _onCategoryChanged(
    TodoCategoryChanged event,
    Emitter<TodoState> emit,
  ) async {
    await _write(emit, 'Could not change the category.', () {
      return _todoRepository.setCategory(_uid, event.todo.id, event.category);
    });
  }

  Future<void> _onDescriptionChanged(
    TodoDescriptionChanged event,
    Emitter<TodoState> emit,
  ) async {
    final text = event.description?.trim();
    await _write(emit, 'Could not save the description.', () {
      return _todoRepository.setDescription(
        _uid,
        event.todo.id,
        (text?.isEmpty ?? true) ? null : text,
      );
    });
  }

  Future<void> _onDeadlineChanged(
    TodoDeadlineChanged event,
    Emitter<TodoState> emit,
  ) async {
    await _write(emit, 'Could not save the deadline.', () {
      return _todoRepository.setDeadline(_uid, event.todo.id, event.deadline);
    });
  }

  Future<void> _onSplit(TodoSplit event, Emitter<TodoState> emit) async {
    final titles = parseSplitTitles(event.titles);
    if (titles.isEmpty) return;
    await _write(emit, 'Could not split the task.', () {
      return _todoRepository.splitTodo(
        _uid,
        event.source,
        titles,
        event.status,
      );
    });
  }

  Future<void> _onDeleted(TodoDeleted event, Emitter<TodoState> emit) async {
    // Snapshotted before the write: once it is gone from Firestore there is
    // nothing left to rebuild it from.
    final doomed = _find(event.id);
    await _write(emit, 'Could not delete the task.', () {
      return _todoRepository.deleteTodo(_uid, event.id);
    });
    if (doomed != null) {
      emit(state.copyWith(feedback: TodoDeleteUndoable(doomed)));
    }
  }

  Future<void> _onRestored(TodoRestored event, Emitter<TodoState> emit) async {
    await _write(emit, 'Could not restore the task.', () {
      return _todoRepository.restoreTodo(_uid, event.todo);
    });
  }

  Todo? _find(String id) {
    for (final todo in state.todos) {
      if (todo.id == id) return todo;
    }
    return null;
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
