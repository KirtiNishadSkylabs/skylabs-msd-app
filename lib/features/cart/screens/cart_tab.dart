import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../shared/bloc/nav_counts_cubit.dart';
import '../../../shared/bloc/saved_items_cubit.dart';
import '../../../shared/models/action_outcome.dart';
import '../../../shared/models/catalog_ref.dart';
import '../../../shared/models/saved_item.dart';
import '../../../shared/utils/action_feedback.dart';
import '../../../shared/widgets/saved_items_view.dart';
import '../../wishlist/model/repositories/wishlist_repository.dart';
import '../../checkout/screens/checkout_screen.dart';
import '../model/repositories/cart_repository.dart';

/// Cart tab: selectable items with quantity controls, and an order summary.
class CartTab extends StatelessWidget {
  /// "Continue Browsing" (goes back to the home tab).
  final VoidCallback? onContinueBrowsing;

  const CartTab({super.key, this.onContinueBrowsing});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          SavedItemsCubit(fetch: context.read<CartRepository>().getItems),
      child: SavedItemsView(
        title: AppStrings.navCart,
        emptyIcon: Icons.shopping_cart_outlined,
        emptyTitle: AppStrings.cartEmpty,
        emptyHint: AppStrings.cartEmptyHint,
        loadedBuilder: (context, items) =>
            _CartBody(items: items, onContinueBrowsing: onContinueBrowsing),
      ),
    );
  }
}

class _CartBody extends StatefulWidget {
  final List<SavedItem> items;
  final VoidCallback? onContinueBrowsing;

  const _CartBody({required this.items, this.onContinueBrowsing});

  @override
  State<_CartBody> createState() => _CartBodyState();
}

class _CartBodyState extends State<_CartBody> {
  /// Keys of the items the user unticked; everything else counts.
  final Set<String> _unselected = {};

  /// Quantities changed on this screen (otherwise the server's).
  final Map<String, int> _quantities = {};

  /// Items with a request in flight, so buttons can't be double-tapped.
  final Set<String> _busy = {};

  String _id(SavedItem item) => item.itemId ?? item.ref.key;

  int _quantity(SavedItem item) => _quantities[_id(item)] ?? item.quantity;

  double _lineTotal(SavedItem item) => (item.price ?? 0) * _quantity(item);

  Iterable<SavedItem> get _selected =>
      widget.items.where((i) => !_unselected.contains(_id(i)));

  void _report(ActionOutcome outcome) {
    if (mounted) showOutcome(context, outcome);
  }

  /// Runs [request] for [item]; true when it succeeded (failures are shown).
  Future<bool> _run(SavedItem item, Future<dynamic> Function() request) async {
    if (_busy.contains(_id(item))) return false;
    setState(() => _busy.add(_id(item)));
    final result = await request();
    if (!mounted) return false;
    setState(() => _busy.remove(_id(item)));
    return result.match<bool>((failure) {
      _report(ActionOutcome.failed(failure.message));
      return false;
    }, (_) => true);
  }

  Future<void> _setQuantity(SavedItem item, int quantity) async {
    final id = item.itemId;
    if (id == null || quantity < 1) return;
    final ok = await _run(
      item,
      () => context.read<CartRepository>().updateQuantity(id, quantity),
    );
    if (ok) setState(() => _quantities[_id(item)] = quantity);
  }

  Future<bool> _remove(SavedItem item) async {
    final id = item.itemId;
    if (id == null) return false;
    final cubit = context.read<SavedItemsCubit>();
    final ok = await _run(
      item,
      () => context.read<CartRepository>().removeItem(id),
    );
    if (ok) {
      cubit.replace([...widget.items]..remove(item));
      context.read<NavCountsCubit>().refresh();
    }
    return ok;
  }

  Future<void> _removeWithMessage(SavedItem item) async {
    if (await _remove(item)) {
      _report(const ActionOutcome.ok(AppStrings.removedFromCart));
    }
  }

  Future<void> _moveToWishlist(SavedItem item) async {
    final added = await _run(
      item,
      () => context.read<WishlistRepository>().add(item.ref),
    );
    if (!added || !mounted) return;
    if (await _remove(item)) {
      _report(const ActionOutcome.ok(AppStrings.movedToWishlist));
    }
  }

