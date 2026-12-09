import 'package:flutter/material.dart';

import '../../constants/app_strings.dart';
import 'card_image.dart';

/// A swipeable gallery for a card: previous / next buttons and page dots when
/// there is more than one image. Pages are built lazily by a
/// [PageView.builder], so only the visible image (and its neighbour) loads.
///
/// With [loop] the gallery wraps around in both directions.
class AppImageSlider extends StatefulWidget {
  final List<String> images;

  /// What the images show (the card title); used for screen readers.
  final String title;
  final bool loop;

  const AppImageSlider({
    super.key,
    required this.images,
    required this.title,
    this.loop = true,
  });

  @override
  State<AppImageSlider> createState() => _AppImageSliderState();
}

class _AppImageSliderState extends State<AppImageSlider> {
  static const _slide = Duration(milliseconds: 300);

  late final PageController _controller;
  int _page = 0;

  int get _count => widget.images.length;
  bool get _many => _count > 1;

  @override
  void initState() {
    super.initState();
    // Looping needs room to swipe backwards from the first image.
    _controller = PageController(
      initialPage: widget.loop && _many ? _count * 1000 : 0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final page = _controller.page?.round() ?? 0;
    final target = page + delta;
    if (!widget.loop && (target < 0 || target >= _count)) return;
    _controller.animateToPage(
      target,
      duration: _slide,
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_count == 0) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;

    final pages = PageView.builder(
      controller: _controller,
      itemCount: widget.loop && _many ? null : _count,
      onPageChanged: (i) => setState(() => _page = i % _count),
      itemBuilder: (context, i) => CardImage(url: widget.images[i % _count]),
    );

    if (!_many) return pages;

    return Semantics(
      container: true,
      image: true,
      liveRegion: true,
      label: AppStrings.imageOf(widget.title, _page + 1, _count),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(child: pages),
          PositionedDirectional(
            start: 4,
            top: 0,
            bottom: 0,
            child: Center(
              child: IconButton.filledTonal(
                tooltip: AppStrings.previousImage(widget.title),
                icon: const Icon(Icons.navigate_before),
                onPressed: () => _go(-1),
              ),
            ),
          ),
          PositionedDirectional(
            end: 4,
            top: 0,
            bottom: 0,
            child: Center(
              child: IconButton.filledTonal(
                tooltip: AppStrings.nextImage(widget.title),
                icon: const Icon(Icons.navigate_next),
                onPressed: () => _go(1),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _count; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: const CircleBorder(),
                          color: i == _page
                              ? scheme.primary
                              : scheme.surfaceContainerHighest,
                        ),
                        child: const SizedBox.square(dimension: 8),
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
