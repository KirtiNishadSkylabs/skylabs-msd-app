import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/search_filters.dart';
import '../bloc/search_filters_cubit.dart';

/// Filter button (badge = number of changed filters).
class SearchFilterButton extends StatelessWidget {
  final VoidCallback onPressed;

  const SearchFilterButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchFiltersCubit, SearchFilters>(
      builder: (context, filters) => Badge(
        isLabelVisible: filters.activeCount > 0,
        label: Text('${filters.activeCount}'),
        child: IconButton.filledTonal(
          icon: const Icon(Icons.tune),
          tooltip: AppStrings.filters,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

/// One removable chip per filter that differs from the default.
class ActiveFilterChips extends StatelessWidget {
  const ActiveFilterChips({super.key});

  String _price(SearchFilters f) {
    final min = f.minPrice == null ? null : Formatters.price(f.minPrice);
    final max = f.maxPrice == null ? null : Formatters.price(f.maxPrice);
    if (min != null && max != null) return AppStrings.priceBetween(min, max);
    return min != null ? AppStrings.priceFrom(min) : AppStrings.priceUpTo(max!);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchFiltersCubit, SearchFilters>(
      builder: (context, filters) {
        final cubit = context.read<SearchFiltersCubit>();
        final radiusChanged =
            filters.radiusKm != SearchFilters.initial.radiusKm;
        if (!radiusChanged && !filters.hasPrice && !filters.hasCategory) {
          return const SizedBox.shrink();
        }

        return SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              if (filters.hasCategory)
                _chip(
                  filters.categoryLabel ?? AppStrings.categories,
                  () => cubit.apply(filters.withCategory()),
                ),
              if (radiusChanged && filters.radiusKm != null)
                _chip(
                  AppStrings.withinKm(filters.radiusKm!),
                  () => cubit.apply(
                    filters.withRadius(SearchFilters.initial.radiusKm),
                  ),
                ),
              if (filters.hasPrice)
                _chip(_price(filters), () => cubit.apply(filters.withPrice())),
            ],
          ),
        );
      },
    );
  }

  Widget _chip(String label, VoidCallback onDeleted) => Padding(
    padding: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
    child: InputChip(label: Text(label), onDeleted: onDeleted),
  );
}
