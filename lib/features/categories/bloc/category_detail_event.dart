part of 'category_detail_bloc.dart';

@immutable
sealed class CategoryDetailEvent {}

/// [slug] is the `slug` of a top-level category from the category list.
class OnLoadCategoryDetail extends CategoryDetailEvent {
  final String slug;

  OnLoadCategoryDetail(this.slug);
}

class OnClearCategoryDetail extends CategoryDetailEvent {}
