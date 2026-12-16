import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';

/// One row of the order summary.
class SummaryEntry {
  final String title;
  final bool isDeal;
  final String source;
  final int quantity;
  final double total;
  final String? image;

  const SummaryEntry({
    required this.title,
    required this.isDeal,
    required this.source,
    required this.quantity,
    required this.total,
    this.image,
  });
}

/// "PlacedOrder Summary" card shared by the details and payment steps.
class OrderSummaryCard extends StatelessWidget {
  final List<SummaryEntry> entries;
  final double total;

  const OrderSummaryCard({
    super.key,
    required this.entries,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.orderSummary, style: textTheme.titleLarge),
            const SizedBox(height: 16),
            if (entries.isEmpty)
              const Text(AppStrings.checkoutEmpty)
            else
              for (var i = 0; i < entries.length; i++) ...[
                if (i > 0) const Divider(height: 24),
                _Row(entry: entries[i]),
              ],
            const Divider(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.total,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  Formatters.price(total),
                  style: textTheme.headlineSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final SummaryEntry entry;

  const _Row({required this.entry});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 64,
            height: 64,
            child: AppNetworkImage(url: entry.image, width: 64),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  entry.isDeal ? AppStrings.dealBadge : AppStrings.productBadge,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(entry.title, style: textTheme.titleSmall),
              if (entry.source.isNotEmpty) Text(entry.source, style: muted),
              Text('× ${entry.quantity}', style: muted),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          Formatters.price(entry.total),
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
