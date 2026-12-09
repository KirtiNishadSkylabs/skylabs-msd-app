import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/app_error_view.dart';
import '../bloc/info_cubit.dart';
import '../model/info_models.dart';

/// Scaffold shared by the drawer info screens: app bar, loading spinner, error
/// with retry, and pull-to-refresh around the loaded [builder] content.
///
/// Expects an [InfoCubit] of [T] above it in the tree.
class InfoPage<T> extends StatelessWidget {
  final String title;
  final Widget Function(BuildContext context, T data) builder;

  const InfoPage({super.key, required this.title, required this.builder});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: BlocBuilder<InfoCubit<T>, InfoState<T>>(
          builder: (context, state) => switch (state) {
            InfoLoading<T>() => const Center(
              child: CircularProgressIndicator(),
            ),
            InfoError<T>(:final message) => AppErrorView(
              message: message,
              onRetry: context.read<InfoCubit<T>>().load,
            ),
            InfoLoaded<T>(:final data) => RefreshIndicator(
              onRefresh: context.read<InfoCubit<T>>().load,
              child: builder(context, data),
            ),
          },
        ),
      ),
    );
  }
}

/// Scrollable column with the page margins. Always scrollable so that
/// pull-to-refresh works even when the content is short.
class InfoScroll extends StatelessWidget {
  final List<Widget> children;
  const InfoScroll({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: children,
    );
  }
}

/// Renders [ContentBlock]s as headings, paragraphs and bullet lists.
class ContentBlocksView extends StatelessWidget {
  final List<ContentBlock> blocks;
  const ContentBlocksView({super.key, required this.blocks});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final block in blocks)
          Padding(
            padding: EdgeInsets.only(
              top: block.type == ContentBlockType.heading ? 12 : 0,
              bottom: 12,
            ),
            child: switch (block.type) {
              ContentBlockType.heading => Semantics(
                header: true,
                child: Text(block.text, style: textTheme.titleLarge),
              ),
              ContentBlockType.paragraph => Text(
                block.text,
                style: textTheme.bodyLarge?.copyWith(height: 1.5),
              ),
              ContentBlockType.list => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (block.text.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(block.text, style: textTheme.bodyLarge),
                    ),
                  for (final item in block.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 8, right: 12),
                            child: Icon(
                              Icons.circle,
                              size: 6,
                              color: colorScheme.primary,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              item,
                              style: textTheme.bodyLarge?.copyWith(height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            },
          ),
      ],
    );
  }
}

/// Centered "nothing here yet" message.
class InfoEmpty extends StatelessWidget {
  final String message;
  const InfoEmpty({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
