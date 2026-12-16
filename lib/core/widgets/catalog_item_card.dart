import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../utils/formatters.dart';
import 'app_network_image.dart';

/// Card used for deals and products: image, price (with original price and
/// discount), title, vendor, optional location + distance, and the
/// "Add to cart" / favourite actions.
///
/// [onAddToCart] and [onFavorite] may return a Future: the matching button is
/// disabled (the cart one shows a spinner) until it completes, so a slow
/// request can't be fired twice.
class CatalogItemCard extends StatefulWidget {
  final String? imageUrl;
  final String title;
  final double? price;
  final double? originalPrice;
  final int? discountPercent;
  final String? vendorName;

  /// e.g. "Connaught Place, New Delhi". Row is hidden when null and there is
  /// no [distanceText].
  final String? locationText;

  /// e.g. "5.9 km".
  final String? distanceText;
  final bool isFavorite;
  final VoidCallback? onTap;
  final FutureOr<void> Function()? onAddToCart;
  final FutureOr<void> Function()? onFavorite;

  /// Tighter spacing, smaller text and buttons, for narrow (two-column)
  /// layouts.
  final bool compact;

  const CatalogItemCard({
    super.key,
    required this.title,
    this.imageUrl,
    this.price,
    this.originalPrice,
    this.discountPercent,
    this.vendorName,
    this.locationText,
    this.distanceText,
    this.isFavorite = false,
    this.onTap,
    this.onAddToCart,
    this.onFavorite,
    this.compact = false,
  });

  @override
  State<CatalogItemCard> createState() => _CatalogItemCardState();
}

class _CatalogItemCardState extends State<CatalogItemCard> {
  bool _adding = false;
  bool _togglingFavorite = false;

  /// Runs [action]; [setBusy] is true while it is still running.
  Future<void> _guard(
    FutureOr<void> Function() action,
    void Function(bool busy) setBusy,
  ) async {
    setState(() => setBusy(true));
    try {
      await action();
    } finally {
      if (mounted) setState(() => setBusy(false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = widget.imageUrl;
    final title = widget.title;
    final price = widget.price;
    final originalPrice = widget.originalPrice;
    final discountPercent = widget.discountPercent;
    final vendorName = widget.vendorName;
    final locationText = widget.locationText;
    final distanceText = widget.distanceText;
    final isFavorite = widget.isFavorite;
    final compact = widget.compact;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final muted = (compact ? textTheme.bodySmall : textTheme.bodyMedium)
        ?.copyWith(color: colorScheme.onSurfaceVariant);
    final hasPlace =
        (locationText?.isNotEmpty ?? false) ||
        (distanceText?.isNotEmpty ?? false);

    final onAddToCart = widget.onAddToCart;
    final onFavorite = widget.onFavorite;
    final addButton = FilledButton.icon(
      onPressed: onAddToCart == null || _adding
          ? null
          : () => _guard(onAddToCart, (b) => _adding = b),
      style: compact
          ? FilledButton.styleFrom(
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              visualDensity: VisualDensity.compact,
              textStyle: textTheme.labelMedium,
            )
          : null,
      icon: _adding
          ? SizedBox.square(
              dimension: compact ? 16 : 18,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(Icons.add_shopping_cart, size: compact ? 16 : 18),
      label: const Text(
        AppStrings.addToCart,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    final favoriteIcon = Icon(
      isFavorite ? Icons.favorite : Icons.favorite_border,
      size: compact ? 20 : null,
    );
    final favoritePressed = onFavorite == null || _togglingFavorite
        ? null
        : () => _guard(onFavorite, (b) => _togglingFavorite = b);
    final favoriteButton = compact
        ? IconButton.filled(
            onPressed: favoritePressed,
            tooltip: AppStrings.favorite,
            icon: favoriteIcon,
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            padding: EdgeInsets.zero,
          )
        : IconButton.outlined(
            onPressed: favoritePressed,
            tooltip: AppStrings.favorite,
            icon: favoriteIcon,
          );

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 3 / 2,
                child: AppNetworkImage(
                  url: imageUrl,
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              Padding(
                padding: compact
                    ? const EdgeInsets.fromLTRB(4, 8, 4, 2)
                    : const EdgeInsets.fromLTRB(8, 12, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Price, original price (struck through) and discount.
                    Wrap(
                      spacing: 8,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      children: [
                        Text(
                          Formatters.price(price),
                          style:
                              (compact
                                      ? textTheme.titleMedium
                                      : textTheme.titleLarge)
                                  ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (originalPrice != null &&
                            originalPrice != price) ...[
                          Text(
                            Formatters.price(originalPrice),
                            style: muted?.copyWith(
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                        if (discountPercent != null && discountPercent > 0) ...[
                          Text(
                            Formatters.discount(discountPercent),
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: compact ? 4 : 8),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (compact
                                  ? textTheme.labelLarge
                                  : textTheme.titleSmall)
                              ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (vendorName != null || hasPlace) ...[
                      SizedBox(height: compact ? 6 : 10),
                      const Divider(height: 1),
                      SizedBox(height: compact ? 6 : 10),
                    ],
                    if (vendorName != null)
                      Text(
                        vendorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                    if (hasPlace) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (locationText?.isNotEmpty ?? false) ...[
                            Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                locationText!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: muted,
                              ),
                            ),
                          ] else
                            const Spacer(),
                          if (distanceText?.isNotEmpty ?? false) ...[
                            const SizedBox(width: 8),
                            Icon(
                              Icons.navigation_outlined,
                              size: 16,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(distanceText!, style: muted),
                          ],
                        ],
                      ),
                    ],
                    SizedBox(height: compact ? 8 : 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Flexible: the button shrinks instead of overflowing.
                        Flexible(child: addButton),
                        SizedBox(width: compact ? 6 : 12),
                        favoriteButton,
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
