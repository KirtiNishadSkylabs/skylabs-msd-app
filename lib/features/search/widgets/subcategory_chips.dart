import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../shared/models/search_filters.dart';
import '../../categories/bloc/category_detail_bloc.dart';
import '../bloc/search_filters_cubit.dart';

/// Sub-categories of the picked category ("All" + each one) to narrow the
/// results. Hidden until `/catalog/categories/{slug}` has loaded; if that
/// request fails the results are unaffected, there are just no chips.
class SubcategoryChips extends StatelessWidget {
  const SubcategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryDetailBloc, CategoryDetailState>(
      builder: (context, detail) =>
          BlocBuilder<SearchFiltersCubit, SearchFilters>(
            builder: (context, filters) {
              if (detail is! CategoryDetailLoaded ||
                  !filters.hasCategory ||
                  filters.categoryId != detail.category.id ||
                  detail.category.children.isEmpty) {
                return const SizedBox.shrink();
              }
              final category = detail.category;
              final cubit = context.read<SearchFiltersCubit>();

              return SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _chip(
                      AppStrings.allIn(category.name),
                      filters.subcategoryId == null,
                      () => cubit.apply(
                        filters.withCategory(
                          categoryId: category.id,
                          label: category.name,
                        ),
                      ),
                    ),
                    for (final sub in category.children)
                      _chip(
                        sub.name,
                        filters.subcategoryId == sub.id,
                        () => cubit.apply(
                          filters.withCategory(
                            categoryId: category.id,
                            subcategoryId: sub.id,
                            label: sub.name,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );
}
