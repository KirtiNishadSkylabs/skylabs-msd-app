import 'package:flutter/material.dart';

import 'card_tokens.dart';

/// A short statement with an icon: "Trusted 24/7 customer service".
/// Not interactive.
class AppInfoCard extends StatelessWidget {
  final IconData? icon;
  final String? heading;
  final String? subheading;
  final AppCardAlign align;

  /// Replaces [icon] with your own graphic (e.g. a logo).
  final Widget? media;

  const AppInfoCard({
    super.key,
    this.icon,
    this.heading,
    this.subheading,
    this.media,
    this.align = AppCardAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: AppCardShape.large.borderRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: align.cross,
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              if (media != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 72),
                  child: media,
                )
              else if (icon != null)
                ExcludeSemantics(
                  child: Icon(icon, size: 44, color: scheme.primary),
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
          ),
        ),
      ),
    );
  }
}
