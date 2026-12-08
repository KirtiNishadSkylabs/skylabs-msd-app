import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routing/routes_name.dart';
import '../../core/widgets/app_dialog.dart';
import '../../features/auth/bloc/auth_bloc.dart';
import '../data/nav_taxonomy.dart';

// Accordion-style NavigationDrawer mapping the five-pillar taxonomy.
// Each top-level category expands to reveal its groups and items.

class CategoryDrawer extends StatelessWidget {
  const CategoryDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return NavigationDrawer(
      children: [
        // --- Header ---
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.spa_rounded,
                  size: 24,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MSD',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'MySpaDeal',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        Divider(height: 1, color: colorScheme.outlineVariant),
        const SizedBox(height: 4),

        // --- Five-pillar category accordion ---
        for (final category in kNavTaxonomy) _CategoryTile(category: category),

        const SizedBox(height: 4),
        Divider(height: 1, color: colorScheme.outlineVariant),
        const SizedBox(height: 8),

        // --- Utility links ---
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Text(
            'More',
            style: textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        _UtilityTile(
          icon: Icons.info_outline_rounded,
          label: AppStrings.aboutUs,
          route: RoutesName.aboutUsScreen,
        ),
        _UtilityTile(
          icon: Icons.widgets_outlined,
          label: AppStrings.componentShowcase,
          onTap: () {
            Navigator.pop(context); // close the drawer first
            context.push(RoutesName.showcaseScreen);
          },
        ),
        _UtilityTile(
          icon: Icons.style_outlined,
          label: AppStrings.cardShowcase,
          onTap: () {
            Navigator.pop(context);
            context.push(RoutesName.cardsShowcaseScreen);
          },
        ),
        _UtilityTile(icon: Icons.mail_outline_rounded, label: 'Contact'),
        _UtilityTile(
          icon: Icons.work_outline_rounded,
          label: AppStrings.careers,
          route: RoutesName.careersScreen,
        ),
        _UtilityTile(
          icon: Icons.privacy_tip_outlined,
          label: AppStrings.privacyPolicy,
          route: RoutesName.privacyScreen,
        ),
        _UtilityTile(
          icon: Icons.gavel_rounded,
          label: AppStrings.termsOfService,
          route: RoutesName.termsScreen,
        ),
        _UtilityTile(
          icon: Icons.accessibility_new_rounded,
          label: 'Accessibility Statement',
        ),

        // --- Logout (bottom of the drawer) ---
        const SizedBox(height: 8),
        Divider(height: 1, color: colorScheme.outlineVariant),
        const SizedBox(height: 8),
        const _LogoutTile(),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _CategoryTile extends StatelessWidget {
  final NavCategory category;
  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accentColor = category.colorRole.containerColor(colorScheme);

    return ExpansionTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: accentColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          category.icon,
          size: 20,
          color: category.colorRole.onContainerColor(colorScheme),
        ),
      ),
      title: Text(category.name, style: textTheme.titleSmall),
      subtitle: Text(
        '${category.totalItems} services',
        style: textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      tilePadding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      childrenPadding: EdgeInsets.zero,
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      // Remove default border lines from ExpansionTile
      shape: const RoundedRectangleBorder(),
      collapsedShape: const RoundedRectangleBorder(),
      children: [
        for (final group in category.groups) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Text(
              group.name,
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          for (final item in group.items)
            ListTile(
              title: Text(item.label, style: textTheme.bodyMedium),
              onTap: () => Navigator.pop(context),
              contentPadding: const EdgeInsets.fromLTRB(20, 0, 16, 0),
              dense: true,
              visualDensity: VisualDensity.compact,
              minLeadingWidth: 0,
            ),
          const SizedBox(height: 4),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _UtilityTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  /// Closes the drawer, then pushes this route (ignored when [onTap] is set).
  final String? route;
  const _UtilityTile({
    required this.icon,
    required this.label,
    this.onTap,
    this.route,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: Theme.of(context).textTheme.bodyMedium),
      onTap:
          onTap ??
          (route == null
              ? () {}
              : () {
                  Navigator.pop(context);
                  context.push(route!);
                }),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      dense: true,
      visualDensity: VisualDensity.compact,
    );
  }
}

// ---------------------------------------------------------------------------

class _LogoutTile extends StatelessWidget {
  const _LogoutTile();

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
        return ListTile(
          leading: isLoading
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : Icon(Icons.logout_rounded, color: colorScheme.error),
          title: Text(
            AppStrings.logout,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colorScheme.error),
          ),
          enabled: !isLoading,
          onTap: () => _confirmAndLogout(context),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          dense: true,
          visualDensity: VisualDensity.compact,
        );
      },
    );
  }
}
