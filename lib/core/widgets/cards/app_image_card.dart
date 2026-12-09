import 'package:flutter/material.dart';

import 'card_image.dart';
import 'card_tokens.dart';

/// A photo with a caption over a dark scrim (a "Cottages" tile). The whole
/// card is one tap target.
class AppImageCard extends StatelessWidget {
  final String? image;
  final String? imageAlt;
  final String? label;
  final VoidCallback? onTap;

  /// Width / height of the card.
  final double aspectRatio;

  const AppImageCard({
    super.key,
    this.image,
    this.imageAlt,
    this.label,
    this.onTap,
    this.aspectRatio = 3 / 4,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: AppCardShape.large.borderRadius,
    );

    final card = Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: shape,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CardImage(url: image, alt: label == null ? imageAlt : null),
            // Keeps the caption readable on any photo, in light and dark.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.center,
                  colors: [
                    scheme.scrim.withValues(alpha: 0.7),
                    scheme.scrim.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            if (label != null)
              PositionedDirectional(
                start: 14,
                end: 14,
                bottom: 12,
                child: Text(
                  label!,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: kOnScrim),
                ),
              ),
            if (onTap != null)
              Positioned.fill(
                child: InkWell(onTap: onTap, customBorder: shape),
              ),
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      button: onTap != null,
      label: label ?? imageAlt,
      excludeSemantics: true,
      onTap: onTap,
      child: card,
    );
  }
}
