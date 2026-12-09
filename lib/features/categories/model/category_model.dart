import '../../../core/utils/json_utils.dart';

/// A category; top-level ones contain their sub-categories in [children].
class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String? description;

  /// `SERVICE` or `PRODUCT` (only on top-level categories).
  final String? type;
  final List<CategoryModel> children;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.type,
    this.children = const [],
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    slug: json['slug'] as String? ?? '',
    description: json['description'] as String?,
    type: json['type'] as String?,
    children: parseList(json['children'], CategoryModel.fromJson),
  );
}
