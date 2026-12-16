import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/data/indian_states.dart';
import '../../../shared/models/catalog_ref.dart';
import '../../../shared/models/saved_item.dart';
import '../../../shared/utils/action_feedback.dart';
import '../../../shared/models/action_outcome.dart';
import '../model/checkout_details.dart';
import '../model/repositories/checkout_repository.dart';
import '../widgets/checkout_steps.dart';
import '../widgets/order_summary_card.dart';
import '../../../core/routing/routes_name.dart';
import 'payment_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One cart row going to checkout, with the quantity chosen in the cart.
class CheckoutLine {
  final SavedItem item;
  final int quantity;

  const CheckoutLine(this.item, this.quantity);

  double get total => (item.price ?? 0) * quantity;
}

/// Route arguments for [CheckoutScreen] (passed via `GoRouter` `extra`).
class CheckoutArgs {
  final List<CheckoutLine> lines;

  const CheckoutArgs(this.lines);
}

/// Step 1 of checkout: contact and delivery details, pre-filled from the
/// signed-in user's profile, next to the summary of what is being bought.
class CheckoutScreen extends StatefulWidget {
  final List<CheckoutLine> lines;

  const CheckoutScreen({super.key, required this.lines});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _pincode = TextEditingController();
  String? _state;
  bool _loading = true;
  bool _submitting = false;

  bool get _busy => _loading || _submitting;

  List<SummaryEntry> get _entries => [
    for (final l in widget.lines)
      SummaryEntry(
        title: l.item.title,
        isDeal: l.item.ref.kind == CatalogKind.deal,
        source: [
          l.item.vendorName,
          l.item.branchName,
        ].whereType<String>().where((s) => s.isNotEmpty).join(" · "),
        quantity: l.quantity,
        total: l.total,
        image: l.item.image,
      ),
  ];

  double get _total => widget.lines.fold(0, (sum, l) => sum + l.total);

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    for (final c in [_name, _mobile, _email, _address, _city, _pincode]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final result = await context.read<CheckoutRepository>().getMyDetails();
    if (!mounted) return;
    result.match(
      (failure) {
        setState(() => _loading = false);
        showOutcome(
          context,
          const ActionOutcome.failed(AppStrings.profileLoadFailed),
        );
      },
      (details) => setState(() {
        _fill(details);
        _loading = false;
      }),
    );
  }

  /// Fills only the fields the user has not typed into while loading.
  void _fill(CheckoutDetails d) {
    void set(TextEditingController c, String v) {
      if (c.text.isEmpty) c.text = v;
    }

    set(_name, d.fullName);
    set(_mobile, d.mobile);
    set(_email, d.email);
    set(_address, d.address);
    set(_city, d.city);
    set(_pincode, d.pincode);
    _state ??= _match(d.state);
  }

  /// The listed state spelled like [value] (ignoring case); the value itself
  /// when it is not a known state, so it still shows.
  String? _match(String value) {
    if (value.isEmpty) return null;
    for (final s in indianStates) {
      if (s.toLowerCase() == value.toLowerCase()) return s;
    }
    return value;
  }

  /// Creates the order from the form (`POST /orders/checkout`) and opens the
  /// payment step with it.
  Future<void> _continue() async {
    if (_submitting || !(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    final result = await context.read<CheckoutRepository>().createOrder(
      CheckoutDetails(
        fullName: _name.text.trim(),
        mobile: _mobile.text.trim(),
        email: _email.text.trim(),
        address: _address.text.trim(),
        state: _state ?? '',
        city: _city.text.trim(),
        pincode: _pincode.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    result.match(
      (failure) => showOutcome(context, ActionOutcome.failed(failure.message)),
      (order) => context.push(
        RoutesName.paymentScreen,
        extra: PaymentArgs(order: order, lines: widget.lines),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final states = [
      ...indianStates,
      if (_state != null && !indianStates.contains(_state)) _state!,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.checkoutTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const CheckoutSteps(current: 1),
            const SizedBox(height: 24),
            Text(AppStrings.stepYourDetails, style: textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              AppStrings.checkoutIntro,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (_loading) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            const Divider(height: 32),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _field(
                    _name,
                    AppStrings.fieldFullName,
                    validator: Validators.fullName,
                    keyboardType: TextInputType.name,
                    capitalization: TextCapitalization.words,
                    autofill: AutofillHints.name,
                  ),
                  _field(
                    _mobile,
                    AppStrings.fieldMobile,
                    validator: Validators.phone,
                    keyboardType: TextInputType.phone,
                    maxLength: Validators.phoneLength,
                    digitsOnly: true,
                    autofill: AutofillHints.telephoneNumberNational,
                  ),
                  _field(
                    _email,
                    AppStrings.fieldEmail,
                    validator: Validators.email,
                    keyboardType: TextInputType.emailAddress,
                    autofill: AutofillHints.email,
                  ),
                  _field(
                    _address,
                    AppStrings.fieldAddress,
                    validator: Validators.address,
                    keyboardType: TextInputType.streetAddress,
                    capitalization: TextCapitalization.sentences,
                    autofill: AutofillHints.fullStreetAddress,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: DropdownButtonFormField<String>(
                      key: ValueKey(_state),
                      initialValue: _state,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: AppStrings.fieldState,
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final s in states)
                          DropdownMenuItem(value: s, child: Text(s)),
                      ],
                      validator: Validators.state,
                      onChanged: _busy
                          ? null
                          : (value) => setState(() => _state = value),
                    ),
                  ),
                  _field(
                    _city,
                    AppStrings.fieldCity,
                    validator: Validators.city,
                    capitalization: TextCapitalization.words,
                    autofill: AutofillHints.addressCity,
                  ),
                  _field(
                    _pincode,
                    AppStrings.fieldPincode,
                    validator: Validators.pincode,
                    keyboardType: TextInputType.number,
                    maxLength: Validators.pincodeLength,
                    digitsOnly: true,
                    autofill: AutofillHints.postalCode,
                  ),
                ],
              ),
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text(AppStrings.backToCart),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _busy ? null : _continue,
                    child: _submitting
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(AppStrings.continueLabel),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            OrderSummaryCard(entries: _entries, total: _total),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.none,
    int? maxLength,
    bool digitsOnly = false,
    String? autofill,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        enabled: !_busy,
        validator: validator,
        keyboardType: keyboardType,
        textCapitalization: capitalization,
        maxLength: maxLength,
        maxLengthEnforcement: MaxLengthEnforcement.enforced,
        autofillHints: autofill == null ? null : [autofill],
        autovalidateMode: AutovalidateMode.onUserInteraction,
        inputFormatters: [
          if (digitsOnly) FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          // The "10 / 10" counter is shown by default for fields with a limit.
        ),
      ),
    );
  }
}
