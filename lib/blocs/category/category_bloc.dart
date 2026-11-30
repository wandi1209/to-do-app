import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/category.dart';
import '../../repositories/category_repository.dart';

part 'category_event.dart';
part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  CategoryBloc({
    required this._categoryRepository,
    required this._uid,
  }) : super(const CategoryState()) {
    on<CategorySubscriptionRequested>(_onSubscriptionRequested);
    on<CategoryAdded>(_onAdded);
    on<CategoryRenamed>(_onRenamed);
    on<CategoryDeleted>(_onDeleted);
    on<_CategoriesUpdated>(_onCategoriesUpdated);
    on<_CategoriesFailed>(_onCategoriesFailed);
  }

  final CategoryRepository _categoryRepository;
  final String _uid;
  StreamSubscription<List<Category>>? _subscription;

  void _onSubscriptionRequested(
    CategorySubscriptionRequested event,
    Emitter<CategoryState> emit,
  ) {
    emit(state.copyWith(loadStatus: CategoryLoadStatus.loading));
    _subscription?.cancel();
    _subscription = _categoryRepository.watchCategories(event.uid).listen(
          (categories) => add(_CategoriesUpdated(categories)),
          onError: (Object e) => add(_CategoriesFailed(e.toString())),
        );
    // Not awaited: the stream above delivers the result either way.
    _categoryRepository.ensureDefaultCategory(event.uid).ignore();
  }

  void _onCategoriesUpdated(
    _CategoriesUpdated event,
    Emitter<CategoryState> emit,
  ) {
    emit(
      CategoryState(
        loadStatus: CategoryLoadStatus.success,
        categories: event.categories,
      ),
    );
  }

  void _onCategoriesFailed(
    _CategoriesFailed event,
    Emitter<CategoryState> emit,
  ) {
    emit(
      state.copyWith(
        loadStatus: CategoryLoadStatus.failure,
        errorMessage: event.message,
      ),
    );
  }

  /// See TodoBloc._write: a rejected write would otherwise leave no trace.
  Future<void> _write(
    Emitter<CategoryState> emit,
    String whatFailed,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on Object {
      emit(state.copyWith(actionError: whatFailed));
    }
  }

  Future<void> _onAdded(
    CategoryAdded event,
    Emitter<CategoryState> emit,
  ) async {
    final name = event.name.trim();
    if (name.isEmpty) return;
    await _write(emit, 'Could not add the category.', () {
      return _categoryRepository.addCategory(_uid, name);
    });
  }

  Future<void> _onRenamed(
    CategoryRenamed event,
    Emitter<CategoryState> emit,
  ) async {
    final name = event.name.trim();
    if (name.isEmpty || name == event.category.name) return;
    await _write(emit, 'Could not rename the category.', () {
      return _categoryRepository.renameCategory(_uid, event.category.id, name);
    });
  }

  Future<void> _onDeleted(
    CategoryDeleted event,
    Emitter<CategoryState> emit,
  ) async {
    // Guarded here as well as in the UI and the security rules: losing the
    // default would leave new tasks with nowhere to go.
    if (event.category.isDefault) {
      emit(state.copyWith(
        actionError: 'The default category cannot be deleted.',
      ));
      return;
    }
    await _write(emit, 'Could not delete the category.', () {
      return _categoryRepository.deleteCategory(_uid, event.category.id);
    });
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
