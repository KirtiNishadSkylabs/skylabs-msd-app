import 'package:flutter/material.dart';

/// Icon for a catalog category, chosen by its slug (falls back to its type).
IconData categoryIcon({required String slug, String? type}) => switch (slug) {
  'hair' => Icons.content_cut,
  'massage' => Icons.self_improvement_outlined,
  'nails-lashes' => Icons.brush_outlined,
  'skin-beauty' => Icons.face_retouching_natural,
  'spa-wellness' => Icons.hot_tub,
  'product' => Icons.shopping_bag_outlined,
  _ =>
    type == 'PRODUCT' ? Icons.shopping_bag_outlined : Icons.category_outlined,
};
