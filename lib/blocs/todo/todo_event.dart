part of 'todo_bloc.dart';

sealed class TodoEvent extends Equatable {
  const TodoEvent();
  @override
  List<Object?> get props => [];
}

class TodoSubscriptionRequested extends TodoEvent {
  const TodoSubscriptionRequested(this.uid);
  final String uid;
  @override
  List<Object?> get props => [uid];
}

/// Passing a null [category] clears the filter.
class TodoFilterChanged extends TodoEvent {
  const TodoFilterChanged(this.category);
  final Category? category;
  @override
  List<Object?> get props => [category];
}

class TodoAdded extends TodoEvent {
  const TodoAdded(
    this.title, {
    this.status = TaskStatus.defaultStatus,
    this.category,
    this.description,
    this.deadline,
    this.repeat = Recurrence.none,
  });
  final String title;
  final TaskStatus status;
  final Category? category;
  final String? description;
  final DateTime? deadline;
  final Recurrence repeat;
  @override
  List<Object?> get props =>
      [title, status, category, description, deadline, repeat];
}

class TodoRepeatChanged extends TodoEvent {
  const TodoRepeatChanged(this.todo, this.repeat);
  final Todo todo;
  final Recurrence repeat;
  @override
  List<Object?> get props => [todo, repeat];
}

/// A null value clears the field.
class TodoTitleChanged extends TodoEvent {
  const TodoTitleChanged(this.todo, this.title);
  final Todo todo;
  final String title;
  @override
  List<Object?> get props => [todo, title];
}

/// Puts a deleted task back, under its original id.
class TodoRestored extends TodoEvent {
  const TodoRestored(this.todo);
  final Todo todo;
  @override
  List<Object?> get props => [todo];
}

/// A null value clears the field.
class TodoDescriptionChanged extends TodoEvent {
  const TodoDescriptionChanged(this.todo, this.description);
  final Todo todo;
  final String? description;
  @override
  List<Object?> get props => [todo, description];
}

/// A null value clears the deadline.
class TodoDeadlineChanged extends TodoEvent {
  const TodoDeadlineChanged(this.todo, this.deadline);
  final Todo todo;
  final DateTime? deadline;
  @override
  List<Object?> get props => [todo, deadline];
}

/// Passing a null [category] clears the task's category.
class TodoCategoryChanged extends TodoEvent {
  const TodoCategoryChanged(this.todo, this.category);
  final Todo todo;
  final Category? category;
  @override
  List<Object?> get props => [todo, category];
}

class TodoStatusChanged extends TodoEvent {
  const TodoStatusChanged(this.todo, this.status);
  final Todo todo;
  final TaskStatus status;
  @override
  List<Object?> get props => [todo, status];
}

/// Replaces [source] with one task per entry in [titles].
class TodoSplit extends TodoEvent {
  const TodoSplit(this.source, this.titles, {this.status = TaskStatus.todo});
  final Todo source;
  final List<String> titles;
  final TaskStatus status;
  @override
  List<Object?> get props => [source, titles, status];
}

class TodoDeleted extends TodoEvent {
  const TodoDeleted(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class _TodosUpdated extends TodoEvent {
  const _TodosUpdated(this.todos);
  final List<Todo> todos;
  @override
  List<Object?> get props => [todos];
}

class _TodosFailed extends TodoEvent {
  const _TodosFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
