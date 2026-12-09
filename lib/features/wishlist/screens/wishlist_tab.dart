import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/widgets/catalog_item_card.dart';
import '../../../shared/bloc/nav_counts_cubit.dart';
import '../../../shared/bloc/saved_items_cubit.dart';
import '../../../shared/models/catalog_ref.dart';
import '../../../shared/models/saved_item.dart';
import '../../../shared/utils/action_feedback.dart';
import '../../../shared/widgets/saved_items_view.dart';
import '../../cart/bloc/cart_cubit.dart';
import '../bloc/wishlist_cubit.dart';
import '../model/repositories/wishlist_repository.dart';

/// Wishlist tab: the saved deals and products as two columns of cards.
class WishlistTab extends StatelessWidget {
  const WishlistTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          SavedItemsCubit(fetch: context.read<WishlistRepository>().getItems),
      child: const SavedItemsView(
        title: AppStrings.navWishlist,
        emptyIcon: Icons.favorite_border,
        emptyTitle: AppStrings.wishlistEmpty,
        emptyHint: AppStrings.wishlistEmptyHint,
        loadedBuilder: _grid,
      ),
    );
  }

  static Widget _grid(BuildContext context, List<SavedItem> items) {
    const gap = 8.0;
    final rows = (items.length + 1) ~/ 2;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(gap, 8, gap, 16),
      itemCount: rows,
      separatorBuilder: (_, _) => const SizedBox(height: gap),
      itemBuilder: (context, row) {
        final first = items[row * 2];
        final second = row * 2 + 1 < items.length ? items[row * 2 + 1] : null;
        // IntrinsicHeight + stretch: both cards in a row get the same height.
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _WishlistCard(item: first)),
              const SizedBox(width: gap),
              Expanded(
                child: second == null
                    ? const SizedBox.shrink()
                    : _WishlistCard(item: second),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WishlistCard extends StatelessWidget {
  final SavedItem item;
  const _WishlistCard({required this.item});

  Future<void> _remove(BuildContext context) async {
    final wishlist = context.read<WishlistCubit>();
    final list = context.read<SavedItemsCubit>();
    final repository = context.read<WishlistRepository>();
    await repository.remove(item.ref);
    if (wishlist.isClosed) return;
    await wishlist.load(item.ref); // keep hearts elsewhere in sync
    await list.load();
    if (context.mounted) context.read<NavCountsCubit>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    final slug = item.slug;
    return CatalogItemCard(
      compact: true,
      imageUrl: item.image,
      title: item.title,
      price: item.price,
      originalPrice: item.originalPrice,
      discountPercent: item.discountPercent,
      vendorName: item.vendorName,
      locationText: item.locationText,
      isFavorite: true,
      onTap: slug == null
          ? null
          : () => context.push(
              item.ref.kind == CatalogKind.deal
                  ? RoutesName.dealDetail(slug)
                  : RoutesName.productDetail(slug),
            ),
      onAddToCart: () async {
        final outcome = await context.read<CartCubit>().add(item.ref);
        if (context.mounted) showOutcome(context, outcome);
      },
      onFavorite: () => _remove(context),
    );
  }
}
