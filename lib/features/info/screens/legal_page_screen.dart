import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../bloc/info_cubit.dart';
import '../model/info_models.dart';
import '../model/repositories/info_repository.dart';
import '../widgets/info_page.dart';

/// Privacy Policy: `GET /catalog/pages/privacy`.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => InfoCubit<LegalPageModel>(
      context.read<InfoRepository>().getPrivacyPolicy,
    ),
    child: const _LegalPageView(fallbackTitle: AppStrings.privacyPolicy),
  );
}

/// Terms of Service: `GET /catalog/pages/terms`.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => InfoCubit<LegalPageModel>(
      context.read<InfoRepository>().getTermsOfService,
    ),
    child: const _LegalPageView(fallbackTitle: AppStrings.termsOfService),
  );
}

class _LegalPageView extends StatelessWidget {
  final String fallbackTitle;
  const _LegalPageView({required this.fallbackTitle});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InfoPage<LegalPageModel>(
      title: fallbackTitle,
      builder: (context, page) => InfoScroll(
        children: [
          Semantics(
            header: true,
            child: Text(
              page.title.isEmpty ? fallbackTitle : page.title,
              style: textTheme.headlineSmall,
            ),
          ),
          if (page.updatedAt != null) ...[
            const SizedBox(height: 4),
            Text(
              AppStrings.lastUpdated(_formatDate(page.updatedAt!)),
              style: textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (page.content.isEmpty)
            const InfoEmpty(message: AppStrings.noContentYet)
          else
            ContentBlocksView(blocks: page.content),
        ],
      ),
    );
  }

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String _formatDate(DateTime d) {
    final l = d.toLocal();
    return '${l.day} ${_months[l.month - 1]} ${l.year}';
  }
}
