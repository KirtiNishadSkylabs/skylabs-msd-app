import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../model/category_model.dart';
import '../model/repositories/categories_repository.dart';

part 'categories_event.dart';

part 'categories_state.dart';

class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  final CategoriesRepository categoriesRepository;

  CategoriesBloc({required this.categoriesRepository})
    : super(CategoriesInitial()) {
    on<OnLoadCategories>(_onLoad);
  }

  Future<void> _onLoad(
    OnLoadCategories event,
    Emitter<CategoriesState> emit,
  ) async {
    emit(CategoriesLoading());

    final result = await categoriesRepository.getCategories();
    result.match(
      (failure) => emit(CategoriesError(failure.message)),
      (categories) => emit(CategoriesLoaded(categories)),
    );
  }
}
