import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../checkout/model/order.dart';
import '../../info/bloc/info_cubit.dart';
import '../model/repositories/account_repository.dart';

/// The signed-in user's orders, newest first.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => InfoCubit<List<PlacedOrder>>(
        context.read<AccountRepository>().getOrders,
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.myOrders)),
        body:
            BlocBuilder<
              InfoCubit<List<PlacedOrder>>,
              InfoState<List<PlacedOrder>>
            >(
              builder: (context, state) => switch (state) {
                InfoLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                InfoError(:final message) => AppErrorView(
                  message: message,
                  onRetry: context.read<InfoCubit<List<PlacedOrder>>>().load,
                ),
                InfoLoaded(:final data) =>
                  data.isEmpty
                      ? const _EmptyOrders()
                      : RefreshIndicator(
                          onRefresh: context
                              .read<InfoCubit<List<PlacedOrder>>>()
                              .load,
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                            itemCount: data.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, i) => _OrderCard(order: data[i]),
                          ),
                        ),
              },
            ),
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 56,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(AppStrings.ordersEmpty, style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              AppStrings.ordersEmptyHint,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final PlacedOrder order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final date = Formatters.date(order.createdAt);
    final delivery = order.deliveryText;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.orderShortId(order.id),
                      style: textTheme.titleMedium,
                    ),
                    if (date.isNotEmpty || order.vendorName != null)
                      Text(
                        [
                          if (date.isNotEmpty) date,
                          ?order.vendorName,
                        ].join(' · '),
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              _StatusChip(status: order.status),
            ],
          ),
          if (order.items.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: colorScheme.outlineVariant),
            const SizedBox(height: 12),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      item.isDeal
                          ? Icons.local_offer_outlined
                          : Icons.shopping_bag_outlined,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.quantity > 1
                            ? '${item.name} × ${item.quantity}'
                            : item.name,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      Formatters.price(item.lineTotal),
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
          ],
          if (delivery.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    delivery,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Divider(height: 1, color: colorScheme.outlineVariant),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                AppStrings.orderItemsCount(order.items.length),
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(AppStrings.total, style: textTheme.labelLarge),
              const SizedBox(width: 8),
              Text(Formatters.price(order.total), style: textTheme.titleMedium),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final s = status.toLowerCase();
    final (
      Color bg,
      Color fg,
    ) = RegExp(r'cancel|fail|reject|refund').hasMatch(s)
        ? (colorScheme.errorContainer, colorScheme.onErrorContainer)
        : RegExp(r'deliver|complet|paid|confirm|success').hasMatch(s)
        ? (colorScheme.primaryContainer, colorScheme.onPrimaryContainer)
        : (colorScheme.tertiaryContainer, colorScheme.onTertiaryContainer);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        Formatters.statusLabel(status),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
      ),
    );
  }
}
