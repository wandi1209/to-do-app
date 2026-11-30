part of 'todo_bloc.dart';

/// A one-shot message for the UI: something to undo, or something that failed.
sealed class TodoFeedback extends Equatable {
  const TodoFeedback();
  @override
  List<Object?> get props => [];
}

class TodoDeleteUndoable extends TodoFeedback {
  const TodoDeleteUndoable(this.todo);
  final Todo todo;
  @override
  List<Object?> get props => [todo];
}

class TodoActionFailed extends TodoFeedback {
  const TodoActionFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
