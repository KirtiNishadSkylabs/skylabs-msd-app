import 'package:flutter/material.dart';

import 'core/constants/app_strings.dart';
import 'core/widgets/app_snackbar.dart';
import 'core/widgets/cards/cards.dart';
import 'features/deals/model/deal_model.dart';
import 'features/products/model/product_model.dart';
import 'shared/models/catalog_refs.dart';
import 'shared/utils/deal_images.dart';
import 'shared/widgets/offer_card.dart';

/// The app's cards, one tab per kind, mirroring the web component showcase:
/// Cards, Feature card, Offer card, Tile card.
///
/// Every tab builds its cards lazily (`ListView.builder` / `SliverGrid`), so
/// only what is on screen is created; images load when their card is built.
class CardsShowcasePage extends StatelessWidget {
  const CardsShowcasePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.cardShowcase),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Cards'),
              Tab(text: 'Feature card'),
              Tab(text: 'Offer card'),
              Tab(text: 'Tile card'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _CardsTab(),
            _FeatureCardTab(),
            _OfferCardTab(),
            _TileTab(),
          ],
        ),
      ),
    );
  }
}

// ─── shared bits ─────────────────────────────────────────────────────────────

/// Widest a showcase column gets, so the "list" layouts can sit side by side
/// on a tablet.
const double _kMaxWidth = 720;

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.labelLarge?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

/// A lazily built column of demo entries.
class _LazyColumn extends StatelessWidget {
  final List<WidgetBuilder> entries;

  const _LazyColumn({required this.entries});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, i) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _kMaxWidth),
          child: entries[i](context),
        ),
      ),
    );
  }
}

void _tapped(BuildContext context, String what) =>
    AppSnackBar.show(context, what);

// ─── Cards ───────────────────────────────────────────────────────────────────

class _CardsTab extends StatelessWidget {
  const _CardsTab();

  Widget _addToCart(BuildContext context) => FilledButton.icon(
    onPressed: () => _tapped(context, 'Added to cart'),
    icon: const Icon(Icons.shopping_bag_outlined),
    label: const Text(AppStrings.addToCart),
  );

  @override
  Widget build(BuildContext context) {
    return _LazyColumn(
      entries: [
        (_) =>
            const _Label('Basic card: filled, outlined and elevated (AppCard)'),
        for (final variant in AppCardVariant.values)
          (_) => AppCard(variant: variant, child: Text('${variant.name} card')),
        (_) => const _Label(
          'Product card: badge, favourite, member, place, rating and price',
        ),
        (c) => AppProductCard(
          image: kDealImages[0],
          imageAlt: 'Massage therapy',
          badge: 'Popular Gift',
          isFavorite: false,
          onFavoriteChanged: (_) {},
          eyebrow: 'Just Relax Spa',
          heading: 'Enjoy a 90-minute VIP facial and body massage package',
          location: 'Center City East, Philadelphia',
          distance: '11 mi',
          rating: 4.7,
          reviews: 783,
          originalPrice: '\$220',
          price: '\$159',
          discount: '-28%',
          priceNote: '\$119.25 with code SUMMER',
          onTap: () => _tapped(c, 'Opened massage package'),
        ),
        (c) => AppProductCard(
          variant: AppProductCardVariant.outlined,
          image: kDealImages[1],
          imageAlt: 'The Grand Hotel at night',
          onFavoriteChanged: (_) {},
          tag: 'Hotel',
          tagIcon: Icons.hotel,
          heading: 'The Grand Hotel at the Grand Canyon',
          location: 'Tusayan, United States',
          score: 8.5,
          scoreLabel: 'Very Good',
          reviews: 4798,
          pricePrefix: 'Starting from',
          originalPrice: '\$215',
          price: '\$172',
          onTap: () => _tapped(c, 'Opened hotel'),
        ),
        (c) => AppImageCard(
          image: kDealImages[2],
          imageAlt: 'Children playing in a cottage garden',
          label: 'Cottages',
          onTap: () => _tapped(c, 'Opened Cottages'),
        ),
        (c) => AppCategoryCard(
          image: kDealImages[3],
          imageAlt: 'Los Angeles hills',
          heading: 'Los Angeles',
          subheading: '4,781 properties',
          onTap: () => _tapped(c, 'Opened Los Angeles'),
        ),
        (_) => const AppInfoCard(
          align: AppCardAlign.center,
          icon: Icons.support_agent,
          heading: 'Trusted 24/7 customer service you can rely on',
          subheading: "We're always here to help",
        ),
        (_) => const _Label(
          'Product card with an Add to cart action: plain and outlined',
        ),
        (c) => AppProductCard(
          image: kDealImages[4],
          imageAlt: 'Aromatherapy diffuser gift set',
          badge: 'Best Seller',
          eyebrow: 'Serenity Co.',
          heading: 'Aromatherapy Diffuser Gift Set',
          originalPrice: '\$89',
          price: '\$64',
          discount: '-28%',
          onTap: () => _tapped(c, 'Opened gift set'),
          actions: _addToCart(c),
        ),
        (c) => AppProductCard(
          variant: AppProductCardVariant.outlined,
          image: kDealImages[5],
          imageAlt: 'Himalayan salt lamp',
          eyebrow: 'Serenity Co.',
          heading: 'Himalayan Salt Lamp',
          price: '\$38',
          onTap: () => _tapped(c, 'Opened salt lamp'),
          actions: _addToCart(c),
        ),
        (_) => const _Label('List layout (side by side from 600 wide)'),
        (c) => AppProductCard(
          layout: AppCardLayout.horizontal,
          image: kDealImages[6],
          imageAlt: 'Scented candle trio',
          eyebrow: 'Serenity Co.',
          heading: 'Scented Candle Trio — Lavender, Sandalwood, Citrus',
          price: '\$42',
          onTap: () => _tapped(c, 'Opened candle trio'),
          actions: _addToCart(c),
        ),
        (c) => AppProductCard(
          variant: AppProductCardVariant.outlined,
          layout: AppCardLayout.horizontal,
          image: kDealImages[7],
          imageAlt: 'Himalayan salt lamp, bedside',
          eyebrow: 'Serenity Co.',
          heading: 'Himalayan Salt Lamp — Bedside Edition',
          price: '\$45',
          onTap: () => _tapped(c, 'Opened bedside lamp'),
          actions: _addToCart(c),
        ),
      ],
    );
  }
}

