import 'package:flutter/material.dart';

import '../constants/app_strings.dart';

/// A scrolling list that asks for the next page when the user nears the end.
/// Shows a spinner while loading the next page, or a "Try again" row if it
/// failed. Keeps its scroll position when used inside a `TabBarView`.
class PaginatedListView extends StatefulWidget {
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final bool hasMore;
  final bool isLoadingMore;

  /// Set when loading the next page failed.
  final String? loadMoreError;
  final VoidCallback onLoadMore;
  final EdgeInsetsGeometry padding;

  /// Space between items.
  final double spacing;

  /// Start loading when fewer than this many pixels are left below.
  final double loadMoreThreshold;

  const PaginatedListView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    this.loadMoreError,
    this.padding = const EdgeInsets.all(16),
    this.spacing = 16,
    this.loadMoreThreshold = 400,
  });

  @override
  State<PaginatedListView> createState() => _PaginatedListViewState();
}

class _PaginatedListViewState extends State<PaginatedListView>
    with AutomaticKeepAliveClientMixin {
  final _controller = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    final canLoad =
        widget.hasMore &&
        !widget.isLoadingMore &&
        widget.loadMoreError == null; // after an error the user taps retry
    if (canLoad &&
        _controller.position.extentAfter < widget.loadMoreThreshold) {
      widget.onLoadMore();
    }
  }

  bool get _showFooter => widget.isLoadingMore || widget.loadMoreError != null;

  @override
  Widget build(BuildContext context) {
    super.build(context); // required by AutomaticKeepAliveClientMixin

    return ListView.separated(
      controller: _controller,
      padding: widget.padding,
      itemCount: widget.itemCount + (_showFooter ? 1 : 0),
      separatorBuilder: (_, _) => SizedBox(height: widget.spacing),
      itemBuilder: (context, index) {
        if (index < widget.itemCount) return widget.itemBuilder(context, index);

        if (widget.loadMoreError != null) {
          return Column(
            children: [
              Text(widget.loadMoreError!, textAlign: TextAlign.center),
              TextButton(
                onPressed: widget.onLoadMore,
                child: const Text(AppStrings.tryAgain),
              ),
            ],
          );
        }
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