  void _open(SavedItem item) {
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
    final selected = _selected.toList();
    final subtotal = selected.fold<double>(0, (sum, i) => sum + _lineTotal(i));

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      children: [
        for (final item in widget.items) ...[
          _CartItemCard(
            item: item,
            quantity: _quantity(item),
            selected: !_unselected.contains(_id(item)),
            busy: _busy.contains(_id(item)),
            onSelected: (on) => setState(
              () => on
                  ? _unselected.remove(_id(item))
                  : _unselected.add(_id(item)),
            ),
            onOpen: () => _open(item),
            onQuantity: (q) => _setQuantity(item, q),
            onMoveToWishlist: () => _moveToWishlist(item),
            onRemove: () => _removeWithMessage(item),
          ),
          const SizedBox(height: 12),
        ],
        _OrderSummary(
          itemCount: selected.fold(0, (sum, i) => sum + _quantity(i)),
          subtotal: subtotal,
          onCheckout: selected.isEmpty
              ? null
              : () => context.push(
                  RoutesName.checkoutScreen,
                  extra: CheckoutArgs([
                    for (final i in selected) CheckoutLine(i, _quantity(i)),
                  ]),
                ),
          onContinueBrowsing: widget.onContinueBrowsing,
        ),
      ],
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final SavedItem item;
  final int quantity;
  final bool selected;
  final bool busy;
  final ValueChanged<bool> onSelected;
  final VoidCallback onOpen;
  final ValueChanged<int> onQuantity;
  final VoidCallback onMoveToWishlist;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.item,
    required this.quantity,
    required this.selected,
    required this.busy,
    required this.onSelected,
    required this.onOpen,
    required this.onQuantity,
    required this.onMoveToWishlist,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final isDeal = item.ref.kind == CatalogKind.deal;
    final source = [
      item.vendorName,
      item.branchName,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
    final linkStyle = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      foregroundColor: colorScheme.primary,
    );

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: selected,
                  semanticLabel: AppStrings.selectItem,
                  onChanged: (v) => onSelected(v ?? false),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: AppNetworkImage(url: item.image, width: 72),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isDeal
                              ? AppStrings.dealBadge
                              : AppStrings.productBadge,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: onOpen,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: item.title),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Icon(
                                    Icons.open_in_new,
                                    size: 14,
                                    semanticLabel: AppStrings.openItem,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          style: textTheme.titleSmall,
                        ),
                      ),
                      if (source.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.storefront_outlined,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Expanded(child: Text(source, style: muted)),
                          ],
                        ),
                      ],
                      if (item.durationMinutes != null)
                        Text(
                          AppStrings.durationMin(item.durationMinutes!),
                          style: muted,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  Formatters.price((item.price ?? 0) * quantity),
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(AppStrings.quantity, style: textTheme.labelMedium),
                const SizedBox(width: 12),
                IconButton.outlined(
                  tooltip: AppStrings.decreaseQuantity,
                  onPressed: busy || quantity <= 1
                      ? null
                      : () => onQuantity(quantity - 1),
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    '$quantity',
                    textAlign: TextAlign.center,
                    style: textTheme.titleSmall,
                  ),
                ),
                IconButton.outlined(
                  tooltip: AppStrings.increaseQuantity,
                  onPressed: busy ? null : () => onQuantity(quantity + 1),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            TextButton.icon(
              style: linkStyle,
              onPressed: busy ? null : onMoveToWishlist,
              icon: const Icon(Icons.favorite_border, size: 18),
              label: const Text(AppStrings.moveToWishlist),
            ),
            TextButton.icon(
              style: linkStyle,
              onPressed: busy ? null : onRemove,
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text(AppStrings.remove),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  final int itemCount;
  final double subtotal;
  final VoidCallback? onCheckout;
  final VoidCallback? onContinueBrowsing;

  const _OrderSummary({
    required this.itemCount,
    required this.subtotal,
    required this.onCheckout,
    required this.onContinueBrowsing,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.orderSummary, style: textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.subtotalItems(itemCount),
                  style: textTheme.bodyMedium,
                ),
                Text(Formatters.price(subtotal), style: textTheme.bodyMedium),
              ],
            ),
            const Divider(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  AppStrings.total,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  Formatters.price(subtotal),
                  style: textTheme.headlineSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.priceRecalculated,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onCheckout,
              child: const Text(AppStrings.proceedToCheckout),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: onContinueBrowsing,
              child: const Text(AppStrings.continueBrowsing),
            ),
          ],
        ),
      ),
    );
  }
}
