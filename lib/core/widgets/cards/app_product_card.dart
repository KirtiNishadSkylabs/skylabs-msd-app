import 'package:flutter/material.dart';

import '../../constants/app_strings.dart';
import 'app_badge.dart';
import 'card_image.dart';
import 'card_tokens.dart';

enum AppProductCardVariant { plain, outlined }

/// A listing card: image with a badge and favourite button, then a body with
/// tag, title, description, place, rating and price, and an [actions] slot.
///
/// Two layouts, chosen with [priceFirst]:
/// - classic: tag, member, title, description, place, rating, price;
/// - price first (used for offers): price and rating on top, then title and
///   description, then the place. With [divided] the member and place sit
///   under a divider.
///
/// The whole card opens [onTap]; the favourite button, the member link and
/// the [actions] are their own targets. A [layout] of `horizontal` puts the
/// image beside the body when the card is at least
/// [kCardHorizontalBreakpoint] wide.
///
/// All text arrives already formatted (`price: '₹2,000'`), so the card has no
/// opinion on currency or locale; bind it to your models in a thin wrapper
/// (see `OfferCard`).
class AppProductCard extends StatelessWidget {
  /// Image URL (or `assets/...`) and its alt text. Use [media] instead for
  /// something richer, such as an `AppImageSlider`.
  final String? image;
  final String? imageAlt;
  final Widget? media;

  /// Label on the image. Plain pill by default; give [badgeColor] for a
  /// coloured one ([badgeTone] chooses strong or tonal).
  final String? badge;
  final AppBadgeColor? badgeColor;
  final AppBadgeTone badgeTone;

  /// The favourite button shows when [onFavoriteChanged] is set.
  final bool isFavorite;
  final ValueChanged<bool>? onFavoriteChanged;

  final String? tag;
  final IconData? tagIcon;

  /// Member / brand line; a link when [onEyebrowTap] is set.
  final String? eyebrow;
  final VoidCallback? onEyebrowTap;
  final String? heading;
  final String? description;
  final bool priceFirst;
  final bool divided;
  final String? location;
  final String? distance;

  /// Star rating out of 5, with the number of [reviews].
  final double? rating;
  final int? reviews;

  /// A score out of 10 with a [scoreLabel] such as "Very good"; shown instead
  /// of the star rating.
  final double? score;
  final String? scoreLabel;

  final String? price;
  final String? originalPrice;
  final String? discount;
  final String? pricePrefix;
  final String? priceNote;

  final VoidCallback? onTap;
  final AppCardAlign align;
  final AppCardLayout layout;
  final AppProductCardVariant variant;

  /// Colour role for the whole card; null is the default look.
  final AppCardColor? color;

  /// Buttons under the text (e.g. "Add to cart"). They take the card's
  /// colour roles.
  final Widget? actions;

