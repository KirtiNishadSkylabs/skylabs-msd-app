import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../bloc/account_cubit.dart';
import '../model/account_profile.dart';
import '../model/dashboard_summary.dart';
import '../model/repositories/account_repository.dart';
import '../widgets/account_menu.dart';

/// Account hub: who you are, a few numbers, then links to profile, orders and
/// support, and log out. Used as the bottom-nav tab and (via
/// [AccountScreen]) as a page opened from the home header.
class AccountTab extends StatelessWidget {
  /// Shows the "My account" title. Off when an app bar already has one.
  final bool showTitle;

  const AccountTab({super.key, this.showTitle = true});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AccountCubit(repository: context.read<AccountRepository>()),
      child: SafeArea(
        bottom: false,
        child: BlocBuilder<AccountCubit, AccountState>(
          builder: (context, state) => switch (state) {
            AccountLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            AccountError(:final message) => AppErrorView(
              message: message,
              onRetry: context.read<AccountCubit>().load,
            ),
            AccountLoaded(:final profile, :final summary) => RefreshIndicator(
              onRefresh: context.read<AccountCubit>().load,
              child: _AccountList(
                profile: profile,
                summary: summary,
                showTitle: showTitle,
              ),
            ),
          },
        ),
      ),
    );
  }
}

/// The account as its own page, opened from the home header.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.accountTitle)),
      body: const AccountTab(showTitle: false),
    );
  }
}

class _AccountList extends StatelessWidget {
  final AccountProfile profile;
  final DashboardSummary summary;
  final bool showTitle;

  const _AccountList({
    required this.profile,
    required this.summary,
    required this.showTitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (showTitle)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
            child: Text(
              AppStrings.accountTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        _ProfileHeader(profile: profile),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.local_offer_outlined,
                value: summary.dealCount,
                label: AppStrings.statDeals,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.shopping_bag_outlined,
                value: summary.productsBoughtCount,
                label: AppStrings.statPurchased,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        AccountMenuGroup(
          title: AppStrings.accountSectionActivity,
          items: [
            AccountMenuItem(
              icon: Icons.person_outline_rounded,
              title: AppStrings.myProfile,
              subtitle: AppStrings.myProfileHint,
              onTap: () => context.push(RoutesName.profileScreen),
            ),
            AccountMenuItem(
              icon: Icons.receipt_long_outlined,
              title: AppStrings.myOrders,
              subtitle: AppStrings.myOrdersHint,
              onTap: () => context.push(RoutesName.ordersScreen),
            ),
          ],
        ),
        const SizedBox(height: 20),
        AccountMenuGroup(
          title: AppStrings.accountSectionHelp,
          items: [
            AccountMenuItem(
              icon: Icons.support_agent_rounded,
              title: AppStrings.support,
              subtitle: AppStrings.supportHint,
              onTap: () => context.push(RoutesName.supportScreen),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const _LogoutButton(),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final AccountProfile profile;
  const _ProfileHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final onColor = colorScheme.onPrimaryContainer;
    // Show the phone/email under a real name; under a phone-as-name, the email.
    final contact = profile.displayName == profile.phone
        ? profile.email
        : (profile.phone.isNotEmpty ? profile.phone : profile.email);

    return Material(
      color: colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => context.push(RoutesName.profileScreen),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: colorScheme.primary,
                child: Icon(
                  Icons.person_rounded,
                  size: 34,
                  color: colorScheme.onPrimary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge?.copyWith(color: onColor),
                    ),
                    if (contact.isNotEmpty)
                      Text(
                        contact,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: onColor.withValues(alpha: 0.85),
                        ),
                      ),
                    if (profile.memberSince != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${AppStrings.memberSinceLabel} '
                        '${Formatters.date(profile.memberSince)}',
                        style: textTheme.labelMedium?.copyWith(
                          color: onColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: onColor),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;

  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$value', style: textTheme.titleLarge),
                  Text(
                    label,
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton();

  Future<void> _confirmAndLogout(BuildContext context) async {
    final confirmed = await AppDialog.confirm(
      context,
      icon: Icons.logout_rounded,
      title: AppStrings.logoutTitle,
      message: AppStrings.logoutMessage,
      confirmLabel: AppStrings.logout,
    );
    if (confirmed && context.mounted) {
      context.read<AuthBloc>().add(OnLogout());
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (_, current) => current is LoggedOut,
      listener: (context, _) => context.go(RoutesName.logInScreen),
      builder: (context, state) {
        final isLoading = state is LogoutLoading;
        return OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: colorScheme.error,
            side: BorderSide(color: colorScheme.error.withValues(alpha: 0.5)),
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: isLoading ? null : () => _confirmAndLogout(context),
          icon: isLoading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : const Icon(Icons.logout_rounded),
          label: const Text(AppStrings.logout),
        );
      },
    );
  }
}
