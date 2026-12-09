import 'package:flutter/material.dart';

import 'card_surface.dart';
import 'card_tokens.dart';

/// A compact tile: optional icon, headline and supporting text, for things
/// like a category ("Massage · 48 deals"). With [onTap] the whole tile is one
/// link-like tap target.
class AppTileCard extends StatelessWidget {
  final IconData? icon;
  final String? headline;
  final String? text;
  final VoidCallback? onTap;
  final AppCardColor color;
  final AppCardVariant variant;
  final AppCardShape shape;
  final AppCardIconStyle iconStyle;
  final AppCardIconShape iconShape;
  final AppCardAlign align;

  /// Extra content under the text.
  final Widget? child;

  const AppTileCard({
    super.key,
    this.icon,
    this.headline,
    this.text,
    this.onTap,
    this.color = AppCardColor.surface,
    this.variant = AppCardVariant.outlined,
    this.shape = AppCardShape.large,
    this.iconStyle = AppCardIconStyle.filled,
    this.iconShape = AppCardIconShape.medium,
    this.align = AppCardAlign.start,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppCardPalette.resolve(theme.colorScheme, color);

    final content = Column(
      crossAxisAlignment: align.cross,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCardIcon(
              icon: icon!,
              style: iconStyle,
              shape: iconShape,
              palette: palette,
            ),
          ),
        if (headline != null)
          Semantics(
            header: true,
            child: Text(
              headline!,
              textAlign: align.text,
              style: theme.textTheme.titleMedium,
            ),
          ),
        if (text != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              text!,
              textAlign: align.text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.onVariant,
              ),
            ),
          ),
        ?child,
      ],
    );

    final card = AppCardSurface(
      palette: palette,
      variant: variant,
      shape: shape,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: SizedBox(width: double.infinity, child: content),
    );

    // One focusable item reading "headline, text" when the tile is tappable.
    return onTap == null
        ? Semantics(container: true, child: card)
        : MergeSemantics(child: card);
  }
}
