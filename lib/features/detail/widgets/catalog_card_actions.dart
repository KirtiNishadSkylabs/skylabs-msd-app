import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/models/catalog_ref.dart';
import '../../../shared/utils/action_feedback.dart';
import '../../cart/bloc/cart_cubit.dart';
import '../../wishlist/bloc/wishlist_cubit.dart';

/// Wires a list card to the detail page, the cart and the wishlist, so every
/// list does it the same way. [builder] receives the callbacks and heart state.
class CatalogCardActions extends StatelessWidget {
  final CatalogRef ref;

  /// Detail route opened when the card is tapped.
  final String detailRoute;

  final Widget Function(
    BuildContext context, {
    required VoidCallback onTap,
    required Future<void> Function() onAddToCart,
    required Future<void> Function() onFavorite,
    required bool isFavorite,
  })
  builder;

  const CatalogCardActions({
    super.key,
    required this.ref,
    required this.detailRoute,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<WishlistCubit, WishlistState, bool>(
      selector: (state) => state.isSaved(ref),
      builder: (context, saved) => builder(
        context,
        isFavorite: saved,
        onTap: () => context.push(detailRoute),
        onAddToCart: () async {
          final outcome = await context.read<CartCubit>().add(ref);
          if (context.mounted) showOutcome(context, outcome);
        },
        onFavorite: () async {
          final outcome = await context.read<WishlistCubit>().toggle(ref);
          if (context.mounted) showOutcome(context, outcome);
        },
      ),
    );
  }
}
