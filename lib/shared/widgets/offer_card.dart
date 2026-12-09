import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/cards/cards.dart';
import '../../features/deals/model/deal_model.dart';
import '../../features/products/model/product_model.dart';

/// What an [OfferCard] shows: a deal or a product from the catalog API.
sealed class OfferItem {
  const OfferItem();

  const factory OfferItem.deal(DealModel deal) = DealOffer;

  const factory OfferItem.product(ProductModel product) = ProductOffer;

  String get id;
}

class DealOffer extends OfferItem {
  final DealModel deal;

  const DealOffer(this.deal);

  @override
  String get id => deal.id;
}

class ProductOffer extends OfferItem {
  final ProductModel product;

  const ProductOffer(this.product);

  @override
  String get id => product.id;
}

/// A rating to show on the card (the catalog API has none yet).
class OfferRating {
  final double rating;
  final int reviews;

  const OfferRating(this.rating, this.reviews);
}

/// The label on an offer's image, with the colours that go with it.
class OfferTag {
  final String label;
  final AppBadgeColor color;
  final AppBadgeTone tone;

  const OfferTag(this.label, this.color, [this.tone = AppBadgeTone.filled]);

  /// Maps the API's `tag` value; null for none or an unknown tag.
  static OfferTag? fromApi(String? tag) => switch (tag) {
    'new' => const OfferTag(
      AppStrings.tagNew,
      AppBadgeColor.tertiary,
      AppBadgeTone.tonal,
    ),
    'deal' => const OfferTag(AppStrings.tagDeal, AppBadgeColor.primary),
    'hot' => const OfferTag(AppStrings.tagHot, AppBadgeColor.error),
    'expire_soon' => const OfferTag(
      AppStrings.tagExpireSoon,
      AppBadgeColor.error,
      AppBadgeTone.tonal,
    ),
    _ => null,
  };
}

/// A deal or product as a price-first card: tag, price, discount and rating,
/// then title, then (for deals) the member and the place with its distance
/// under a divider. Add to cart and favourite sit at the bottom.
///
/// The card is a thin binding layer: it formats [item] and hands plain text
/// to [AppProductCard]. Whole card opens [onTap]. Show a swipeable gallery
/// with [showGallery] (deals with more than one image).
class OfferCard extends StatelessWidget {
  final OfferItem item;

  /// Overrides the tag derived from the item.
  final OfferTag? tag;
  final AppCardColor? color;
  final AppProductCardVariant variant;
  final AppCardLayout layout;
  final OfferRating? rating;
  final bool showGallery;
  final VoidCallback? onTap;

  /// The "Add to cart" button shows when this is set.
  final VoidCallback? onAddToCart;

  /// The favourite button shows when [onFavoriteChanged] is set.
  final bool isFavorite;
  final ValueChanged<bool>? onFavoriteChanged;

  const OfferCard({
    super.key,
    required this.item,
    this.tag,
    this.color,
    this.variant = AppProductCardVariant.plain,
    this.layout = AppCardLayout.vertical,
    this.rating,
    this.showGallery = false,
    this.onTap,
    this.onAddToCart,
    this.isFavorite = false,
    this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    final view = _OfferView.of(item);
    final badge = tag ?? OfferTag.fromApi(view.tag);

    return AppProductCard(
      variant: variant,
      color: color,
      layout: layout,
      priceFirst: true,
      divided: view.isDeal,
      image: view.gallery.length > 1 && showGallery ? null : view.image,
      media: showGallery && view.gallery.length > 1
          ? AppImageSlider(images: view.gallery, title: view.title)
          : null,
      badge: badge?.label,
      badgeColor: badge?.color,
      badgeTone: badge?.tone ?? AppBadgeTone.filled,
      heading: view.title,
      description: view.description,
      eyebrow: view.member,
      location: view.location,
      distance: view.distance,
      price: view.price,
      originalPrice: view.originalPrice,
      discount: view.discount,
      rating: rating?.rating,
      reviews: rating?.reviews,
      onTap: onTap,
      actions: onAddToCart == null && onFavoriteChanged == null
          ? null
          : _Actions(
              title: view.title,
              onAddToCart: onAddToCart,
              isFavorite: isFavorite,
              onFavoriteChanged: onFavoriteChanged,
            ),
    );
  }
}

/// Formatted display values of an [OfferItem].
class _OfferView {
  final bool isDeal;
  final String title;
  final String? tag;
  final String? image;
  final List<String> gallery;
  final String? description;
  final String? member;
  final String? location;
  final String? distance;
  final String? price;
  final String? originalPrice;
  final String? discount;

  const _OfferView({
    required this.isDeal,
    required this.title,
    required this.tag,
    required this.image,
    required this.gallery,
    required this.description,
    required this.member,
    required this.location,
    required this.distance,
    required this.price,
    required this.originalPrice,
    required this.discount,
  });

  static String? _text(String s) => s.isEmpty ? null : s;

  factory _OfferView.of(OfferItem item) => switch (item) {
    DealOffer(:final deal) => _OfferView(
      isDeal: true,
      title: deal.title,
      tag: deal.tag,
      image: deal.imageUrl,
      gallery: deal.images,
      description: null,
      member: deal.vendor?.businessName,
      location: deal.branch?.address ?? deal.branch?.city ?? deal.vendor?.city,
      distance: _text(Formatters.distanceKm(deal.distanceKm)),
      price: _text(Formatters.price(deal.salePrice)),
      originalPrice: deal.originalPrice == deal.salePrice
          ? null
          : _text(Formatters.price(deal.originalPrice)),
      discount: _discount(deal.discountPercent),
    ),
    ProductOffer(:final product) => _OfferView(
      isDeal: false,
      title: product.name,
      tag: product.tag,
      image: product.image,
      gallery: [if (product.image != null) product.image!],
      description: product.summary ?? product.description,
      member: product.vendor?.businessName ?? product.brand,
      location: null,
      distance: null,
      price: _text(Formatters.price(product.price)),
      originalPrice: product.originalPrice == product.price
          ? null
          : _text(Formatters.price(product.originalPrice)),
      discount: _discount(product.discount),
    ),
  };

  static String? _discount(int? percent) =>
      percent == null || percent <= 0 ? null : Formatters.discount(percent);
}

/// "Add to cart" at the start, the favourite toggle at the end.
class _Actions extends StatelessWidget {
  final String title;
  final VoidCallback? onAddToCart;
  final bool isFavorite;
  final ValueChanged<bool>? onFavoriteChanged;

  const _Actions({
    required this.title,
    required this.onAddToCart,
    required this.isFavorite,
    required this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: AppStrings.offerActions(title),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (onAddToCart != null)
            Flexible(
              child: FilledButton.icon(
                onPressed: onAddToCart,
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text(AppStrings.addToCart),
              ),
            ),
          if (onFavoriteChanged != null)
            IconButton.outlined(
              isSelected: isFavorite,
              tooltip: AppStrings.favoriteSave(title),
              icon: const Icon(Icons.favorite_border),
              selectedIcon: const Icon(Icons.favorite),
              onPressed: () => onFavoriteChanged!(!isFavorite),
            ),
        ],
      ),
    );
  }
}