// ─── Feature card ────────────────────────────────────────────────────────────

class _FeatureCardTab extends StatelessWidget {
  const _FeatureCardTab();

  @override
  Widget build(BuildContext context) {
    return _LazyColumn(
      entries: [
        (_) => const _Label('Container colors with a CTA'),
        (c) => AppFeatureCard(
          color: AppCardColor.primary,
          icon: Icons.card_giftcard,
          iconStyle: AppCardIconStyle.surface,
          headline: 'Give the gift of wellness',
          text: 'Gift a spa day. Redeemable at 200+ partner spas across India.',
          ctaLabel: 'Buy gift card',
          onCtaPressed: () => _tapped(c, 'Buy gift card'),
        ),
        (c) => AppFeatureCard(
          color: AppCardColor.surfaceHigh,
          icon: Icons.payments,
          iconStyle: AppCardIconStyle.surface,
          headline: 'Unlock member-only pricing',
          text:
              'Sign in to save deals, track bookings and see exclusive rates.',
          ctaLabel: 'Sign in',
          onCtaPressed: () => _tapped(c, 'Sign in'),
        ),
        (c) => AppFeatureCard(
          color: AppCardColor.secondary,
          icon: Icons.event_available,
          iconStyle: AppCardIconStyle.surface,
          headline: 'Book in 30 seconds',
          text: 'Pick a slot, pay online and get instant confirmation.',
          ctaLabel: 'Browse deals',
          ctaIcon: Icons.arrow_forward,
          onCtaPressed: () => _tapped(c, 'Browse deals'),
        ),
        (_) => const AppFeatureCard(
          color: AppCardColor.tertiary,
          icon: Icons.verified,
          iconStyle: AppCardIconStyle.surface,
          headline: 'Verified partners',
          text: 'Every spa is checked for hygiene, licensing and reviews.',
        ),
        (c) => AppFeatureCard(
          color: AppCardColor.inverse,
          icon: Icons.support_agent,
          iconStyle: AppCardIconStyle.tonal,
          iconShape: AppCardIconShape.full,
          headline: 'Talk to a wellness expert',
          text: 'Not sure what to book? We will help you choose.',
          ctaLabel: 'Chat with us',
          onCtaPressed: () => _tapped(c, 'Chat with us'),
        ),
        (_) => const _Label(
          'No background, outlined, elevated, no icon, custom actions',
        ),
        (c) => AppFeatureCard(
          color: AppCardColor.none,
          variant: AppCardVariant.outlined,
          icon: Icons.spa,
          iconStyle: AppCardIconStyle.tonal,
          headline: 'Outlined, no fill',
          text: 'variant outlined, color none',
          ctaLabel: 'Learn more',
          onCtaPressed: () => _tapped(c, 'Learn more'),
        ),
        (_) => const AppFeatureCard(
          variant: AppCardVariant.elevated,
          icon: Icons.spa,
          iconStyle: AppCardIconStyle.plain,
          headline: 'Elevated, plain icon',
          text: 'variant elevated, iconStyle plain',
        ),
        (c) => AppFeatureCard(
          shape: AppCardShape.medium,
          headline: 'No icon',
          text: 'Headline and text only, medium shape.',
          actions: [
            FilledButton(
              onPressed: () => _tapped(c, 'Primary'),
              child: const Text('Primary'),
            ),
            TextButton(
              onPressed: () => _tapped(c, 'Secondary'),
              child: const Text('Secondary'),
            ),
          ],
        ),
        (_) =>
            const _Label('With an image, horizontal (side by side from 600)'),
        (c) => AppFeatureCard(
          layout: AppCardLayout.horizontal,
          image: kDealImages[8],
          imageAlt: 'A calm spa treatment room',
          headline: 'Spa days made simple',
          text: 'Find and book treatments near you.',
          ctaLabel: 'Explore',
          ctaIcon: Icons.arrow_forward,
          onCtaPressed: () => _tapped(c, 'Explore'),
        ),
      ],
    );
  }
}

