import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../bloc/info_cubit.dart';
import '../model/info_models.dart';
import '../model/repositories/info_repository.dart';
import '../widgets/info_page.dart';

/// Careers: `GET /catalog/careers`.
class CareersScreen extends StatelessWidget {
  const CareersScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        InfoCubit<CareersModel>(context.read<InfoRepository>().getCareers),
    child: InfoPage<CareersModel>(
      title: AppStrings.careers,
      builder: (context, careers) {
        final textTheme = Theme.of(context).textTheme;
        final colorScheme = Theme.of(context).colorScheme;

        return InfoScroll(
          children: [
            if (careers.heroTitle.isNotEmpty)
              Semantics(
                header: true,
                child: Text(careers.heroTitle, style: textTheme.headlineMedium),
              ),
            if (careers.heroSubtitle.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                careers.heroSubtitle,
                style: textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text(
                AppStrings.openPositions,
                style: textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 12),
            if (careers.jobs.isEmpty)
              const InfoEmpty(message: AppStrings.noOpenPositions)
            else
              for (final job in careers.jobs) _JobCard(job: job),
          ],
        );
      },
    ),
  );
}

class _JobCard extends StatelessWidget {
  final JobModel job;
  const _JobCard({required this.job});

  Future<void> _apply(BuildContext context) async {
    final uri = Uri.tryParse(job.applyUrl ?? '');
    try {
      if (uri != null &&
          await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {}
    if (context.mounted) {
      AppSnackBar.show(context, AppStrings.couldNotOpenLink);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final meta = [
      job.department,
      job.location,
      job.employmentType,
    ].whereType<String>().join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(job.title, style: textTheme.titleMedium),
            if (meta.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                meta,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (job.description != null) ...[
              const SizedBox(height: 8),
              Text(job.description!, style: textTheme.bodyMedium),
            ],
            if (job.applyUrl != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () => _apply(context),
                  child: const Text(AppStrings.apply),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
