import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:meta/meta.dart';

import '../model/category_model.dart';
import '../model/repositories/categories_repository.dart';

part 'category_detail_event.dart';

part 'category_detail_state.dart';

/// Loads one category with its sub-categories (`/catalog/categories/{slug}`)
/// when the user picks it, so they can narrow the results further.
class CategoryDetailBloc
    extends Bloc<CategoryDetailEvent, CategoryDetailState> {
  final CategoriesRepository categoriesRepository;

  CategoryDetailBloc({required this.categoriesRepository})
    : super(CategoryDetailInitial()) {
    // restartable: picking another category cancels the previous request.
    on<OnLoadCategoryDetail>(_onLoad, transformer: restartable());
    on<OnClearCategoryDetail>((_, emit) => emit(CategoryDetailInitial()));
  }

  Future<void> _onLoad(
    OnLoadCategoryDetail event,
    Emitter<CategoryDetailState> emit,
  ) async {
    // Same category again: keep what is shown.
    final current = state;
    if (current is CategoryDetailLoaded &&
        current.category.slug == event.slug) {
      return;
    }
    emit(CategoryDetailLoading());

    final result = await categoriesRepository.getCategory(event.slug);
    result.match(
      (failure) => emit(CategoryDetailError(failure.message)),
      (category) => emit(CategoryDetailLoaded(category)),
    );
  }
}
