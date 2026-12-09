import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/routing/routes_name.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_error_view.dart';
import '../../core/widgets/app_network_image.dart';
import '../bloc/saved_items_cubit.dart';
import '../models/catalog_ref.dart';
import '../models/saved_item.dart';

/// Shared body of the Cart and Wishlist tabs: title, then loading / error /
/// empty / list of [SavedItem]s. Needs a [SavedItemsCubit] above it.
class SavedItemsView extends StatelessWidget {
  final String title;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyHint;

  /// Shows a quantity under each row (cart).
  final bool showQuantity;

  /// Adds a remove button to each row when set (wishlist).
  final void Function(SavedItem item)? onRemove;

  /// Replaces the default row list when the items are not empty.
  final Widget Function(BuildContext context, List<SavedItem> items)?
  loadedBuilder;

  const SavedItemsView({
    super.key,
    required this.title,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyHint,
    this.showQuantity = false,
    this.onRemove,
    this.loadedBuilder,
  });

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
            child: Text(title, style: textTheme.headlineSmall),
          ),
          Expanded(
            child: BlocBuilder<SavedItemsCubit, SavedItemsState>(
              builder: (context, state) => switch (state) {
                SavedItemsLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                SavedItemsError(:final message) => AppErrorView(
                  message: message,
                  onRetry: context.read<SavedItemsCubit>().load,
                ),
                SavedItemsLoaded(:final items) when items.isEmpty => _Empty(
                  icon: emptyIcon,
                  title: emptyTitle,
                  hint: emptyHint,
                ),
                SavedItemsLoaded(:final items) when loadedBuilder != null =>
                  RefreshIndicator(
                    onRefresh: context.read<SavedItemsCubit>().load,
                    child: loadedBuilder!(context, items),
                  ),
                SavedItemsLoaded(:final items) => RefreshIndicator(
                  onRefresh: context.read<SavedItemsCubit>().load,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _Row(
                      item: items[i],
                      showQuantity: showQuantity,
                      onRemove: onRemove,
                    ),
                  ),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final SavedItem item;
  final bool showQuantity;
  final void Function(SavedItem item)? onRemove;

  const _Row({required this.item, required this.showQuantity, this.onRemove});

  void _open(BuildContext context) {
    final slug = item.slug;
    if (slug == null) return;
    context.push(
      item.ref.kind == CatalogKind.deal
          ? RoutesName.dealDetail(slug)
          : RoutesName.productDetail(slug),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              SizedBox(
                width: 88,
                height: 88,
                child: AppNetworkImage(
                  url: item.image,
                  width: 88,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      children: [
                        Text(
                          Formatters.price(item.price),
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (item.originalPrice != null &&
                            item.originalPrice != item.price)
                          Text(
                            Formatters.price(item.originalPrice),
                            style: muted?.copyWith(
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),
                    if (showQuantity)
                      Text(
                        AppStrings.quantityLabel(item.quantity),
                        style: muted,
                      ),
                  ],
                ),
              ),
              if (onRemove != null)
                IconButton(
                  tooltip: AppStrings.remove,
                  icon: const Icon(Icons.favorite),
                  color: colorScheme.primary,
                  onPressed: () => onRemove!(item),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;

  const _Empty({required this.icon, required this.title, required this.hint});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(title, style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
