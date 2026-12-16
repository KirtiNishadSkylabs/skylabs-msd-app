import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/utils/validators.dart';
import '../bloc/auth_bloc.dart';

/// Route arguments for [OtpScreen] (passed via `GoRouter` `extra`).
class OtpScreenArgs {
  final String destination;
  final bool isPhone;

  const OtpScreenArgs({required this.destination, required this.isPhone});
}

class OtpScreen extends StatefulWidget {
  final String destination;
  final bool isPhone;

  const OtpScreen({
    super.key,
    required this.destination,
    required this.isPhone,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();
  int _resendSeconds = 30;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 10);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds == 0) {
        timer.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _verify() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
      OnVerifyOtp(identifier: widget.destination, otp: _controller.text.trim()),
    );
  }

  void _resend() {
    _controller.clear();
    _formKey.currentState?.reset();
    context.read<AuthBloc>().add(OnLogin(identifier: widget.destination));
  }

  void _onStateChanged(BuildContext context, AuthState state) {
    switch (state) {
      case OtpVerified():
        context.go(RoutesName.homeScreen);
      case OtpVerifyError(:final message) || AuthError(:final message):
        AppSnackBar.show(context, message);
      case AuthSuccess(:final response): // resend succeeded
        _startResendTimer();
        AppSnackBar.show(context, response.message);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: _onStateChanged,
      builder: (context, state) => _buildScaffold(
        context,
        isVerifying: state is OtpVerifyLoading,
        isResending: state is AuthLoading,
      ),
    );
  }

  Widget _buildScaffold(
    BuildContext context, {
    required bool isVerifying,
    required bool isResending,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Back navigation ---
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Back',
                ),
              ),

              // --- Context header (Gestalt: proximity — icon, title, subtitle, chip grouped) ---
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    widget.isPhone
                        ? Icons.sms_outlined
                        : Icons.mark_email_unread_outlined,
                    size: 40,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Verify your ${widget.isPhone ? 'phone' : 'email'}',
                style: textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'We sent a 6-digit code to',
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              // Destination chip (Gestalt: figure-ground — stands out from supporting text)
              Center(
                child: Chip(
                  avatar: Icon(
                    widget.isPhone
                        ? Icons.phone_outlined
                        : Icons.email_outlined,
                    size: 16,
                    color: colorScheme.onSecondaryContainer,
                  ),
                  label: Text(
                    widget.destination,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor: colorScheme.secondaryContainer,
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // --- OTP form (Gestalt: common region — card unifies input and CTA) ---
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerHigh,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Enter the code', style: textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          'The code expires in a few minutes.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _controller,
                          enabled: !isVerifying,
                          maxLength: Validators.otpLength,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          autocorrect: false,
                          enableSuggestions: false,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: Validators.otp,
                          onFieldSubmitted: (_) => _verify(),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: textTheme.headlineMedium?.copyWith(
                            letterSpacing: 20,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: colorScheme.surface,
                            hintText: '••••••',
                            hintStyle: textTheme.headlineMedium?.copyWith(
                              letterSpacing: 20,
                              color: colorScheme.outlineVariant,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: colorScheme.outline,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Disabled until the whole code has been typed.
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _controller,
                          builder: (context, value, child) => FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed:
                                isVerifying ||
                                    value.text.trim().length !=
                                        Validators.otpLength
                                ? null
                                : _verify,
                            child: child,
                          ),
                          child: isVerifying
                              ? const SizedBox.square(
                                  dimension: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'Verify & Continue',
                                  style: TextStyle(
                                    fontSize: 16,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // --- Resend (Gestalt: continuity — lowest visual weight, anchors bottom) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive the code?",
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed:
                        _resendSeconds == 0 && !isResending && !isVerifying
                        ? _resend
                        : null,
                    child: Text(
                      _resendSeconds > 0
                          ? 'Resend in ${_resendSeconds}s'
                          : 'Resend',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
