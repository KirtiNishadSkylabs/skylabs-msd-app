import 'package:flutter/material.dart';

import 'skeleton.dart';

/// Network (or bundled `assets/...`) image with a loading placeholder and an
/// icon fallback on error / null.
///
/// Images load lazily: nothing is requested until the widget is built, and
/// lists / pages build only what is on screen. [cacheWidth] limits the
/// decoded size to what is displayed, so large photos do not fill memory.
///
/// Pass [semanticLabel] (alt text) for an informative image; without it the
/// image is decorative and hidden from screen readers.
class AppNetworkImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  /// Decode the image at most this many pixels wide.
  final int? cacheWidth;

  /// Shows a shimmer, not an icon, while the image downloads.
  final bool shimmer;

  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.semanticLabel,
    this.cacheWidth,
    this.shimmer = false,
  });

  static bool _isAsset(String url) => url.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    Widget placeholder(IconData icon) => ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Center(child: Icon(icon, color: colorScheme.onSurfaceVariant)),
    );

    final imageUrl = url;
    final decorative = semanticLabel == null || semanticLabel!.isEmpty;

    Widget image;
    if (imageUrl == null || imageUrl.isEmpty) {
      image = placeholder(Icons.image_outlined);
    } else if (_isAsset(imageUrl)) {
      image = Image.asset(
        imageUrl,
        fit: fit,
        cacheWidth: cacheWidth,
        semanticLabel: semanticLabel,
        excludeFromSemantics: decorative,
        errorBuilder: (_, _, _) => placeholder(Icons.broken_image_outlined),
      );
    } else {
      image = Image.network(
        imageUrl,
        fit: fit,
        cacheWidth: cacheWidth,
        semanticLabel: semanticLabel,
        excludeFromSemantics: decorative,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : shimmer
            ? const Shimmer(child: SkeletonBox(radius: 0))
            : placeholder(Icons.hourglass_empty_rounded),
        errorBuilder: (_, _, _) => placeholder(Icons.broken_image_outlined),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: SizedBox(width: width, height: height, child: image),
    );
  }
}
