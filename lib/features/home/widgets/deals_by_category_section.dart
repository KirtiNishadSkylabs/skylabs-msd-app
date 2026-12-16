import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/widgets/cards/cards.dart';
import '../../../shared/utils/category_icons.dart';
import '../../categories/bloc/categories_bloc.dart';
import '../../categories/model/category_model.dart';
import '../../search/screen/search_screen.dart';
import 'home_skeletons.dart';

class DealsByCategorySection extends StatelessWidget {
  final VoidCallback onSeeAll;

  const DealsByCategorySection({super.key, required this.onSeeAll});

  void _openCategory(BuildContext context, CategoryModel category) {
    context.push(
      RoutesName.searchScreen,
      extra: SearchCategoryArgs(
        categoryId: category.id,
        label: category.name,
        categorySlug: category.slug,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesBloc, CategoriesState>(
      builder: (context, state) {
        if (state is CategoriesInitial || state is CategoriesLoading) {
          return const HomeCategoriesSkeleton();
        }
        if (state is! CategoriesLoaded || state.categories.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(onSeeAll: onSeeAll),
            _CategoryGrid(
              categories: state.categories,
              onTap: (c) => _openCategory(context, c),
            ),
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final VoidCallback onSeeAll;

  const _SectionHeader({required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                AppStrings.dealsByCategory,
                style: textTheme.titleLarge,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onSeeAll,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: const Text(AppStrings.seeAll),
          ),
        ],
      ),
    );
  }
}

/// Two-column grid of category tiles.
class _CategoryGrid extends StatelessWidget {
  static const double _gap = 12;
  static const double _tileChrome = 94;
  static const double _tileText = 52;

  final List<CategoryModel> categories;
  final ValueChanged<CategoryModel> onTap;

  const _CategoryGrid({required this.categories, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tileHeight =
        _tileChrome + MediaQuery.textScalerOf(context).scale(_tileText);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: _gap,
        crossAxisSpacing: _gap,
        mainAxisExtent: tileHeight,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) =>
          _CategoryTile(category: categories[index], onTap: onTap),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final CategoryModel category;
  final ValueChanged<CategoryModel> onTap;

  const _CategoryTile({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppTileCard(
      icon: categoryIcon(slug: category.slug, type: category.type),
      headline: category.name,
      text: "${category.children.length} ${AppStrings.treatments}",
      variant: AppCardVariant.filled,
      color: AppCardColor.secondary,
      iconStyle: AppCardIconStyle.surface,
      onTap: () => onTap(category),
    );
  }
}
