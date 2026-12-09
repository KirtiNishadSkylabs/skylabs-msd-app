import 'package:flutter/material.dart';

import 'card_tokens.dart';

/// The basic card: an M3 container for any content.
///
/// [AppCardVariant.filled] is a tonal fill, [AppCardVariant.outlined] a
/// surface with an outline, [AppCardVariant.elevated] a lifted surface. With
/// [onTap] the whole card is one tap target with the M3 state layer.
class AppCard extends StatelessWidget {
  final AppCardVariant variant;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Read by screen readers for a tappable card. Defaults to the card's text.
  final String? semanticLabel;
  final Widget child;

  const AppCard({
    super.key,
    required this.child,
    this.variant = AppCardVariant.filled,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    this.onTap,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: AppCardShape.large.borderRadius,
      side: variant == AppCardVariant.outlined
          ? BorderSide(color: scheme.outlineVariant)
          : BorderSide.none,
    );

    Widget content = Padding(padding: padding, child: child);
    if (onTap != null) {
      content = InkWell(onTap: onTap, customBorder: shape, child: content);
    }

    final card = Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: shape,
      elevation: variant == AppCardVariant.elevated ? kCardElevation : 0,
      color: switch (variant) {
        AppCardVariant.filled => scheme.surfaceContainer,
        AppCardVariant.outlined => scheme.surface,
        AppCardVariant.elevated => scheme.surfaceContainerLow,
      },
      child: content,
    );

    if (onTap == null) {
      return Semantics(container: true, label: semanticLabel, child: card);
    }
    // One tap target: the card's text (or [semanticLabel]) is its label.
    return semanticLabel == null
        ? MergeSemantics(child: card)
        : Semantics(
            container: true,
            button: true,
            label: semanticLabel,
            onTap: onTap,
            excludeSemantics: true,
            child: card,
          );
  }
}
