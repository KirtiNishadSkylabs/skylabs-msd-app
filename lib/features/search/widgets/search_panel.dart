import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/routes_name.dart';

import '../../../core/constants/app_configs.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../shared/utils/category_icons.dart';
import '../../categories/bloc/categories_bloc.dart';
import '../bloc/search_panel_bloc.dart';
import '../../categories/model/category_model.dart';
import '../model/category_match.dart';
import 'search_result_row.dart';

/// What sits under the search field:
/// - under 2 characters: the top categories;
/// - from 2 characters: matching categories, Deals, Products, then
///   "Show all results".
class SearchPanel extends StatelessWidget {
  /// Text currently typed (the panel itself holds no text state).
  final String query;

  /// Tapping a category row searches that category.
  final ValueChanged<CategoryMatch> onCategory;

  /// "Show all results": opens the full, paginated results.
  final VoidCallback onShowAll;

  final VoidCallback onRetry;

  const SearchPanel({
    super.key,
    required this.query,
    required this.onCategory,
    required this.onShowAll,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesBloc, CategoriesState>(
      builder: (context, categories) {
        if (query.trim().length < AppConfigs.searchMinChars) {
          return _TopCategories(state: categories, onSelected: onCategory);
        }
        return BlocBuilder<SearchPanelBloc, SearchPanelState>(
          builder: (context, state) {
            final all = categories is CategoriesLoaded
                ? categories.categories
                : const <CategoryModel>[];
            return switch (state) {
              SearchPanelInitial() || SearchPanelLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              SearchPanelError(:final message) => AppErrorView(
                message: message,
                onRetry: onRetry,
              ),
              SearchPanelLoaded() => _Groups(
                state: state,
                matches: matchCategories(all, query),
                onCategory: onCategory,
                onShowAll: onShowAll,
              ),
            };
          },
        );
      },
    );
  }
}

class _TopCategories extends StatelessWidget {
  final CategoriesState state;
  final ValueChanged<CategoryMatch> onSelected;

  const _TopCategories({required this.state, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      CategoriesInitial() ||
      CategoriesLoading() => const Center(child: CircularProgressIndicator()),
      CategoriesError(:final message) => AppErrorView(
        message: message,
        onRetry: () => context.read<CategoriesBloc>().add(OnLoadCategories()),
      ),
      CategoriesLoaded(:final categories) => ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          const _GroupTitle(AppStrings.suggestions),
          for (final category in categories)
            ListTile(
              leading: Icon(
                categoryIcon(slug: category.slug, type: category.type),
              ),
              title: Text(category.name),
              onTap: () => onSelected(CategoryMatch(category)),
            ),
        ],
      ),
    };
  }
}

class _Groups extends StatelessWidget {
  final SearchPanelLoaded state;
  final List<CategoryMatch> matches;
  final ValueChanged<CategoryMatch> onCategory;
  final VoidCallback onShowAll;

  const _Groups({
    required this.state,
    required this.matches,
    required this.onCategory,
    required this.onShowAll,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final somethingElseMatched =
        matches.isNotEmpty || state.products.isNotEmpty;
    // The "no deals nearby" note replaces the plain count (it no longer
    // matches what is shown).
    final showNote = state.noDealsNearby && somethingElseMatched;
    final nothing =
        matches.isEmpty && state.deals.isEmpty && state.products.isEmpty;

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        if (matches.isNotEmpty) ...[
          const _GroupTitle(AppStrings.categories),
          for (final m in matches)
            ListTile(
              leading: Icon(categoryIcon(slug: m.root.slug, type: m.root.type)),
              title: Text(m.category.name),
              subtitle: m.parent == null
                  ? null
                  : Text(AppStrings.subcategoryOf(m.parent!.name)),
              onTap: () => onCategory(m),
            ),
        ],
        if (state.deals.isNotEmpty) ...[
          const _GroupTitle(AppStrings.deals),
          for (final d in state.deals)
            SearchResultRow(
              imageUrl: d.imageUrl,
              title: d.title,
              member: d.vendor?.businessName,
              place: d.branch?.city ?? d.vendor?.city,
              distanceText: Formatters.distanceKm(d.distanceKm),
              priceText: Formatters.price(d.salePrice),
              onTap: () => context.push(RoutesName.dealDetail(d.slug)),
            ),
        ] else if (showNote)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              AppStrings.noDealsWithin(
                state.radiusKm ?? AppConfigs.searchRadiusKm,
              ),
              style: muted,
            ),
          ),
        if (state.products.isNotEmpty) ...[
          const _GroupTitle(AppStrings.products),
          for (final p in state.products)
            SearchResultRow(
              imageUrl: p.image,
              title: p.name,
              member: p.brand ?? p.vendor?.businessName,
              place: p.vendor?.city,
              priceText: Formatters.price(p.price),
              onTap: () => context.push(RoutesName.productDetail(p.slug)),
            ),
        ],
        if (nothing)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(AppStrings.noResultsFound, style: muted)),
          ),
        const Divider(height: 24),
        ListTile(
          leading: const Icon(Icons.search),
          title: Text(
            showNote || state.totalCount == 0
                ? AppStrings.showAllResults
                : AppStrings.showAllResultsCount(state.totalCount),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: onShowAll,
        ),
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  final String text;

  const _GroupTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}