  const AppProductCard({
    super.key,
    this.image,
    this.imageAlt,
    this.media,
    this.badge,
    this.badgeColor,
    this.badgeTone = AppBadgeTone.filled,
    this.isFavorite = false,
    this.onFavoriteChanged,
    this.tag,
    this.tagIcon,
    this.eyebrow,
    this.onEyebrowTap,
    this.heading,
    this.description,
    this.priceFirst = false,
    this.divided = false,
    this.location,
    this.distance,
    this.rating,
    this.reviews,
    this.score,
    this.scoreLabel,
    this.price,
    this.originalPrice,
    this.discount,
    this.pricePrefix,
    this.priceNote,
    this.onTap,
    this.align = AppCardAlign.start,
    this.layout = AppCardLayout.vertical,
    this.variant = AppProductCardVariant.plain,
    this.color,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final look = _Look.resolve(scheme, color);

    final shape = RoundedRectangleBorder(
      borderRadius: AppCardShape.large.borderRadius,
      side: variant == AppProductCardVariant.outlined
          ? BorderSide(color: look.outline)
          : BorderSide.none,
    );

    final body = _Body(card: this, look: look);

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            layout == AppCardLayout.horizontal &&
            constraints.maxWidth >= kCardHorizontalBreakpoint;

        if (!sideBySide) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(aspectRatio: 3 / 2, child: _buildMedia(context)),
              body,
            ],
          );
        }

        // The body sets the row height; the image covers its column.
        final mediaWidth = (constraints.maxWidth * 0.4).clamp(160.0, 9999.0);
        return Stack(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(start: mediaWidth),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: mediaWidth / 1.5),
                child: body,
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: mediaWidth,
              child: _buildMedia(context),
            ),
          ],
        );
      },
    );

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: look.card,
      shape: shape,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: look.on),
        child: IconTheme.merge(
          data: IconThemeData(color: look.on),
          child: onTap == null
              ? content
              : InkWell(onTap: onTap, customBorder: shape, child: content),
        ),
      ),
    );
  }

  Widget _buildMedia(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Stack(
        fit: StackFit.expand,
        children: [
          media ?? CardImage(url: image, alt: imageAlt),
          if (badge != null)
            PositionedDirectional(
              start: 10,
              top: 10,
              child: badgeColor == null
                  ? DecoratedBox(
                      decoration: ShapeDecoration(
                        color: scheme.primary,
                        shape: const StadiumBorder(),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Text(
                          badge!,
                          style: textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  : AppBadge(
                      label: badge!,
                      color: badgeColor!,
                      tone: badgeTone,
                    ),
            ),
          if (onFavoriteChanged != null)
            PositionedDirectional(
              end: 6,
              top: 6,
              child: IconButton(
                isSelected: isFavorite,
                tooltip: isFavorite
                    ? AppStrings.favoriteRemove
                    : AppStrings.favoriteAdd,
                icon: const Icon(Icons.favorite_border),
                selectedIcon: const Icon(Icons.favorite),
                style: IconButton.styleFrom(
                  backgroundColor: scheme.surface,
                  foregroundColor: isFavorite ? scheme.error : scheme.onSurface,
                ),
                onPressed: () => onFavoriteChanged!(!isFavorite),
              ),
            ),
        ],
      ),
    );
  }
}

/// Colours of one product card, resolved from the theme.
class _Look {
  final Color card;
  final Color body;
  final Color on;
  final Color onVariant;
  final Color accent;
  final Color onAccent;
  final Color outline;
  final Color emptyStar;
  final AppCardPalette? palette;

  const _Look({
    required this.card,
    required this.body,
    required this.on,
    required this.onVariant,
    required this.accent,
    required this.onAccent,
    required this.outline,
    required this.emptyStar,
    this.palette,
  });

  factory _Look.resolve(ColorScheme s, AppCardColor? color) {
    if (color == null) {
      return _Look(
        card: s.surface,
        body: s.surfaceContainer,
        on: s.onSurface,
        onVariant: s.onSurfaceVariant,
        accent: s.primary,
        onAccent: s.onPrimary,
        outline: s.outlineVariant,
        emptyStar: s.outline,
      );
    }
    final p = AppCardPalette.resolve(s, color);
    return _Look(
      card: p.container,
      body: p.container,
      on: p.on,
      onVariant: p.onVariant,
      accent: p.accent,
      onAccent: p.onAccent,
      outline: p.outline,
      emptyStar: p.onVariant,
      palette: p,
    );
  }
}

class _Body extends StatelessWidget {
  final AppProductCard card;
  final _Look look;

  const _Body({required this.card, required this.look});

  AppCardAlign get _align => card.align;

  @override
  Widget build(BuildContext context) {
    final children = card.priceFirst ? _priceFirst(context) : _classic(context);

    final actions = card.actions;
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: _align.cross,
      spacing: card.priceFirst ? (card.divided ? 12 : 16) : 6,
      children: [
        ...children,
        if (actions != null)
          Padding(
            padding: EdgeInsets.only(top: card.priceFirst ? 0 : 6),
            child:
                look.palette?.themeButtons(context, child: actions) ?? actions,
          ),
      ],
    );

    return ColoredBox(
      color: look.body,
      child: Padding(
        padding: card.priceFirst
            ? const EdgeInsets.all(16)
            : const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: SizedBox(width: double.infinity, child: column),
      ),
    );
  }

  // --- classic: tag, member, title, description, place, rating, price ------

  List<Widget> _classic(BuildContext context) => [
    ?_tag(context),
    ?_eyebrow(context),
    ?_heading(context),
    ?_description(context),
    if (card.location != null || card.distance != null)
      _placeRow(context, pin: false),
    ?_rating(context),
    ?_price(context),
  ];

  // --- price first ---------------------------------------------------------

  List<Widget> _priceFirst(BuildContext context) {
    final price = _price(context);
    final rating = _rating(context);
    final hasText = card.heading != null || card.description != null;
    final hasPlace =
        card.eyebrow != null || card.location != null || card.distance != null;

    return [
      ?_tag(context),
      if (price != null || rating != null)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (price != null) Flexible(child: price),
            if (price != null && rating != null) const SizedBox(width: 12),
            ?rating,
          ],
        ),
      if (hasText)
        Column(
          crossAxisAlignment: _align.cross,
          spacing: 8,
          children: [
            ?_heading(context),
            ?_description(context),
            if (!card.divided && card.eyebrow != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: _eyebrow(context),
              ),
          ],
        ),
      if (card.divided && hasPlace)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: _divider(context),
        ),
      if (card.divided && hasPlace) _placeBlock(context),
      if (!card.divided && (card.location != null || card.distance != null))
        _placeRow(context, pin: true),
    ];
  }

  Widget _divider(BuildContext context) =>
      Divider(height: 1, thickness: 1, color: look.outline);

  /// Member above, then place and distance, one line each.
  Widget _placeBlock(BuildContext context) => Column(
    crossAxisAlignment: _align.cross,
    spacing: 4,
    children: [
      if (card.eyebrow != null)
        SizedBox(
          width: double.infinity,
          child: _eyebrow(context, ellipsis: true)!,
        ),
      if (card.location != null || card.distance != null)
        _placeRow(context, pin: true, gap: 12),
    ],
  );

  // --- pieces --------------------------------------------------------------

  Widget? _tag(BuildContext context) {
    if (card.tag == null) return null;
    final style = Theme.of(
      context,
    ).textTheme.labelMedium?.copyWith(color: look.onVariant);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (card.tagIcon != null) ...[
          Icon(card.tagIcon, size: 16, color: look.accent),
          const SizedBox(width: 4),
        ],
        Text(card.tag!, style: style),
      ],
    );
  }

  Widget? _eyebrow(BuildContext context, {bool ellipsis = false}) {
    if (card.eyebrow == null) return null;
    final style = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: look.accent);
    final text = Text(
      card.eyebrow!,
      style: style,
      maxLines: ellipsis ? 1 : null,
      overflow: ellipsis ? TextOverflow.ellipsis : null,
    );
    if (card.onEyebrowTap == null) return text;

    return TextButton(
      onPressed: card.onEyebrowTap,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        foregroundColor: look.accent,
        alignment: AlignmentDirectional.centerStart,
        textStyle: style,
      ),
      child: Text(
        card.eyebrow!,
        maxLines: ellipsis ? 1 : null,
        overflow: ellipsis ? TextOverflow.ellipsis : null,
      ),
    );
  }

  Widget? _heading(BuildContext context) {
    if (card.heading == null) return null;
    final style = Theme.of(context).textTheme.titleMedium;
    return Semantics(
      header: true,
      child: _Clamped(
        text: card.heading!,
        style: style,
        lines: 2,
        reserve: card.priceFirst && !card.divided,
        align: _align.text,
      ),
    );
  }

  Widget? _description(BuildContext context) {
    if (card.description == null) return null;
    return _Clamped(
      text: card.description!,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: look.onVariant),
      lines: 2,
      reserve: card.priceFirst,
      align: _align.text,
    );
  }

  /// Place and distance. [pin] draws a location pin before the place.
  Widget _placeRow(BuildContext context, {required bool pin, double gap = 6}) {
    final style = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: look.onVariant);

    Widget? place;
    if (card.location != null) {
      place = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pin) ...[
            Icon(Icons.location_on, size: 16, color: look.accent),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              card.location!,
              style: style,
              maxLines: pin ? 1 : 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    Widget? distance;
    if (card.distance != null) {
      distance = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ExcludeSemantics(child: Icon(Icons.near_me, size: 16)),
          const SizedBox(width: 2),
          Text(card.distance!, style: style, softWrap: false),
        ],
      );
    }

    return SizedBox(
      width: double.infinity,
      child: Row(
        spacing: gap,
        mainAxisAlignment: _align == AppCardAlign.start
            ? MainAxisAlignment.spaceBetween
            : _align.main,
        children: [
          if (place != null) Flexible(child: place),
          ?distance,
        ],
      ),
    );
  }

  Widget? _rating(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = textTheme.bodyMedium?.copyWith(color: look.onVariant);
    final strong = style?.copyWith(color: look.on, fontWeight: FontWeight.w600);

    if (card.score != null) {
      final reviews = card.reviews;
      return Semantics(
        container: true,
        label: AppStrings.scoreOutOf10(card.score!, card.scoreLabel, reviews),
        excludeSemantics: true,
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 2,
          children: [
            DecoratedBox(
              decoration: ShapeDecoration(
                color: look.accent,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadiusDirectional.only(
                    topStart: Radius.circular(8),
                    topEnd: Radius.circular(8),
                    bottomEnd: Radius.circular(8),
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                child: Text(
                  '${card.score}',
                  style: textTheme.labelLarge?.copyWith(
                    color: look.onAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (card.scoreLabel != null) Text(card.scoreLabel!, style: strong),
            if (reviews != null)
              Text(AppStrings.reviewCount(reviews), style: style),
          ],
        ),
      );
    }

    final rating = card.rating;
    if (rating == null) return null;

    return Semantics(
      container: true,
      label: AppStrings.ratedOutOf5(rating, card.reviews),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (card.priceFirst)
            Icon(Icons.star, size: 18, color: look.accent)
          else
            _stars(rating),
          Text.rich(
            TextSpan(
              style: style,
              children: [
                TextSpan(text: '$rating', style: strong),
                if (!card.priceFirst) TextSpan(text: ' (${card.reviews ?? 0})'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stars(double rating) {
    final filled = rating.round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          i < filled
              ? Icon(Icons.star, size: 18, color: look.accent)
              : Icon(Icons.star_border, size: 18, color: look.emptyStar),
      ],
    );
  }

  Widget? _price(BuildContext context) {
    if (card.price == null && card.priceNote == null) return null;
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodyMedium?.copyWith(color: look.onVariant);
    final current =
        (card.priceFirst ? textTheme.titleLarge : textTheme.titleMedium)
            ?.copyWith(color: look.accent, fontWeight: FontWeight.w700);
    final emphasis = textTheme.bodyMedium?.copyWith(
      color: look.accent,
      fontWeight: FontWeight.w600,
    );

    InlineSpan prefix() => TextSpan(text: '${card.pricePrefix} ', style: muted);
    InlineSpan now() => TextSpan(text: card.price, style: current);
    InlineSpan was() => TextSpan(
      text: card.originalPrice,
      style: muted?.copyWith(decoration: TextDecoration.lineThrough),
    );
    InlineSpan off() => TextSpan(text: card.discount, style: emphasis);

    // Spaces between spans so the figures wrap like words.
    final spans = <InlineSpan>[
      if (card.pricePrefix != null) prefix(),
      if (card.priceFirst && card.price != null) now(),
      if (card.originalPrice != null) ...[
        if (card.priceFirst) const TextSpan(text: '  '),
        was(),
        if (!card.priceFirst) const TextSpan(text: '  '),
      ],
      if (!card.priceFirst && card.price != null) now(),
      if (card.discount != null) ...[const TextSpan(text: '  '), off()],
    ];

    final spoken = [
      if (card.pricePrefix != null) card.pricePrefix,
      if (card.price != null) card.price,
      if (card.originalPrice != null) 'was ${card.originalPrice}',
      if (card.discount != null) card.discount,
      if (card.priceNote != null) card.priceNote,
    ].whereType<String>().join(', ');

    return Semantics(
      container: true,
      label: spoken,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: _align.cross,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (spans.isNotEmpty)
            Text.rich(TextSpan(children: spans), textAlign: _align.text),
          if (card.priceNote != null)
            Text(
              card.priceNote!,
              style: textTheme.bodyMedium?.copyWith(color: look.accent),
            ),
        ],
      ),
    );
  }
}

/// Text limited to [lines] lines. With [reserve] it always takes the height of
/// [lines] lines, so cards in a row line up whatever the text length.
class _Clamped extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int lines;
  final bool reserve;
  final TextAlign align;

  const _Clamped({
    required this.text,
    required this.style,
    required this.lines,
    required this.reserve,
    required this.align,
  });

  @override
  Widget build(BuildContext context) {
    final size = style?.fontSize ?? 14;
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(size) * (style?.height ?? 1.2);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: reserve ? lineHeight * lines : 0),
      child: Text(
        text,
        style: style,
        maxLines: lines,
        overflow: TextOverflow.ellipsis,
        textAlign: align,
      ),
    );
  }
}
