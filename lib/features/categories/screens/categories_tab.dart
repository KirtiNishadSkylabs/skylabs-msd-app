import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../shared/utils/category_icons.dart';
import '../../search/screen/search_screen.dart';
import '../bloc/categories_bloc.dart';
import '../model/category_model.dart';

/// Categories tab: every category with its sub-categories. One category is
/// open at a time; a sub-category opens the search results for it.
class CategoriesTab extends StatefulWidget {
  const CategoriesTab({super.key});

  @override
  State<CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<CategoriesTab> {
  /// Id of the open category, null when all are closed.
  String? _openId;

  void _toggle(CategoryModel category) =>
      setState(() => _openId = _openId == category.id ? null : category.id);

  void _openSearch(CategoryModel category, CategoryModel? sub) {
    context.push(
      RoutesName.searchScreen,
      extra: SearchCategoryArgs(
        categoryId: category.id,
        subcategoryId: sub?.id,
        label: (sub ?? category).name,
        categorySlug: category.slug,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              AppStrings.navCategories,
              style: textTheme.headlineSmall,
            ),
          ),
          Expanded(
            child: BlocBuilder<CategoriesBloc, CategoriesState>(
              builder: (context, state) => switch (state) {
                CategoriesInitial() || CategoriesLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                CategoriesError(:final message) => AppErrorView(
                  message: message,
                  onRetry: () =>
                      context.read<CategoriesBloc>().add(OnLoadCategories()),
                ),
                CategoriesLoaded(:final categories) when categories.isEmpty =>
                  const Center(child: Text(AppStrings.categoriesEmpty)),
                CategoriesLoaded(:final categories) => ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    for (final c in categories)
                      _CategoryTile(
                        category: c,
                        expanded: _openId == c.id,
                        onToggle: () => _toggle(c),
                        onSubcategory: (sub) => _openSearch(c, sub),
                      ),
                  ],
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final CategoryModel category;
  final bool expanded;
  final VoidCallback onToggle;
  final void Function(CategoryModel sub) onSubcategory;

  const _CategoryTile({
    required this.category,
    required this.expanded,
    required this.onToggle,
    required this.onSubcategory,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        ListTile(
          onTap: onToggle,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              categoryIcon(slug: category.slug, type: category.type),
              size: 22,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          title: Text(category.name, style: textTheme.titleSmall),
          subtitle: Text(
            AppStrings.subcategoriesCount(category.children.length),
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          trailing: AnimatedRotation(
            turns: expanded ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            child: const Icon(Icons.expand_more),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: expanded
              ? Column(
                  children: [
                    for (final sub in category.children)
                      ListTile(
                        title: Text(sub.name, style: textTheme.bodyMedium),
                        contentPadding: const EdgeInsets.fromLTRB(72, 0, 16, 0),
                        dense: true,
                        onTap: () => onSubcategory(sub),
                      ),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
