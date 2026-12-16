import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../bloc/support_cubit.dart';
import '../model/repositories/account_repository.dart';

/// "New request" form that sends a message to the support team.
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          SupportCubit(repository: context.read<AccountRepository>()),
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.support)),
        body: const _SupportForm(),
      ),
    );
  }
}

class _SupportForm extends StatefulWidget {
  const _SupportForm();

  @override
  State<_SupportForm> createState() => _SupportFormState();
}

class _SupportFormState extends State<_SupportForm> {
  final _formKey = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _message = TextEditingController();

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  String? _required(String? v, String error) =>
      (v ?? '').trim().isEmpty ? error : null;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<SupportCubit>().send(
      subject: _subject.text,
      message: _message.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<SupportCubit, SupportState>(
      listener: (context, state) {
        switch (state) {
          case SupportSent():
            _subject.clear();
            _message.clear();
            _formKey.currentState?.reset();
            AppSnackBar.show(context, AppStrings.supportSent);
          case SupportFailed(:final message):
            AppSnackBar.show(context, message);
          default:
        }
      },
      builder: (context, state) {
        final sending = state is SupportSending;
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              Text(AppStrings.support, style: textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                AppStrings.supportIntro,
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Text(AppStrings.supportNewRequest, style: textTheme.titleLarge),
              const SizedBox(height: 12),
              Divider(height: 1, color: colorScheme.outlineVariant),
              const SizedBox(height: 20),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _subject,
                      enabled: !sending,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: 120,
                      decoration: const InputDecoration(
                        labelText: AppStrings.supportSubject,
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                      validator: (v) =>
                          _required(v, AppStrings.supportSubjectRequired),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _message,
                      enabled: !sending,
                      minLines: 6,
                      maxLines: 10,
                      maxLength: 2000,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: AppStrings.supportMessage,
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          _required(v, AppStrings.supportMessageRequired),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: colorScheme.outlineVariant),
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: sending ? null : _submit,
                icon: sending
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : const Icon(Icons.send_outlined, size: 18),
                label: Text(
                  sending ? AppStrings.supportSending : AppStrings.supportSend,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