// ─── Offer card ──────────────────────────────────────────────────────────────

class _OfferCardTab extends StatefulWidget {
  const _OfferCardTab();

  @override
  State<_OfferCardTab> createState() => _OfferCardTabState();
}

class _OfferCardTabState extends State<_OfferCardTab> {
  AppCardColor? _color;
  bool _slider = true;
  AppCardLayout _layout = AppCardLayout.vertical;
  final _favorites = <String>{};

  static const _ratings = {
    'deal': OfferRating(4.7, 4273),
    'product': OfferRating(4.5, 312),
  };

  static const _tags = [
    OfferTag('New', AppBadgeColor.tertiary, AppBadgeTone.tonal),
    OfferTag('Deal', AppBadgeColor.primary),
    OfferTag('Hot', AppBadgeColor.error),
    OfferTag('Expire soon', AppBadgeColor.error, AppBadgeTone.tonal),
  ];

  /// Sample catalog items, bound exactly like API data.
  static final _items = <OfferItem>[
    OfferItem.deal(
      _deal(0, 'Deep tissue massage — 60 min', 'Vitality Wellness', 2.1),
    ),
    OfferItem.deal(
      _deal(3, 'Signature facial and glow treatment', 'Aura Skin Studio', 5.9),
    ),
    OfferItem.product(
      _product(6, 'Aromatherapy Diffuser Gift Set', 'Serenity Co.'),
    ),
    OfferItem.product(_product(9, 'Himalayan Salt Lamp', 'Serenity Co.')),
  ];

  static DealModel _deal(int image, String title, String member, double km) =>
      DealModel(
        id: 'deal-$image',
        title: title,
        slug: 'deal-$image',
        images: [
          for (var i = 0; i < 3; i++)
            kDealImages[(image + i) % kDealImages.length],
        ],
        originalPrice: 2500,
        salePrice: 2000,
        discountPercent: 20,
        vendor: VendorModel(
          id: 'v$image',
          slug: 'v$image',
          businessName: member,
          city: 'New Delhi',
        ),
        branch: const BranchModel(
          id: 'b',
          name: 'Greater Kailash',
          address: 'Greater Kailash, New Delhi',
        ),
        distanceKm: km,
      );

  static ProductModel _product(
    int image,
    String name,
    String brand,
  ) => ProductModel(
    id: 'product-$image',
    name: name,
    slug: 'product-$image',
    image: kDealImages[image % kDealImages.length],
    price: 1299,
    originalPrice: 1799,
    discount: 28,
    summary: 'A calming gift for the home. Free delivery on orders above ₹999.',
    vendor: VendorModel(id: 'p$image', slug: 'p$image', businessName: brand),
  );

  @override
  Widget build(BuildContext context) {
    final colors = <AppCardColor?>[null, ...AppCardColor.values];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      // One header row, then one row per card: built only when scrolled to.
      itemCount: _items.length + 1,
      itemBuilder: (context, index) {
        final Widget child;
        if (index == 0) {
          child = Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownMenu<AppCardColor?>(
                  label: const Text('Card colour'),
                  initialSelection: _color,
                  onSelected: (v) => setState(() => _color = v),
                  dropdownMenuEntries: [
                    for (final c in colors)
                      DropdownMenuEntry(value: c, label: c?.name ?? 'default'),
                  ],
                ),
                FilterChip(
                  label: const Text('Image slider'),
                  selected: _slider,
                  onSelected: (v) => setState(() => _slider = v),
                ),
                SegmentedButton<AppCardLayout>(
                  segments: const [
                    ButtonSegment(
                      value: AppCardLayout.vertical,
                      icon: Icon(Icons.grid_view),
                      label: Text('Grid view'),
                    ),
                    ButtonSegment(
                      value: AppCardLayout.horizontal,
                      icon: Icon(Icons.view_list),
                      label: Text('List view'),
                    ),
                  ],
                  selected: {_layout},
                  onSelectionChanged: (v) => setState(() => _layout = v.first),
                ),
              ],
            ),
          );
        } else {
          final item = _items[index - 1];
          child = Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: OfferCard(
              item: item,
              color: _color,
              variant: AppProductCardVariant.outlined,
              layout: _layout,
              tag: _tags[(index - 1) % _tags.length],
              rating: _ratings[item is DealOffer ? 'deal' : 'product'],
              showGallery: _slider,
              onTap: () => _tapped(context, 'Opened offer'),
              onAddToCart: () => _tapped(context, 'Added to cart'),
              isFavorite: _favorites.contains(item.id),
              onFavoriteChanged: (on) => setState(
                () => on ? _favorites.add(item.id) : _favorites.remove(item.id),
              ),
            ),
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _kMaxWidth),
            child: child,
          ),
        );
      },
    );
  }
}

