part of 'todo_bloc.dart';

enum TodoLoadStatus { initial, loading, success, failure }

class TodoState extends Equatable {
  const TodoState({
    this.loadStatus = TodoLoadStatus.initial,
    this.todos = const <Todo>[],
    this.filterCategory,
    this.errorMessage,
    this.feedback,
    this.feedbackId = 0,
  });

  final TodoLoadStatus loadStatus;

  /// Every task, unfiltered. The board reads [visible] instead.
  final List<Todo> todos;

  /// Null means no filter. Kept here rather than in a widget so the board and
  /// the + button cannot disagree about which category is in view.
  final Category? filterCategory;

  final String? errorMessage;

  /// Consumed by a listener, not rendered. [feedbackId] increments on every
  /// message so two identical ones in a row still both fire.
  final TodoFeedback? feedback;
  final int feedbackId;

  List<Todo> get visible {
    final category = filterCategory;
    if (category == null) return todos;
    return todos.where((t) => t.categoryId == category.id).toList();
  }

  List<Todo> byStatus(TaskStatus status) =>
      sortForBoard(visible.where((t) => t.status == status).toList());

  int countOf(TaskStatus status) =>
      visible.where((t) => t.status == status).length;

  /// Ignores the filter — Archive is reached from Profile, which carries no
  /// filter control, so a hidden filter there would be unexplainable.
  List<Todo> allByStatus(TaskStatus status) =>
      sortForBoard(todos.where((t) => t.status == status).toList());

  /// Ignores the filter — the Categories screen reports on the whole account.
  int countInCategory(String categoryId, TaskStatus status) => todos
      .where((t) => t.categoryId == categoryId && t.status == status)
      .length;

  /// Ignores the filter — Profile reports on the whole account.
  int totalCountOf(TaskStatus status) =>
      todos.where((t) => t.status == status).length;

  /// Everything still in play — archive and done do not count as outstanding.
  int get openCount => visible
      .where((t) =>
          t.status != TaskStatus.done && t.status != TaskStatus.archived)
      .length;

  TodoState copyWith({
    TodoLoadStatus? loadStatus,
    List<Todo>? todos,
    Category? filterCategory,
    bool clearFilter = false,
    String? errorMessage,
    TodoFeedback? feedback,
  }) =>
      TodoState(
        loadStatus: loadStatus ?? this.loadStatus,
        todos: todos ?? this.todos,
        filterCategory:
            clearFilter ? null : filterCategory ?? this.filterCategory,
        errorMessage: errorMessage,
        feedback: feedback ?? this.feedback,
        feedbackId: feedback == null ? feedbackId : feedbackId + 1,
      );

  @override
  List<Object?> get props =>
      [loadStatus, todos, filterCategory, errorMessage, feedbackId];
}
