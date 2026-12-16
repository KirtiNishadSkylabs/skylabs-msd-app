import 'package:flutter/material.dart';

import '../app_network_image.dart';

/// A card's image, decoded no larger than the space it is shown in, so a list
/// of cards never holds full-size photos in memory. Without [alt] the image is
/// decorative (hidden from screen readers).
class CardImage extends StatelessWidget {
  final String? url;
  final String? alt;
  final BorderRadius? borderRadius;
  final BoxFit fit;

  /// Shimmer while the image downloads.
  final bool shimmer;

  const CardImage({
    super.key,
    required this.url,
    this.alt,
    this.borderRadius,
    this.fit = BoxFit.cover,
    this.shimmer = false,
  });

  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) => AppNetworkImage(
        url: url,
        semanticLabel: alt,
        borderRadius: borderRadius,
        fit: fit,
        shimmer: shimmer,
        width: constraints.hasBoundedWidth ? constraints.maxWidth : null,
        height: constraints.hasBoundedHeight ? constraints.maxHeight : null,
        cacheWidth: constraints.hasBoundedWidth
            ? (constraints.maxWidth * pixelRatio).round()
            : null,
      ),
    );
  }
}