// ─── Tile card ───────────────────────────────────────────────────────────────

class _TileTab extends StatelessWidget {
  const _TileTab();

  @override
  Widget build(BuildContext context) {
    // Variants and colours; linked tiles show the M3 state layer.
    final variants = <WidgetBuilder>[
      (c) => AppTileCard(
        icon: Icons.healing,
        headline: 'Therapy',
        text: '12 deals',
        onTap: () => _tapped(c, 'Therapy'),
      ),
      (c) => AppTileCard(
        icon: Icons.self_improvement,
        headline: 'Massage',
        text: '48 deals',
        variant: AppCardVariant.filled,
        color: AppCardColor.surfaceHigh,
        onTap: () => _tapped(c, 'Massage'),
      ),
      (c) => AppTileCard(
        icon: Icons.hot_tub,
        headline: 'Spa & retreats',
        text: '9 deals',
        variant: AppCardVariant.elevated,
        onTap: () => _tapped(c, 'Spa & retreats'),
      ),
      (c) => AppTileCard(
        icon: Icons.spa,
        headline: 'Wellness',
        text: '21 deals',
        variant: AppCardVariant.filled,
        color: AppCardColor.primary,
        iconStyle: AppCardIconStyle.surface,
        onTap: () => _tapped(c, 'Wellness'),
      ),
      (_) => const AppTileCard(
        icon: Icons.content_cut,
        headline: 'Hair & nails',
        text: '17 deals',
        variant: AppCardVariant.filled,
        color: AppCardColor.secondary,
        iconStyle: AppCardIconStyle.surface,
        iconShape: AppCardIconShape.full,
      ),
      (_) => const AppTileCard(
        icon: Icons.face_retouching_natural,
        headline: 'Skin & beauty',
        text: '30 deals',
        variant: AppCardVariant.filled,
        color: AppCardColor.tertiary,
        iconStyle: AppCardIconStyle.surface,
      ),
    ];

    final styles = <WidgetBuilder>[
      (_) => const AppTileCard(
        icon: Icons.favorite,
        headline: 'Tonal icon',
        text: 'iconStyle tonal',
        iconStyle: AppCardIconStyle.tonal,
      ),
      (_) => const AppTileCard(
        icon: Icons.favorite,
        headline: 'Plain icon',
        text: 'iconStyle plain',
        iconStyle: AppCardIconStyle.plain,
      ),
      (_) => const AppTileCard(
        icon: Icons.favorite,
        headline: 'Round icon',
        text: 'iconShape full',
        iconShape: AppCardIconShape.full,
      ),
      (_) => const AppTileCard(
        icon: Icons.favorite,
        headline: 'Square corners',
        text: 'shape small',
        shape: AppCardShape.small,
        iconShape: AppCardIconShape.small,
      ),
      (_) => const AppTileCard(
        icon: Icons.favorite,
        headline: 'Centered',
        text: 'align center',
        align: AppCardAlign.center,
      ),
      (_) => const AppTileCard(
        headline: 'No icon',
        text: 'Text only, no background',
        color: AppCardColor.none,
      ),
      (_) => const AppTileCard(
        icon: Icons.nightlight,
        headline: 'Inverse',
        text: 'color inverse',
        variant: AppCardVariant.filled,
        color: AppCardColor.inverse,
        iconStyle: AppCardIconStyle.tonal,
      ),
    ];

    SliverGrid grid(List<WidgetBuilder> tiles) => SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        // Padding, icon and gaps (96) plus up to two lines each of headline
        // and text, which grow with the user's text size.
        mainAxisExtent: 96 + 88 * MediaQuery.textScalerOf(context).scale(1),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: tiles.length,
      itemBuilder: (context, i) => tiles[i](context),
    );

    return CustomScrollView(
      slivers: [
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          sliver: SliverToBoxAdapter(
            child: _Label(
              'Variants and colors (linked tiles show the M3 state layer)',
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: grid(variants),
        ),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
          sliver: SliverToBoxAdapter(
            child: _Label(
              'Icon styles, icon shapes, shapes, alignment, no icon',
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: grid(styles),
        ),
      ],
    );
  }
}
