import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_network_image.dart';
import '../bloc/info_cubit.dart';
import '../model/info_models.dart';
import '../model/repositories/info_repository.dart';
import '../widgets/info_page.dart';

/// About Us: `GET /catalog/about-us`.
class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        InfoCubit<AboutUsModel>(context.read<InfoRepository>().getAboutUs),
    child: InfoPage<AboutUsModel>(
      title: AppStrings.aboutUs,
      builder: (context, about) {
        final textTheme = Theme.of(context).textTheme;
        final colorScheme = Theme.of(context).colorScheme;

        if (about.isEmpty) {
          return const InfoScroll(
            children: [InfoEmpty(message: AppStrings.noContentYet)],
          );
        }

        return InfoScroll(
          children: [
            if (about.heroTitle.isNotEmpty)
              Semantics(
                header: true,
                child: Text(about.heroTitle, style: textTheme.headlineMedium),
              ),
            if (about.heroSubtitle.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                about.heroSubtitle,
                style: textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (about.imageUrls.isNotEmpty) ...[
              const SizedBox(height: 16),
              _ImageStrip(urls: about.imageUrls),
            ],
            if (about.missionStatement.isNotEmpty) ...[
              const SizedBox(height: 20),
              Card(
                color: colorScheme.primaryContainer,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.ourMission,
                        style: textTheme.labelLarge?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        about.missionStatement,
                        style: textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (about.body.isNotEmpty) ...[
              const SizedBox(height: 20),
              ContentBlocksView(blocks: about.body),
            ],
          ],
        );
      },
    ),
  );
}

class _ImageStrip extends StatelessWidget {
  final List<String> urls;
  const _ImageStrip({required this.urls});

  @override
  Widget build(BuildContext context) {
    if (urls.length == 1) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: AppNetworkImage(
          url: urls.first,
          borderRadius: BorderRadius.circular(16),
          cacheWidth: 900,
        ),
      );
    }
    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) => AspectRatio(
          aspectRatio: 4 / 3,
          child: AppNetworkImage(
            url: urls[i],
            borderRadius: BorderRadius.circular(16),
            cacheWidth: 600,
          ),
        ),
      ),
    );
  }
}
