import 'package:flutter/material.dart';

import 'card_tokens.dart';

/// Material 3 state-layer opacities for hover, focus and press.
const double _hoverOpacity = 0.08;
const double _focusOpacity = 0.10;
const double _pressedOpacity = 0.10;

/// The container shared by the colour-aware cards (tile, feature): an M3
/// [Card] filled with the palette's colour, outlined or elevated, with an
/// optional whole-card tap target that shows the M3 state layer.
class AppCardSurface extends StatelessWidget {
  final AppCardPalette palette;
  final AppCardVariant variant;
  final AppCardShape shape;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Widget child;

  const AppCardSurface({
    super.key,
    required this.palette,
    required this.variant,
    required this.shape,
    required this.padding,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // An outlined card keeps a transparent 1px border otherwise, so the
    // content does not shift between variants.
    final border = RoundedRectangleBorder(
      borderRadius: shape.borderRadius,
      side: BorderSide(
        color: variant == AppCardVariant.outlined
            ? palette.outline
            : Colors.transparent,
      ),
    );

    Widget content = Padding(padding: padding, child: child);
    if (onTap != null) {
      content = InkWell(
        onTap: onTap,
        customBorder: border,
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return palette.on.withValues(alpha: _pressedOpacity);
          }
          if (states.contains(WidgetState.focused)) {
            return palette.on.withValues(alpha: _focusOpacity);
          }
          if (states.contains(WidgetState.hovered)) {
            return palette.on.withValues(alpha: _hoverOpacity);
          }
          return null;
        }),
        child: content,
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      color: palette.container,
      elevation: variant == AppCardVariant.elevated ? kCardElevation : 0,
      shape: border,
      clipBehavior: Clip.antiAlias,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: palette.on),
        child: IconTheme.merge(
          data: IconThemeData(color: palette.on),
          child: content,
        ),
      ),
    );
  }
}

/// The leading icon of a feature or tile card.
class AppCardIcon extends StatelessWidget {
  final IconData icon;
  final AppCardIconStyle style;
  final AppCardIconShape shape;
  final AppCardPalette palette;

  const AppCardIcon({
    super.key,
    required this.icon,
    required this.style,
    required this.shape,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (style) {
      AppCardIconStyle.filled => (palette.accent, palette.onAccent),
      AppCardIconStyle.tonal => (palette.tonal, palette.onTonal),
      AppCardIconStyle.surface => (
        scheme.surfaceContainerLowest,
        scheme.primary,
      ),
      AppCardIconStyle.plain => (null, palette.accent),
    };

    // Decorative: the card's text carries the meaning.
    final glyph = ExcludeSemantics(child: Icon(icon, color: foreground));
    if (style == AppCardIconStyle.plain) return glyph;

    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: shape.borderRadius,
      ),
      child: glyph,
    );
  }
}
