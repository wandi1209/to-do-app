part of 'category_bloc.dart';

enum CategoryLoadStatus { initial, loading, success, failure }

class CategoryState extends Equatable {
  const CategoryState({
    this.loadStatus = CategoryLoadStatus.initial,
    this.categories = const <Category>[],
    this.errorMessage,
    this.actionError,
    this.actionErrorId = 0,
  });

  final CategoryLoadStatus loadStatus;
  final List<Category> categories;
  final String? errorMessage;

  /// A failed write, consumed by a listener. The id increments so two
  /// identical failures in a row both surface.
  final String? actionError;
  final int actionErrorId;

  /// The category new tasks land in. Null only before the first snapshot.
  Category? get defaultCategory {
    for (final category in categories) {
      if (category.isDefault) return category;
    }
    return categories.isEmpty ? null : categories.first;
  }

  /// The live category matching an id, or null once it has been deleted.
  Category? byId(String? id) {
    if (id == null) return null;
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  CategoryState copyWith({
    CategoryLoadStatus? loadStatus,
    List<Category>? categories,
    String? errorMessage,
    String? actionError,
  }) =>
      CategoryState(
        loadStatus: loadStatus ?? this.loadStatus,
        categories: categories ?? this.categories,
        errorMessage: errorMessage,
        actionError: actionError ?? this.actionError,
        actionErrorId:
            actionError == null ? actionErrorId : actionErrorId + 1,
      );

  @override
  List<Object?> get props =>
      [loadStatus, categories, errorMessage, actionErrorId];
}
