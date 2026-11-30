part of 'category_bloc.dart';

sealed class CategoryEvent extends Equatable {
  const CategoryEvent();
  @override
  List<Object?> get props => [];
}

class CategorySubscriptionRequested extends CategoryEvent {
  const CategorySubscriptionRequested(this.uid);
  final String uid;
  @override
  List<Object?> get props => [uid];
}

class CategoryAdded extends CategoryEvent {
  const CategoryAdded(this.name);
  final String name;
  @override
  List<Object?> get props => [name];
}

class CategoryRenamed extends CategoryEvent {
  const CategoryRenamed(this.category, this.name);
  final Category category;
  final String name;
  @override
  List<Object?> get props => [category, name];
}

/// Deletes the category only. Tasks already filed under it keep their label.
class CategoryDeleted extends CategoryEvent {
  const CategoryDeleted(this.category);
  final Category category;
  @override
  List<Object?> get props => [category];
}

class _CategoriesUpdated extends CategoryEvent {
  const _CategoriesUpdated(this.categories);
  final List<Category> categories;
  @override
  List<Object?> get props => [categories];
}

class _CategoriesFailed extends CategoryEvent {
  const _CategoriesFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
