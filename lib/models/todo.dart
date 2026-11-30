import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import 'category.dart';
import 'recurrence.dart';
import 'task_status.dart';

class Todo extends Equatable {
  const Todo({
    required this.id,
    required this.title,
    this.status = TaskStatus.defaultStatus,
    this.createdAt,
    this.categoryId,
    this.categoryName,
    this.description,
    this.deadline,
    this.completedAt,
    this.repeat = Recurrence.none,
  });

  final String id;
  final String title;
  final TaskStatus status;
  final DateTime? createdAt;

  /// Points at a document in users/{uid}/categories, which may no longer
  /// exist.
  final String? categoryId;

  /// The category name as it read when it was attached. Copied onto the task
  /// on purpose: deleting a category must not strip the label off the work it
  /// already labelled.
  final String? categoryName;

  final String? description;

  /// Date only — the time component is never shown, so it is not meaningful.
  final DateTime? deadline;

  /// When this task last entered Done. Null for anything not done, and for
  /// tasks completed before this field existed.
  final DateTime? completedAt;

  /// Only meaningful alongside a deadline: the next occurrence is worked out
  /// by stepping the deadline forward.
  final Recurrence repeat;

  factory Todo.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? const <String, dynamic>{};
    return Todo(
      id: snapshot.id,
      title: data['title'] as String? ?? '',
      status: _readStatus(data),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      categoryId: data['categoryId'] as String?,
      categoryName: data['categoryName'] as String?,
      description: data['description'] as String?,
      deadline: (data['deadline'] as Timestamp?)?.toDate(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      repeat: Recurrence.fromId(data['repeat'] as String?),
    );
  }

  /// Falls back to the pre-status `completed` boolean so documents written by
  /// an older build still load.
  static TaskStatus _readStatus(Map<String, dynamic> data) {
    final raw = data['status'];
    if (raw is String) return TaskStatus.fromId(raw);
    final completed = data['completed'];
    if (completed is bool) {
      return completed ? TaskStatus.done : TaskStatus.todo;
    }
    return TaskStatus.defaultStatus;
  }

  bool get isDone => status == TaskStatus.done;

  bool get hasCategory => (categoryName ?? '').isNotEmpty;

  bool get hasDescription => (description ?? '').trim().isNotEmpty;

  /// A repeat without a deadline has nothing to step forward from.
  bool get repeatsOnCompletion => repeat.repeats && deadline != null;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'title': title,
        'status': status.id,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'description': description,
        'deadline': deadline == null ? null : Timestamp.fromDate(deadline!),
        'completedAt':
            completedAt == null ? null : Timestamp.fromDate(completedAt!),
        'repeat': repeat.id,
        'createdAt': createdAt == null
            ? FieldValue.serverTimestamp()
            : Timestamp.fromDate(createdAt!),
      };

  Todo copyWith({
    String? title,
    TaskStatus? status,
    Category? category,
    bool clearCategory = false,
    String? description,
    bool clearDescription = false,
    DateTime? deadline,
    bool clearDeadline = false,
    Recurrence? repeat,
  }) =>
      Todo(
        id: id,
        title: title ?? this.title,
        status: status ?? this.status,
        createdAt: createdAt,
        categoryId: clearCategory ? null : category?.id ?? categoryId,
        categoryName: clearCategory ? null : category?.name ?? categoryName,
        description:
            clearDescription ? null : description ?? this.description,
        deadline: clearDeadline ? null : deadline ?? this.deadline,
        completedAt: completedAt,
        repeat: repeat ?? this.repeat,
      );

  @override
  List<Object?> get props => [
        id,
        title,
        status,
        createdAt,
        categoryId,
        categoryName,
        description,
        deadline,
        completedAt,
        repeat,
      ];
}
