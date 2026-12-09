part of 'category_detail_bloc.dart';

@immutable
sealed class CategoryDetailState {}

final class CategoryDetailInitial extends CategoryDetailState {}

final class CategoryDetailLoading extends CategoryDetailState {}

final class CategoryDetailLoaded extends CategoryDetailState {
  /// The category with its active sub-categories in `children`.
  final CategoryModel category;

  CategoryDetailLoaded(this.category);
}

final class CategoryDetailError extends CategoryDetailState {
  final String message;

  CategoryDetailError(this.message);
}
