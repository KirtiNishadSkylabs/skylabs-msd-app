import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/bloc/nav_counts_cubit.dart';
import '../../../shared/models/action_outcome.dart';
import '../../../shared/utils/action_feedback.dart';
import '../model/order.dart';
import '../model/repositories/checkout_repository.dart';
import '../widgets/checkout_steps.dart';
import '../widgets/order_summary_card.dart';
import 'checkout_screen.dart';

/// Route arguments for [PaymentScreen] (passed via `GoRouter` `extra`).
class PaymentArgs {
  final PlacedOrder order;

  /// The cart rows that were ordered; used for the item images.
  final List<CheckoutLine> lines;

  const PaymentArgs({required this.order, this.lines = const []});
}

/// Step 2 of checkout: choose Online (Razorpay) or Cash on delivery and pay
/// for [order], with the order summary underneath.
class PaymentScreen extends StatefulWidget {
  final PlacedOrder order;
  final List<CheckoutLine> lines;

  const PaymentScreen({super.key, required this.order, this.lines = const []});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  /// Razorpay credentials aren't available yet; while false, paying only shows
  /// a "coming soon" snackbar. Set to true to enable the real payment flow.
  static const bool _paymentEnabled = false;

  PaymentMethod _method = PaymentMethod.online;
  bool _busy = false;
  Razorpay? _razorpay; // created on first online payment

  PlacedOrder get _order => widget.order;

  @override
  void dispose() {
    _razorpay?.clear();
    super.dispose();
  }

  void _select(PaymentMethod m) {
    if (!_busy) setState(() => _method = m);
  }

  void _report(ActionOutcome outcome) {
    if (mounted) showOutcome(context, outcome);
  }

  Future<void> _pay() async {
    if (_busy) return;
    if (!_paymentEnabled) {
      _report(const ActionOutcome.ok(AppStrings.paymentSoon));
      return;
    }
    if (_method == PaymentMethod.cashOnDelivery) {
      // The backend only has the Razorpay pay call; there is no COD call yet.
      _report(const ActionOutcome.failed(AppStrings.codUnavailable));
      return;
    }
    setState(() => _busy = true);
    final result = await context.read<CheckoutRepository>().pay(_order.id);
    if (!mounted) return;
    result.match((failure) {
      setState(() => _busy = false);
      _report(ActionOutcome.failed(failure.message));
    }, _openRazorpay);
  }

  void _openRazorpay(PaymentIntent intent) {
    if (!intent.canOpenRazorpay) {
      setState(() => _busy = false);
      _report(const ActionOutcome.failed(AppStrings.paymentUnavailable));
      return;
    }
    final razorpay = _razorpay ??= Razorpay()
      ..on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess)
      ..on(Razorpay.EVENT_PAYMENT_ERROR, _onError)
      ..on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {});
    try {
      razorpay.open({
        'key': intent.razorpayKey,
        'order_id': intent.razorpayOrderId,
        'currency': intent.currency,
        'name': 'MSD',
        'description': _order.vendorName ?? 'Order payment',
        'prefill': {
          'contact': _order.contactPhone,
          'email': _order.contactEmail,
        },
      });
    } catch (_) {
      setState(() => _busy = false);
      _report(const ActionOutcome.failed(AppStrings.paymentUnavailable));
    }
  }

  void _onSuccess(PaymentSuccessResponse response) =>
      _finish(AppStrings.paymentSuccess);

  void _onError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _busy = false);
    // Razorpay code 0 = the customer closed the sheet.
    _report(
      ActionOutcome.failed(
        response.code == Razorpay.PAYMENT_CANCELLED
            ? AppStrings.paymentCancelled
            : AppStrings.paymentFailed,
      ),
    );
  }

  /// Paid / placed: the cart is now empty on the server, so refresh badges
  /// and return to the home screen.
  void _finish(String message) {
    if (!mounted) return;
    context.read<NavCountsCubit>().refresh();
    final router = GoRouter.of(context);
    router.go(RoutesName.homeScreen);
    _report(ActionOutcome.ok(message));
  }

  List<SummaryEntry> get _entries {
    final images = {for (final l in widget.lines) l.item.ref.id: l.item.image};
    return [
      for (final i in _order.items)
        SummaryEntry(
          title: i.name,
          isDeal: i.isDeal,
          source: [
            i.vendorName,
            i.branchName,
          ].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
          quantity: i.quantity,
          total: i.lineTotal,
          image: images[i.catalogId],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final amount = Formatters.price(_order.total);
    final online = _method == PaymentMethod.online;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.checkoutTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const CheckoutSteps(current: 2),
            const SizedBox(height: 24),
            Text(AppStrings.paymentTitle, style: textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              AppStrings.paymentIntro,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const Divider(height: 32),
            Row(
              children: [
                _IconTile(icon: Icons.location_on_outlined),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    AppStrings.deliveringTo,
                    style: textTheme.titleSmall,
                  ),
                ),
                TextButton(
                  onPressed: _busy ? null : () => context.pop(),
                  child: const Text(AppStrings.editDetails),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(_order.deliveryText, style: textTheme.bodyMedium),
            const Divider(height: 32),
            Text(
              AppStrings.paymentMethod,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            RadioGroup<PaymentMethod>(
              groupValue: _method,
              onChanged: (m) {
                if (!_busy && m != null) setState(() => _method = m);
              },
              child: Column(
                children: [
                  _MethodTile(
                    selected: online,
                    onTap: () => _select(PaymentMethod.online),
                    method: PaymentMethod.online,
                    icon: Icons.account_balance_wallet_outlined,
                    title: AppStrings.payOnline,
                    subtitle: AppStrings.payOnlineHint,
                  ),
                  const SizedBox(height: 12),
                  _MethodTile(
                    selected: !online,
                    onTap: () => _select(PaymentMethod.cashOnDelivery),
                    method: PaymentMethod.cashOnDelivery,
                    icon: Icons.payments_outlined,
                    title: AppStrings.payCod,
                    subtitle: AppStrings.payCodHint,
                  ),
                ],
              ),
            ),
            const Divider(height: 32),
            Text(
              AppStrings.payingTo(amount, _order.vendorName),
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => context.pop(),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text(AppStrings.back),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _busy ? null : _pay,
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            online
                                ? AppStrings.payAmount(amount)
                                : AppStrings.placeOrder,
                          ),
                  ),
                ),
              ],
            ),
            if (online) ...[
              const SizedBox(height: 12),
              Text(
                AppStrings.razorpayNote,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 24),
            OrderSummaryCard(entries: _entries, total: _order.total),
          ],
        ),
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  final IconData icon;

  const _IconTile({required this.icon});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: colorScheme.onSurfaceVariant),
    );
  }
}

/// A selectable payment option; reads/writes the surrounding [RadioGroup].
class _MethodTile extends StatelessWidget {
  final PaymentMethod method;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _MethodTile({
    required this.method,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected
          ? colorScheme.primaryContainer
          : colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? colorScheme.primary : colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Radio<PaymentMethod>(value: method),
              const SizedBox(width: 4),
              _IconTile(icon: icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
