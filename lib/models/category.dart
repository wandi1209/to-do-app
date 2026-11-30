import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    this.createdAt,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final DateTime? createdAt;

  /// The one category every account has. It can be renamed but never deleted,
  /// so a task always has somewhere to belong.
  final bool isDefault;

  factory Category.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? const <String, dynamic>{};
    return Category(
      id: snapshot.id,
      name: data['name'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      isDefault: data['isDefault'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id, name, createdAt, isDefault];
}
