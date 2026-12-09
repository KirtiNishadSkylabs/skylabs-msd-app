import '../../../core/constants/app_configs.dart';
import '../../categories/model/category_model.dart';

/// A category or sub-category whose name matches the typed text.
class CategoryMatch {
  final CategoryModel category;

  /// Set when [category] is a sub-category.
  final CategoryModel? parent;

  const CategoryMatch(this.category, {this.parent});

  /// Top-level category that decides the icon.
  CategoryModel get root => parent ?? category;
}

/// Categories and sub-categories containing [query] (case-insensitive),
/// at most [limit], categories first.
List<CategoryMatch> matchCategories(
  List<CategoryModel> categories,
  String query, {
  int limit = AppConfigs.searchPanelGroupSize,
}) {
  final q = query.trim().toLowerCase();
  if (q.length < AppConfigs.searchMinChars) return const [];

  bool hit(CategoryModel c) => c.name.toLowerCase().contains(q);

  return [
    for (final c in categories) ...[
      if (hit(c)) CategoryMatch(c),
      for (final child in c.children)
        if (hit(child)) CategoryMatch(child, parent: c),
    ],
  ].take(limit).toList();
}
