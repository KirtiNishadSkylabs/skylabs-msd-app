import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/utils/validators.dart';
import 'otp_screen.dart';
import '../bloc/auth_bloc.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _usePhone = false;
  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  String get _identifier => _inputController.text.trim();

  void _sendOtp() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(OnLogin(identifier: _identifier));
  }

  void _onStateChanged(BuildContext context, AuthState state) {
    // The OTP screen's "Resend" reuses OnLogin; ignore it while we're covered.
    if (ModalRoute.of(context)?.isCurrent == false) return;

    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (state is AuthError) {
      messenger.showSnackBar(SnackBar(content: Text(state.message)));
    } else if (state is AuthSuccess) {
      messenger.showSnackBar(SnackBar(content: Text(state.response.message)));
      context.push(
        RoutesName.otpScreen,
        extra: OtpScreenArgs(destination: _identifier, isPhone: _usePhone),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: _onStateChanged,
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- Brand identity (Gestalt: proximity — logo, name, tagline grouped) ---
                  const SizedBox(height: 56),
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
                        Icons.spa_rounded,
                        size: 40,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'MSD',
                    style: textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your wellness companion',
                    style: textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),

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
                            Text('Sign in', style: textTheme.titleLarge),
                            const SizedBox(height: 4),
                            Text(
                              'Enter your details to receive a one-time code.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Gestalt: similarity — both segments styled identically
                            SegmentedButton<bool>(
                              segments: const [
                                ButtonSegment(
                                  value: false,
                                  label: Text('Email'),
                                  icon: Icon(Icons.email_outlined),
                                ),
                                ButtonSegment(
                                  value: true,
                                  label: Text('Phone'),
                                  icon: Icon(Icons.phone_outlined),
                                ),
                              ],
                              selected: {_usePhone},
                              onSelectionChanged: isLoading
                                  ? null
                                  : (val) {
                                      if (val.isNotEmpty) {
                                        setState(() {
                                          _usePhone = val.first;
                                          _inputController.clear();
                                          _formKey.currentState?.reset();
                                        });
                                      }
                                    },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              key: ValueKey(_usePhone),
                              controller: _inputController,
                              enabled: !isLoading,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              textInputAction: TextInputAction.done,
                              // No keyboard/autofill suggestions for the
                              // email or phone number.
                              autocorrect: false,
                              enableSuggestions: false,
                              autofillHints: null,
                              inputFormatters: _usePhone
                                  ? [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(
                                        Validators.phoneLength,
                                      ),
                                    ]
                                  : [
                                      FilteringTextInputFormatter.deny(
                                        RegExp(r'\s'),
                                      ),
                                    ],
                              validator: _usePhone
                                  ? Validators.phone
                                  : Validators.email,
                              onFieldSubmitted: (_) => _sendOtp(),
                              keyboardType: _usePhone
                                  ? TextInputType.phone
                                  : TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: _usePhone
                                    ? 'Phone number'
                                    : 'Email address',
                                hintText: _usePhone
                                    ? '9876543210'
                                    : 'you@example.com',
                                prefixText: _usePhone ? '+91 ' : null,
                                prefixIcon: Icon(
                                  _usePhone
                                      ? Icons.phone_outlined
                                      : Icons.email_outlined,
                                ),
                                filled: true,
                                fillColor: colorScheme.surface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: colorScheme.outline,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(double.infinity, 52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: isLoading ? null : _sendOtp,
                              child: isLoading
                                  ? const SizedBox.square(
                                      dimension: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Text(
                                      'Send OTP',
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

                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'or continue with',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: colorScheme.outlineVariant),
                    ),
                    onPressed: () {},
                    icon: const Icon(Icons.language_rounded),
                    label: const Text('Continue with Google'),
                  ),

                  const SizedBox(height: 32),

                  Text(
                    'New users are registered automatically.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
