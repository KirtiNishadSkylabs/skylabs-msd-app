import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_error_view.dart';
import '../bloc/account_cubit.dart';
import '../model/account_profile.dart';
import '../model/repositories/account_repository.dart';

/// Read-only view of the signed-in user's details.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AccountCubit(repository: context.read<AccountRepository>()),
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.myProfile)),
        body: BlocBuilder<AccountCubit, AccountState>(
          builder: (context, state) => switch (state) {
            AccountLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            AccountError(:final message) => AppErrorView(
              message: message,
              onRetry: context.read<AccountCubit>().load,
            ),
            AccountLoaded(:final profile) => _ProfileBody(profile: profile),
          },
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  final AccountProfile profile;
  const _ProfileBody({required this.profile});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _Section(
          title: AppStrings.profileContact,
          rows: [
            (Icons.badge_outlined, AppStrings.profileName, profile.displayName),
            (Icons.phone_outlined, AppStrings.profilePhone, profile.phone),
            (
              Icons.mail_outline_rounded,
              AppStrings.profileEmail,
              profile.email,
            ),
            if (profile.memberSince != null)
              (
                Icons.event_outlined,
                AppStrings.memberSinceLabel,
                Formatters.date(profile.memberSince),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _Section(
          title: AppStrings.profileAddress,
          rows: [
            (
              Icons.location_on_outlined,
              AppStrings.profileAddress,
              profile.addressLine,
            ),
          ],
          emptyHint: AppStrings.noAddressYet,
        ),
      ],
    );
  }
}

typedef _Row = (IconData, String, String);

class _Section extends StatelessWidget {
  final String title;
  final List<_Row> rows;
  final String? emptyHint;

  const _Section({required this.title, required this.rows, this.emptyHint});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final allEmpty = rows.every((r) => r.$3.isEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(
            title,
            style: textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: allEmpty && emptyHint != null
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    emptyHint!,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (final (icon, label, value) in rows)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              icon,
                              size: 22,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    label,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    value.isEmpty
                                        ? AppStrings.notProvided
                                        : value,
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: value.isEmpty
                                          ? colorScheme.onSurfaceVariant
                                          : colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
