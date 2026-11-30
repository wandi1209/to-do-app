import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';

/// The name the default category is seeded with. Renaming it later does not
/// change which one is default — that is tracked by the isDefault flag.
const defaultCategoryName = 'Personal';

class CategoryRepository {
  CategoryRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _categories(String uid) =>
      _firestore.collection('users').doc(uid).collection('categories');

  CollectionReference<Map<String, dynamic>> _todos(String uid) =>
      _firestore.collection('users').doc(uid).collection('todos');

  Stream<List<Category>> watchCategories(String uid) => _categories(uid)
      .orderBy('name')
      .snapshots()
      .map((snap) => snap.docs.map(Category.fromSnapshot).toList());

  /// Makes sure exactly one category is flagged as the default.
  ///
  /// An account that already has a category called Personal adopts it rather
  /// than gaining a second one — these accounts existed before the flag did.
  Future<void> ensureDefaultCategory(String uid) async {
    final existing = await _categories(uid).get();
    final categories = existing.docs.map(Category.fromSnapshot).toList();

    if (categories.any((c) => c.isDefault)) return;

    final adoptable = categories.where(
      (c) => c.name.trim().toLowerCase() == defaultCategoryName.toLowerCase(),
    );

    if (adoptable.isNotEmpty) {
      await _categories(uid)
          .doc(adoptable.first.id)
          .update({'isDefault': true});
      return;
    }

    await _categories(uid).add({
      'name': defaultCategoryName,
      'isDefault': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addCategory(String uid, String name) => _categories(uid).add({
        'name': name,
        'isDefault': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

  /// Renames the category and every task filed under it, in one batch.
  ///
  /// Unlike deleting, a rename is a correction: the old name was wrong, so
  /// the copies carrying it are wrong too.
  Future<void> renameCategory(String uid, String id, String name) async {
    final filed = await _todos(uid).where('categoryId', isEqualTo: id).get();

    final batch = _firestore.batch();
    batch.update(_categories(uid).doc(id), {'name': name});
    for (final doc in filed.docs) {
      batch.update(doc.reference, {'categoryName': name});
    }
    await batch.commit();
  }

  /// Removes the category itself and nothing else. Tasks carry their own copy
  /// of the name, so work already filed under it keeps its label — that is the
  /// whole point of storing categoryName on the task.
  Future<void> deleteCategory(String uid, String id) =>
      _categories(uid).doc(id).delete();
}
