import 'package:flutter/material.dart';

/// How a card is drawn: tonal fill, outline, or lifted by elevation.
enum AppCardVariant { filled, outlined, elevated }

/// Colour role of a card. [surface] is the default, [none] has no fill.
enum AppCardColor {
  none,
  surface,
  surfaceHigh,
  primary,
  secondary,
  tertiary,
  inverse,
}

/// Corner size, from the Material 3 shape scale.
enum AppCardShape {
  none(0),
  extraSmall(4),
  small(8),
  medium(12),
  large(16),
  extraLarge(28),
  full(999);

  final double radius;

  const AppCardShape(this.radius);

  BorderRadius get borderRadius => BorderRadius.circular(radius);
}

/// How the leading icon of a feature or tile card is drawn.
enum AppCardIconStyle {
  /// Accent colour behind the icon.
  filled,

  /// Tonal container behind the icon.
  tonal,

  /// Light surface behind the icon.
  surface,

  /// No background, the icon takes the accent colour.
  plain,
}

enum AppCardIconShape { none, small, medium, large, full }

/// Horizontal alignment of the card content.
enum AppCardAlign { start, center, end }

/// [vertical] stacks media above the text, [horizontal] puts it beside it.
/// A horizontal card is only side by side when it is wide enough
/// ([AppCardLayoutBreakpoint]); narrower it stacks, like a container query.
enum AppCardLayout { vertical, horizontal }

/// A horizontal card needs at least this much width to sit side by side.
const double kCardHorizontalBreakpoint = 600;

/// Elevation of an elevated card (Material 3 level 1).
const double kCardElevation = 1;

extension AppCardAlignX on AppCardAlign {
  CrossAxisAlignment get cross => switch (this) {
    AppCardAlign.start => CrossAxisAlignment.start,
    AppCardAlign.center => CrossAxisAlignment.center,
    AppCardAlign.end => CrossAxisAlignment.end,
  };

  MainAxisAlignment get main => switch (this) {
    AppCardAlign.start => MainAxisAlignment.start,
    AppCardAlign.center => MainAxisAlignment.center,
    AppCardAlign.end => MainAxisAlignment.end,
  };

  TextAlign get text => switch (this) {
    AppCardAlign.start => TextAlign.start,
    AppCardAlign.center => TextAlign.center,
    AppCardAlign.end => TextAlign.end,
  };
}

extension AppCardIconShapeX on AppCardIconShape {
  BorderRadius get borderRadius => BorderRadius.circular(switch (this) {
    AppCardIconShape.none => 0,
    AppCardIconShape.small => 8,
    AppCardIconShape.medium => 12,
    AppCardIconShape.large => 16,
    AppCardIconShape.full => 999,
  });
}

/// The colours a card hands to its content, resolved from the app's
/// [ColorScheme] for one [AppCardColor]. Every pair is an M3 role and its
/// matching "on" colour, so contrast follows the theme (light, dark, high
/// contrast) without any hard-coded colour.
@immutable
class AppCardPalette {
  /// Card fill.
  final Color container;

  /// Text and icons on [container].
  final Color on;

  /// Secondary text on [container].
  final Color onVariant;

  /// Emphasis colour: filled icon background, filled button, links.
  final Color accent;
  final Color onAccent;

  /// Tonal icon background and its content colour.
  final Color tonal;
  final Color onTonal;

  /// Outline of an outlined card.
  final Color outline;

  const AppCardPalette({
    required this.container,
    required this.on,
    required this.onVariant,
    required this.accent,
    required this.onAccent,
    required this.tonal,
    required this.onTonal,
    required this.outline,
  });

  factory AppCardPalette.resolve(ColorScheme s, AppCardColor color) {
    final base = AppCardPalette(
      container: s.surfaceContainerLow,
      on: s.onSurface,
      onVariant: s.onSurfaceVariant,
      accent: s.primary,
      onAccent: s.onPrimary,
      tonal: s.primaryContainer,
      onTonal: s.onPrimaryContainer,
      outline: s.outlineVariant,
    );

    AppCardPalette tinted({
      required Color container,
      required Color on,
      required Color accent,
      required Color onAccent,
      required Color onTonal,
    }) => AppCardPalette(
      container: container,
      on: on,
      onVariant: on,
      accent: accent,
      onAccent: onAccent,
      tonal: s.surfaceContainerLowest,
      onTonal: onTonal,
      outline: s.outlineVariant,
    );

    return switch (color) {
      AppCardColor.surface => base,
      AppCardColor.none => base.copyWith(container: Colors.transparent),
      AppCardColor.surfaceHigh => base.copyWith(
        container: s.surfaceContainerHigh,
      ),
      AppCardColor.primary => tinted(
        container: s.primaryContainer,
        on: s.onPrimaryContainer,
        accent: s.primary,
        onAccent: s.onPrimary,
        onTonal: s.primary,
      ),
      AppCardColor.secondary => tinted(
        container: s.secondaryContainer,
        on: s.onSecondaryContainer,
        accent: s.secondary,
        onAccent: s.onSecondary,
        onTonal: s.secondary,
      ),
      AppCardColor.tertiary => tinted(
        container: s.tertiaryContainer,
        on: s.onTertiaryContainer,
        accent: s.tertiary,
        onAccent: s.onTertiary,
        onTonal: s.tertiary,
      ),
      AppCardColor.inverse => AppCardPalette(
        container: s.inverseSurface,
        on: s.onInverseSurface,
        onVariant: s.onInverseSurface,
        accent: s.inversePrimary,
        onAccent: s.onPrimaryFixed,
        tonal: s.primary,
        onTonal: s.onPrimary,
        outline: s.outline,
      ),
    };
  }

  AppCardPalette copyWith({Color? container}) => AppCardPalette(
    container: container ?? this.container,
    on: on,
    onVariant: onVariant,
    accent: accent,
    onAccent: onAccent,
    tonal: tonal,
    onTonal: onTonal,
    outline: outline,
  );

  /// Gives buttons placed inside the card the card's colour roles, so a
  /// primary action on a tertiary card is tertiary. With the default colour
  /// this equals Material's own button colours.
  Widget themeButtons(BuildContext context, {required Widget child}) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: onAccent,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: accent),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(foregroundColor: onVariant),
        ),
      ),
      child: child,
    );
  }
}

/// Text drawn on a photo under the dark scrim. The scrim is black in light and
/// dark themes alike, so this stays light in both: it is not a theme role.
const Color kOnScrim = Color(0xFFFFFFFF);
