import 'package:flutter/material.dart';

import 'card_image.dart';
import 'card_tokens.dart';

/// A square photo with a heading and a supporting line under it
/// ("Los Angeles · 4,781 properties"), and an optional tag on the photo.
class AppCategoryCard extends StatelessWidget {
  final String? image;
  final String? imageAlt;
  final String? heading;
  final String? subheading;
  final String? tag;
  final VoidCallback? onTap;
  final AppCardAlign align;

  const AppCategoryCard({
    super.key,
    this.image,
    this.imageAlt,
    this.heading,
    this.subheading,
    this.tag,
    this.onTap,
    this.align = AppCardAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final photoShape = AppCardShape.large.borderRadius;

    final card = Column(
      crossAxisAlignment: align.cross,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: photoShape,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CardImage(url: image, alt: heading == null ? imageAlt : null),
                if (tag != null)
                  PositionedDirectional(
                    start: 10,
                    top: 10,
                    child: DecoratedBox(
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
                          tag!,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (onTap != null)
                  Positioned.fill(
                    child: InkWell(
                      onTap: onTap,
                      customBorder: RoundedRectangleBorder(
                        borderRadius: photoShape,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (heading != null)
          Semantics(
            header: true,
            child: Text(
              heading!,
              style: theme.textTheme.titleMedium,
              textAlign: align.text,
            ),
          ),
        if (subheading != null)
          Text(
            subheading!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: align.text,
          ),
      ],
    );

    return Semantics(
      container: true,
      button: onTap != null,
      onTap: onTap,
      label: [heading, subheading, tag].whereType<String>().join(', '),
      excludeSemantics: true,
      child: card,
    );
  }
}
