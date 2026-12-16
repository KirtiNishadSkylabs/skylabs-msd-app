import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';

/// "How it works": the three booking steps, joined by a vertical line.
class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  static const _steps = [
    (
      icon: Icons.search,
      title: AppStrings.stepFindTitle,
      body: AppStrings.stepFindBody,
    ),
    (
      icon: Icons.event_available_outlined,
      title: AppStrings.stepBookTitle,
      body: AppStrings.stepBookBody,
    ),
    (
      icon: Icons.spa_outlined,
      title: AppStrings.stepRelaxTitle,
      body: AppStrings.stepRelaxBody,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 44, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              AppStrings.howItWorks,
              style: theme.textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.howItWorksSubtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < _steps.length; i++)
            _Step(
              number: i + 1,
              icon: _steps[i].icon,
              title: _steps[i].title,
              body: _steps[i].body,
              isLast: i == _steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  static const double _badge = 48;

  final int number;
  final IconData icon;
  final String title;
  final String body;
  final bool isLast;

  const _Step({
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: _badge / 2,
                backgroundColor: scheme.primaryContainer,
                child: Icon(icon, color: scheme.onPrimaryContainer),
              ),
              if (!isLast)
                Expanded(
                  child: VerticalDivider(
                    width: 2,
                    thickness: 2,
                    color: scheme.outlineVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 4, bottom: isLast ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$number. $title',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
