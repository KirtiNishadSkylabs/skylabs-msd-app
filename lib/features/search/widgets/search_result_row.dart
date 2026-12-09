import 'package:flutter/material.dart';

import '../../../core/widgets/app_network_image.dart';

/// Compact row for the search panel: image, title, member, place + distance,
/// price.
class SearchResultRow extends StatelessWidget {
  final String? imageUrl;
  final String title;
  final String? member;
  final String? place;
  final String? distanceText;
  final String? priceText;
  final VoidCallback? onTap;

  const SearchResultRow({
    super.key,
    required this.title,
    this.imageUrl,
    this.member,
    this.place,
    this.distanceText,
    this.priceText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final sub = [
      member,
      place,
      distanceText,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    return ListTile(
      onTap: onTap,
      leading: SizedBox(
        width: 48,
        height: 48,
        child: AppNetworkImage(
          url: imageUrl,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: sub.isEmpty
          ? null
          : Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: muted,
            ),
      trailing: priceText == null || priceText!.isEmpty
          ? null
          : Text(
              priceText!,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}
