import 'package:flutter/material.dart';

import 'card_image.dart';
import 'card_surface.dart';
import 'card_tokens.dart';

/// A promotional card: optional image or icon, headline, text and a call to
/// action (or your own [actions]).
///
/// [layout] `horizontal` puts the copy and the action side by side when the
/// card is wide enough ([kCardHorizontalBreakpoint]); narrower it stacks.
class AppFeatureCard extends StatelessWidget {
  final IconData? icon;
  final String? headline;
  final String? text;

  /// Built-in call to action; needs [onCtaPressed].
  final String? ctaLabel;
  final VoidCallback? onCtaPressed;

  /// Icon shown after the call-to-action label (e.g. `Icons.arrow_forward`).
  final IconData? ctaIcon;

  /// Colour role of the call to action when it should differ from the card's.
  final AppCardColor? ctaColor;
  final AppCardColor color;
  final AppCardVariant variant;
  final AppCardShape shape;
  final AppCardIconStyle iconStyle;
  final AppCardIconShape iconShape;
  final AppCardLayout layout;

  /// Image URL (or `assets/...`) and its alt text.
  final String? image;
  final String? imageAlt;

  /// Your own buttons, used instead of the built-in call to action. They take
  /// the card's colour roles.
  final List<Widget> actions;

  /// Extra content under the text.
  final Widget? child;

  const AppFeatureCard({
    super.key,
    this.icon,
    this.headline,
    this.text,
    this.ctaLabel,
    this.onCtaPressed,
    this.ctaIcon,
    this.ctaColor,
    this.color = AppCardColor.surface,
    this.variant = AppCardVariant.filled,
    this.shape = AppCardShape.extraLarge,
    this.iconStyle = AppCardIconStyle.filled,
    this.iconShape = AppCardIconShape.medium,
    this.layout = AppCardLayout.vertical,
    this.image,
    this.imageAlt,
    this.actions = const [],
    this.child,
  }) : assert(
         ctaLabel == null || onCtaPressed != null,
         'ctaLabel needs onCtaPressed',
       );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppCardPalette.resolve(theme.colorScheme, color);
    final ctaPalette = ctaColor == null
        ? palette
        : AppCardPalette.resolve(theme.colorScheme, ctaColor!);

    Widget? actionRow;
    if (ctaLabel != null || actions.isNotEmpty) {
      actionRow = ctaPalette.themeButtons(
        context,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (ctaLabel != null && actions.isEmpty)
              ctaIcon == null
                  ? FilledButton(
                      onPressed: onCtaPressed,
                      child: Text(ctaLabel!),
                    )
                  : FilledButton.icon(
                      onPressed: onCtaPressed,
                      iconAlignment: IconAlignment.end,
                      icon: Icon(ctaIcon),
                      label: Text(ctaLabel!),
                    ),
            ...actions,
          ],
        ),
      );
    }

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (headline != null)
          Semantics(
            header: true,
            child: Text(headline!, style: theme.textTheme.titleLarge),
          ),
        if (text != null)
          Padding(
            padding: EdgeInsets.only(top: headline == null ? 0 : 8),
            child: Text(
              text!,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: palette.onVariant,
              ),
            ),
          ),
        ?child,
      ],
    );

    final media = image == null
        ? null
        : CardImage(
            url: image,
            alt: imageAlt,
            borderRadius: AppCardShape.medium.borderRadius,
          );
    final leadingIcon = icon == null
        ? null
        : AppCardIcon(
            icon: icon!,
            style: iconStyle,
            shape: iconShape,
            palette: palette,
          );

    return AppCardSurface(
      palette: palette,
      variant: variant,
      shape: shape,
      padding: const EdgeInsets.all(24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sideBySide =
              layout == AppCardLayout.horizontal &&
              constraints.maxWidth > kCardHorizontalBreakpoint;

          if (sideBySide) {
            return Row(
              children: [
                if (media != null)
                  SizedBox(
                    width: (constraints.maxWidth * 0.4).clamp(0, 320),
                    child: AspectRatio(aspectRatio: 4 / 3, child: media),
                  ),
                if (media != null) const SizedBox(width: 24),
                ?leadingIcon,
                if (leadingIcon != null) const SizedBox(width: 24),
                Expanded(child: copy),
                if (actionRow != null) ...[
                  const SizedBox(width: 24),
                  actionRow,
                ],
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (media != null) AspectRatio(aspectRatio: 16 / 9, child: media),
              if (media != null) const SizedBox(height: 16),
              ?leadingIcon,
              if (leadingIcon != null) const SizedBox(height: 16),
              copy,
              if (actionRow != null) ...[const SizedBox(height: 16), actionRow],
            ],
          );
        },
      ),
    );
  }
}
