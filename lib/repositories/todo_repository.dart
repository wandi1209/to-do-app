import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';
import '../models/recurrence.dart';
import '../models/task_status.dart';
import '../models/todo.dart';

class TodoRepository {
  TodoRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _todos(String uid) =>
      _firestore.collection('users').doc(uid).collection('todos');

  /// One stream for every task; the UI filters by status. Keeps the query
  /// single-field, so no composite index is needed.
  Stream<List<Todo>> watchTodos(String uid) => _todos(uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map(Todo.fromSnapshot).toList());

  Future<void> addTodo(
    String uid,
    String title,
    TaskStatus status, {
    Category? category,
    String? description,
    DateTime? deadline,
    Recurrence repeat = Recurrence.none,
  }) =>
      _todos(uid).add({
        'title': title,
        'status': status.id,
        'categoryId': category?.id,
        'categoryName': category?.name,
        'description': description,
        'deadline': deadline == null ? null : Timestamp.fromDate(deadline),
        'repeat': repeat.id,
        'completedAt':
            status == TaskStatus.done ? FieldValue.serverTimestamp() : null,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> setRepeat(String uid, String id, Recurrence repeat) =>
      _todos(uid).doc(id).update({'repeat': repeat.id});

  /// Marks a repeating task done and opens its next occurrence in one atomic
  /// write, so the series can never lose a link or gain a duplicate.
  ///
  /// The new task starts in To Do rather than Backlog: recurring work has
  /// already been triaged once, and does not need deciding on again.
  Future<void> completeRecurring(String uid, Todo todo, DateTime next) {
    final batch = _firestore.batch();
    final collection = _todos(uid);

    batch.update(collection.doc(todo.id), {
      'status': TaskStatus.done.id,
      'completedAt': FieldValue.serverTimestamp(),
      // The finished copy stops repeating; the new one carries the series on.
      'repeat': Recurrence.none.id,
    });

    batch.set(collection.doc(), {
      'title': todo.title,
      'status': TaskStatus.todo.id,
      'categoryId': todo.categoryId,
      'categoryName': todo.categoryName,
      'description': todo.description,
      'deadline': Timestamp.fromDate(next),
      'repeat': todo.repeat.id,
      'completedAt': null,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return batch.commit();
  }

  Future<void> setTitle(String uid, String id, String title) =>
      _todos(uid).doc(id).update({'title': title});

  /// Writes the task back under its original id, so an undo restores the row
  /// where it was rather than appending a copy.
  Future<void> restoreTodo(String uid, Todo todo) =>
      _todos(uid).doc(todo.id).set(todo.toMap());

  Future<void> setDescription(String uid, String id, String? description) =>
      _todos(uid).doc(id).update({'description': description});

  Future<void> setDeadline(String uid, String id, DateTime? deadline) =>
      _todos(uid).doc(id).update({
        'deadline': deadline == null ? null : Timestamp.fromDate(deadline),
      });

  /// Writes the category's name alongside its id, so the label survives the
  /// category being deleted later.
  Future<void> setCategory(String uid, String id, Category? category) =>
      _todos(uid).doc(id).update({
        'categoryId': category?.id,
        'categoryName': category?.name,
      });

  /// completedAt is what the Progress screen counts; it is stamped on the way
  /// into Done and cleared on the way back out.
  Future<void> setStatus(String uid, String id, TaskStatus status) =>
      _todos(uid).doc(id).update({
        'status': status.id,
        if (status == TaskStatus.done)
          'completedAt': FieldValue.serverTimestamp()
        else
          'completedAt': null,
      });

  /// Replaces one task with several, in a single atomic write.
  ///
  /// createdAt is set from the client here, stepping backwards by index, so
  /// the descending sort hands the pieces back in the order they were typed.
  /// A server timestamp would make them identical and leave the order to the
  /// random document ids.
  Future<void> splitTodo(
    String uid,
    Todo source,
    List<String> titles,
    TaskStatus status,
  ) {
    final batch = _firestore.batch();
    final collection = _todos(uid);
    final now = DateTime.now();

    for (final (index, title) in titles.indexed) {
      batch.set(collection.doc(), {
        'title': title,
        'status': status.id,
        // The pieces inherit whatever the original was filed under.
        'categoryId': source.categoryId,
        'categoryName': source.categoryName,
        'createdAt': Timestamp.fromDate(
          now.subtract(Duration(milliseconds: index)),
        ),
      });
    }
    batch.delete(collection.doc(source.id));

    return batch.commit();
  }

  Future<void> deleteTodo(String uid, String id) => _todos(uid).doc(id).delete();
}
