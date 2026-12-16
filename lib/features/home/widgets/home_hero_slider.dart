import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/widgets/cards/cards.dart';
import '../../../shared/models/catalog_ref.dart';
import '../../../core/utils/formatters.dart';
import '../../detail/widgets/catalog_card_actions.dart';
import '../../location/bloc/location_bloc.dart';
import '../bloc/home_hero_bloc.dart';
import '../model/home_hero_slide.dart';
import 'home_skeletons.dart';

/// The home screen's hero slider: an auto-advancing slider of deals and
/// products from the `home-hero` API, with page dots and previous / next
/// buttons underneath. Shows a shimmer while loading and is hidden when there
/// are no slides.
class HomeHero extends StatefulWidget {
  const HomeHero({super.key});

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero> {
  @override
  void initState() {
    super.initState();
    final location = context.read<LocationBloc>().state;
    if (location is LocationLoaded) _load(location.location.region);
  }

  void _load(String? region) =>
      context.read<HomeHeroBloc>().add(OnLoadHomeHero(state: region));

  @override
  Widget build(BuildContext context) {
    return BlocListener<LocationBloc, LocationState>(
      listener: (context, location) => switch (location) {
        LocationLoaded(:final location) => _load(location.region),
        LocationError() => _load(null),
        _ => null,
      },
      child: BlocBuilder<HomeHeroBloc, HomeHeroState>(
        builder: (context, state) {
          return switch (state) {
            HomeHeroLoaded(:final slides) when slides.isNotEmpty =>
              // A new slide list restarts the slider on its first slide.
              _HeroSlider(key: ObjectKey(slides), slides: slides),
            HomeHeroLoaded() || HomeHeroError() => const SizedBox.shrink(),
            _ => const HomeHeroSkeleton(),
          };
        },
      ),
    );
  }
}

/// The home screen's heading. Shown straight away, not tied to the slider's
/// data, so the screen is never blank while the slides load.
class HomeHeroHeading extends StatelessWidget {
  const HomeHeroHeading({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              AppStrings.heroTitle,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.heroSubtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSlider extends StatefulWidget {
  final List<HomeHeroSlide> slides;

  const _HeroSlider({super.key, required this.slides});

  @override
  State<_HeroSlider> createState() => _HeroSliderState();
}

class _HeroSliderState extends State<_HeroSlider> {
  static const _autoPlayEvery = Duration(seconds: 5);
  static const _slide = Duration(milliseconds: 400);

  // Landscape card; grows with the text size so the details always fit.
  static const double _cardHeight = 280;
  static const double _textExtra = 100;

  late final PageController _controller;
  Timer? _timer;
  int _page = 0;
  bool _touching = false;

  int get _count => widget.slides.length;
  bool get _many => _count > 1;

  @override
  void initState() {
    super.initState();
    // Looping needs room to swipe backwards from the first slide.
    _controller = PageController(
      viewportFraction: 0.92,
      initialPage: _many ? _count * 1000 : 0,
    );
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    if (!_many) return;
    _timer = Timer.periodic(_autoPlayEvery, (_) {
      // Leave the slider alone while it is touched or the user asked for less
      // motion.
      if (_touching || !mounted || MediaQuery.disableAnimationsOf(context)) {
        return;
      }
      _go(1);
    });
  }

  void _go(int delta) {
    if (!_controller.hasClients) return;
    final page = _controller.page?.round() ?? 0;
    _controller.animateToPage(
      page + delta,
      duration: _slide,
      curve: Curves.easeInOut,
    );
    // A manual step restarts the countdown so it doesn't jump straight on.
    _startTimer();
  }

  void _setTouching(bool value) => _touching = value;

  @override
  Widget build(BuildContext context) {
    final height =
        _cardHeight +
        MediaQuery.textScalerOf(context).scale(_textExtra) -
        _textExtra;

    return Column(
      children: [
        Semantics(
          container: true,
          liveRegion: false,
          label: AppStrings.featuredOffers,
          child: SizedBox(
            height: height,
            child: Listener(
              onPointerDown: (_) => _setTouching(true),
              onPointerUp: (_) => _setTouching(false),
              onPointerCancel: (_) => _setTouching(false),
              child: PageView.builder(
                controller: _controller,
                itemCount: _many ? null : 1,
                onPageChanged: (i) => setState(() => _page = i % _count),
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: _SlideCard(slide: widget.slides[i % _count]),
                ),
              ),
            ),
          ),
        ),
        if (_many)
          _SliderControls(
            count: _count,
            page: _page,
            onPrevious: () => _go(-1),
            onNext: () => _go(1),
          ),
      ],
    );
  }
}

/// One slide: a landscape image with its details laid over it, on a scrim
/// that darkens toward the bottom so the text stays readable on any photo.
class _SlideCard extends StatelessWidget {
  final HomeHeroSlide slide;

  const _SlideCard({required this.slide});

  @override
  Widget build(BuildContext context) {
    final view = switch (slide) {
      HeroDealSlide(:final deal) => _SlideView(
        ref: CatalogRef.deal(
          deal.id,
          packageId: deal.packages.isEmpty ? null : deal.packages.first.id,
        ),
        route: RoutesName.dealDetail(deal.slug),
        label: AppStrings.tagDeal,
        title: deal.title,
        image: deal.imageUrl,
        member: deal.vendor?.businessName,
        price: deal.salePrice,
        originalPrice: deal.originalPrice,
        discount: deal.discountPercent,
      ),
      HeroProductSlide(:final product) => _SlideView(
        ref: CatalogRef.product(product.id),
        route: RoutesName.productDetail(product.slug),
        label: AppStrings.tagProduct,
        title: product.name,
        image: product.image,
        member: product.vendor?.businessName ?? product.brand,
        price: product.price,
        originalPrice: product.originalPrice,
        discount: product.discount,
      ),
    };
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    const onImage = Colors.white;
    final price = Formatters.price(view.price);
    final hasDiscount = (view.discount ?? 0) > 0;

    return CatalogCardActions(
      ref: view.ref,
      detailRoute: view.route,
      builder:
          (
            context, {
            required onTap,
            required onAddToCart,
            required onFavorite,
            required isFavorite,
          }) => ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: scheme.surfaceContainerHighest),
                CardImage(url: view.image, shimmer: true),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.2, 0.55, 1],
                      colors: [
                        Colors.transparent,
                        Color(0x80000000),
                        Color(0xE6000000),
                      ],
                    ),
                  ),
                ),
                // The whole slide opens the detail page; the buttons sit on top.
                Positioned.fill(
                  child: Semantics(
                    button: true,
                    label: view.title,
                    child: InkWell(onTap: onTap),
                  ),
                ),
                PositionedDirectional(
                  start: 12,
                  top: 12,
                  child: AppBadge(
                    label: view.label,
                    color: AppBadgeColor.primary,
                    tone: AppBadgeTone.tonal,
                  ),
                ),
                PositionedDirectional(
                  end: 8,
                  top: 8,
                  child: IconButton.filledTonal(
                    isSelected: isFavorite,
                    tooltip: AppStrings.favoriteSave(view.title),
                    icon: const Icon(Icons.favorite_border),
                    selectedIcon: const Icon(Icons.favorite),
                    onPressed: onFavorite,
                  ),
                ),
                PositionedDirectional(
                  start: 16,
                  end: 16,
                  bottom: 16,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        view.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleLarge?.copyWith(
                          color: onImage,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (view.member != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          view.member!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium?.copyWith(
                            color: onImage.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              children: [
                                if (price.isNotEmpty)
                                  Text(
                                    price,
                                    style: text.titleLarge?.copyWith(
                                      color: onImage,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                if (hasDiscount &&
                                    view.originalPrice != view.price)
                                  Text(
                                    Formatters.price(view.originalPrice),
                                    style: text.bodyMedium?.copyWith(
                                      color: onImage.withValues(alpha: 0.7),
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: onImage.withValues(
                                        alpha: 0.7,
                                      ),
                                    ),
                                  ),
                                if (hasDiscount)
                                  Text(
                                    Formatters.discount(view.discount),
                                    style: text.labelLarge?.copyWith(
                                      color: scheme.primaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.icon(
                            onPressed: onAddToCart,
                            icon: const Icon(Icons.add_shopping_cart),
                            label: const Text(AppStrings.addToCart),
                          ),
                        ],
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

/// Display values of one slide, whether it is a deal or a product.
class _SlideView {
  final CatalogRef ref;
  final String route;
  final String label;
  final String title;
  final String? image;
  final String? member;
  final double? price;
  final double? originalPrice;
  final int? discount;

  const _SlideView({
    required this.ref,
    required this.route,
    required this.label,
    required this.title,
    required this.image,
    required this.member,
    required this.price,
    required this.originalPrice,
    required this.discount,
  });
}

/// Page dots (the current one is a pill) with previous / next buttons.
class _SliderControls extends StatelessWidget {
  final int count;
  final int page;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _SliderControls({
    required this.count,
    required this.page,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: AppStrings.heroSlideOf(page + 1, count),
              liveRegion: true,
              child: ExcludeSemantics(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < count; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: i == page ? 32 : 8,
                        height: 8,
                        decoration: ShapeDecoration(
                          shape: const StadiumBorder(),
                          color: i == page
                              ? scheme.primary
                              : scheme.outlineVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: AppStrings.previousSlide,
            icon: const Icon(Icons.chevron_left),
            onPressed: onPrevious,
          ),
          IconButton(
            tooltip: AppStrings.nextSlide,
            icon: const Icon(Icons.chevron_right),
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}
