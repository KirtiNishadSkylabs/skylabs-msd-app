import 'package:flutter/material.dart';

enum AppBadgeColor { primary, secondary, tertiary, error }

/// [filled] uses the strong colour, [tonal] its container colour.
enum AppBadgeTone { filled, tonal }

/// A text badge (a tag on a card image such as "New" or "Hot"). Flutter's own
/// [Badge] decorates another widget; this is the standalone label.
class AppBadge extends StatelessWidget {
  final String label;
  final AppBadgeColor color;
  final AppBadgeTone tone;

  const AppBadge({
    super.key,
    required this.label,
    this.color = AppBadgeColor.primary,
    this.tone = AppBadgeTone.filled,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch ((color, tone)) {
      (AppBadgeColor.primary, AppBadgeTone.filled) => (
        scheme.primary,
        scheme.onPrimary,
      ),
      (AppBadgeColor.secondary, AppBadgeTone.filled) => (
        scheme.secondary,
        scheme.onSecondary,
      ),
      (AppBadgeColor.tertiary, AppBadgeTone.filled) => (
        scheme.tertiary,
        scheme.onTertiary,
      ),
      (AppBadgeColor.error, AppBadgeTone.filled) => (
        scheme.error,
        scheme.onError,
      ),
      (AppBadgeColor.primary, AppBadgeTone.tonal) => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      (AppBadgeColor.secondary, AppBadgeTone.tonal) => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      (AppBadgeColor.tertiary, AppBadgeTone.tonal) => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      (AppBadgeColor.error, AppBadgeTone.tonal) => (
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
    };

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
