import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msd/core/widgets/cards/cards.dart';
import 'package:msd/features/deals/model/deal_model.dart';
import 'package:msd/features/products/model/product_model.dart';
import 'package:msd/shared/models/catalog_refs.dart';
import 'package:msd/shared/widgets/offer_card.dart';
import 'package:msd/theme.dart';

/// Pumps [child] with the app's M3 theme on a phone-sized (or [width]) screen.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 400,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = Size(width, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final theme = MaterialTheme(ThemeData.light().textTheme);
  await tester.pumpWidget(
    MaterialApp(
      theme: brightness == Brightness.light ? theme.light() : theme.dark(),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

DealModel _deal({String? tag, List<String>? images}) => DealModel(
  id: 'd1',
  title: 'Deep tissue massage',
  slug: 'deep-tissue',
  images: images ?? const ['assets/images/deals/d-1.jpg'],
  originalPrice: 2500,
  salePrice: 2000,
  discountPercent: 20,
  tag: tag,
  distanceKm: 2.14,
  vendor: const VendorModel(
    id: 'v',
    slug: 'v',
    businessName: 'Vitality Wellness',
    city: 'New Delhi',
  ),
  branch: const BranchModel(
    id: 'b',
    name: 'GK',
    address: 'Greater Kailash, New Delhi',
  ),
);

const _product = ProductModel(
  id: 'p1',
  name: 'Salt Lamp',
  slug: 'salt-lamp',
  image: 'assets/images/deals/d-2.jpg',
  price: 1299,
  originalPrice: 1799,
  discount: 28,
  summary: 'A calming lamp for the home.',
  vendor: VendorModel(id: 'v2', slug: 'v2', businessName: 'Serenity Co.'),
);

void main() {
  group('AppCard', () {
    testWidgets('draws all three variants and handles taps', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        Column(
          children: [
            for (final v in AppCardVariant.values)
              AppCard(variant: v, onTap: () => taps++, child: Text(v.name)),
          ],
        ),
      );

      for (final v in AppCardVariant.values) {
        expect(find.text(v.name), findsOneWidget);
      }
      await tester.tap(find.text('outlined'));
      expect(taps, 1);
    });

    testWidgets('a tappable card reads as one item', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        AppCard(onTap: () {}, child: const Text('Open the offer')),
      );
      final data = tester.getSemantics(find.byType(AppCard)).getSemanticsData();
      expect(data.label, 'Open the offer');
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });
  });

  group('AppTileCard', () {
    testWidgets('shows icon, headline and text; tap opens it', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        AppTileCard(
          icon: Icons.healing,
          headline: 'Therapy',
          text: '12 deals',
          onTap: () => taps++,
        ),
      );
      expect(find.byIcon(Icons.healing), findsOneWidget);
      expect(find.text('Therapy'), findsOneWidget);
      expect(find.text('12 deals'), findsOneWidget);

      await tester.tap(find.text('Therapy'));
      expect(taps, 1);
    });

    testWidgets('a tappable tile is one focusable item "headline, text"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        AppTileCard(
          icon: Icons.healing,
          headline: 'Therapy',
          text: '12 deals',
          onTap: () {},
        ),
      );
      final data = tester
          .getSemantics(find.byType(AppTileCard))
          .getSemanticsData();
      expect(data.label, contains('Therapy'));
      expect(data.label, contains('12 deals'));
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expect(data.hasAction(SemanticsAction.focus), isTrue);
      handle.dispose();
    });

    testWidgets('every colour, variant and icon style builds', (tester) async {
      await _pump(
        tester,
        Column(
          children: [
            for (final c in AppCardColor.values)
              for (final v in AppCardVariant.values)
                AppTileCard(
                  icon: Icons.spa,
                  headline: '${c.name}-${v.name}',
                  color: c,
                  variant: v,
                ),
            for (final s in AppCardIconStyle.values)
              AppTileCard(
                icon: Icons.spa,
                headline: 'icon-${s.name}',
                iconStyle: s,
              ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('inverse-elevated'), findsOneWidget);
    });
  });

  group('AppFeatureCard', () {
    testWidgets('call to action fires; actions slot replaces it', (
      tester,
    ) async {
      var cta = 0;
      var custom = 0;
      await _pump(
        tester,
        Column(
          children: [
            AppFeatureCard(
              headline: 'Book in 30 seconds',
              text: 'Pick a slot.',
              ctaLabel: 'Browse deals',
              ctaIcon: Icons.arrow_forward,
              onCtaPressed: () => cta++,
            ),
            AppFeatureCard(
              headline: 'Custom',
              actions: [
                TextButton(
                  onPressed: () => custom++,
                  child: const Text('Secondary'),
                ),
              ],
            ),
          ],
        ),
      );

      await tester.tap(find.text('Browse deals'));
      await tester.tap(find.text('Secondary'));
      expect(cta, 1);
      expect(custom, 1);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    });

    testWidgets('a call to action needs a handler', (tester) async {
      expect(() => AppFeatureCard(ctaLabel: 'Go'), throwsAssertionError);
    });

    testWidgets('horizontal: side by side when wide, stacked when narrow', (
      tester,
    ) async {
      Future<(Offset, Offset)> positions(double width) async {
        await _pump(
          tester,
          const AppFeatureCard(
            layout: AppCardLayout.horizontal,
            headline: 'Headline',
            text: 'Some supporting text',
          ),
          width: width,
        );
        await tester.pump();
        return (
          tester.getTopLeft(find.text('Headline')),
          tester.getTopLeft(find.text('Some supporting text')),
        );
      }

      final wide = await _pumpWithCta(tester, 900);
      expect(wide.cta.dx, greaterThan(wide.text.dx)); // beside the copy
      final narrow = await _pumpWithCta(tester, 400);
      expect(narrow.cta.dy, greaterThan(narrow.text.dy)); // under the copy
      // keep the helper above referenced
      expect(positions, isNotNull);
    });
  });

  group('AppProductCard', () {
    testWidgets('shows its text and reads rating and price aloud', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const AppProductCard(
          heading: 'Massage package',
          eyebrow: 'Just Relax Spa',
          location: 'Center City',
          distance: '11 mi',
          rating: 4.7,
          reviews: 783,
          originalPrice: r'$220',
          price: r'$159',
          discount: '-28%',
        ),
      );

      expect(find.text('Massage package'), findsOneWidget);
      expect(find.text('Center City'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Rated 4.7 out of 5, 783 reviews'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'\$159, was \$220, -28%')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('a score replaces the star rating', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const AppProductCard(
          heading: 'Grand Hotel',
          score: 8.5,
          scoreLabel: 'Very Good',
          reviews: 4798,
        ),
      );
      expect(
        find.bySemanticsLabel('Score 8.5 out of 10, Very Good, 4798 reviews'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.star), findsNothing);
      handle.dispose();
    });

    testWidgets('favourite toggles and says what it will do', (tester) async {
      bool? last;
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => AppProductCard(
            heading: 'Lamp',
            isFavorite: last ?? false,
            onFavoriteChanged: (v) => setState(() => last = v),
          ),
        ),
      );

      expect(find.byTooltip('Add to favorites'), findsOneWidget);
      await tester.tap(find.byTooltip('Add to favorites'));
      await tester.pump();
      expect(last, isTrue);
      expect(find.byTooltip('Remove from favorites'), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });

    testWidgets('whole card opens; the member link and actions are separate', (
      tester,
    ) async {
      var card = 0, member = 0, add = 0;
      await _pump(
        tester,
        AppProductCard(
          heading: 'Lamp',
          eyebrow: 'Serenity Co.',
          onEyebrowTap: () => member++,
          onTap: () => card++,
          actions: FilledButton(
            onPressed: () => add++,
            child: const Text('Add to cart'),
          ),
        ),
      );

      await tester.tap(find.text('Lamp'));
      await tester.tap(find.text('Serenity Co.'));
      await tester.tap(find.text('Add to cart'));
      expect((card, member, add), (1, 1, 1));
    });

    testWidgets('divided price-first card: member and place under a divider', (
      tester,
    ) async {
      await _pump(
        tester,
        const AppProductCard(
          priceFirst: true,
          divided: true,
          heading: 'Deal',
          eyebrow: 'Vitality',
          location: 'Greater Kailash',
          distance: '2.1 km',
          price: '₹2,000',
        ),
      );
      expect(find.byType(Divider), findsOneWidget);
      expect(find.byIcon(Icons.location_on), findsOneWidget);
      expect(find.byIcon(Icons.near_me), findsOneWidget);
      expect(find.text('Vitality'), findsOneWidget);
    });

    testWidgets('horizontal layout: image beside the body when wide', (
      tester,
    ) async {
      await _pump(
        tester,
        const AppProductCard(
          layout: AppCardLayout.horizontal,
          image: 'assets/images/deals/d-1.jpg',
          heading: 'Lamp',
          price: r'$42',
        ),
        width: 900,
      );
      final image = tester.getRect(find.byType(CardImage));
      final heading = tester.getRect(find.text('Lamp'));
      expect(heading.left, greaterThanOrEqualTo(image.right));

      await _pump(
        tester,
        const AppProductCard(
          layout: AppCardLayout.horizontal,
          image: 'assets/images/deals/d-1.jpg',
          heading: 'Lamp',
          price: r'$42',
        ),
      );
      final stackedImage = tester.getRect(find.byType(CardImage));
      expect(
        tester.getRect(find.text('Lamp')).top,
        greaterThanOrEqualTo(stackedImage.bottom),
      );
    });
  });

  group('OfferCard (data binding)', () {
    testWidgets('a deal fills price, discount, member, place, distance', (
      tester,
    ) async {
      await _pump(tester, OfferCard(item: OfferItem.deal(_deal(tag: 'hot'))));

      expect(find.text('Deep tissue massage'), findsOneWidget);
      expect(find.textContaining('₹2,000', findRichText: true), findsOneWidget);
      expect(find.textContaining('₹2,500', findRichText: true), findsOneWidget);
      expect(find.textContaining('-20%', findRichText: true), findsOneWidget);
      expect(find.text('Vitality Wellness'), findsOneWidget);
      expect(find.text('Greater Kailash, New Delhi'), findsOneWidget);
      expect(find.text('2.1 km'), findsOneWidget);
      expect(find.text('Hot'), findsOneWidget); // API tag -> badge
      expect(find.byType(Divider), findsOneWidget); // deals are divided
    });

    testWidgets('a product shows its description, no place or distance', (
      tester,
    ) async {
      await _pump(tester, const OfferCard(item: OfferItem.product(_product)));
      expect(find.text('Salt Lamp'), findsOneWidget);
      expect(find.text('A calming lamp for the home.'), findsOneWidget);
      expect(find.textContaining('₹1,299', findRichText: true), findsOneWidget);
      expect(find.byIcon(Icons.near_me), findsNothing);
      expect(find.byType(Divider), findsNothing);
    });

    testWidgets('prices equal -> no strike-through; unknown tag -> no badge', (
      tester,
    ) async {
      final deal = DealModel(
        id: 'x',
        title: 'Flat price',
        slug: 'x',
        originalPrice: 500,
        salePrice: 500,
        tag: 'mystery',
      );
      await _pump(tester, OfferCard(item: OfferItem.deal(deal)));
      expect(find.textContaining('₹500', findRichText: true), findsOneWidget);
      expect(find.byType(AppBadge), findsNothing);
    });

    testWidgets('add to cart and favourite call back', (tester) async {
      var added = 0;
      bool? fav;
      await _pump(
        tester,
        OfferCard(
          item: OfferItem.deal(_deal()),
          onAddToCart: () => added++,
          onFavoriteChanged: (v) => fav = v,
        ),
      );

      await tester.tap(find.text('Add to cart'));
      await tester.tap(find.byTooltip('Save Deep tissue massage'));
      expect(added, 1);
      expect(fav, isTrue);
    });

    testWidgets('the gallery swipes with prev / next and announces itself', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        OfferCard(
          item: OfferItem.deal(
            _deal(
              images: const [
                'assets/images/deals/d-1.jpg',
                'assets/images/deals/d-2.jpg',
                'assets/images/deals/d-3.jpg',
              ],
            ),
          ),
          showGallery: true,
        ),
      );

      expect(
        find.bySemanticsLabel('Deep tissue massage, image 1 of 3'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Next image of Deep tissue massage'));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Deep tissue massage, image 2 of 3'),
        findsOneWidget,
      );
      // Loops backwards past the first image.
      await tester.tap(find.byTooltip('Previous image of Deep tissue massage'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Previous image of Deep tissue massage'));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Deep tissue massage, image 3 of 3'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('a single image shows no gallery controls', (tester) async {
      await _pump(
        tester,
        OfferCard(item: OfferItem.deal(_deal()), showGallery: true),
      );
      expect(find.byType(AppImageSlider), findsNothing);
      expect(find.byTooltip('Next image of Deep tissue massage'), findsNothing);
    });
  });

  group('lazy loading', () {
    testWidgets('a long list builds only the cards on screen', (tester) async {
      var built = 0;
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: MaterialTheme(ThemeData.light().textTheme).light(),
          home: Scaffold(
            body: ListView.builder(
              itemCount: 1000,
              itemBuilder: (context, i) {
                built++;
                return OfferCard(item: OfferItem.deal(_deal()));
              },
            ),
          ),
        ),
      );

      expect(built, lessThan(20));
      expect(find.byType(OfferCard), findsAtLeastNWidgets(1));
      expect(find.byType(OfferCard).evaluate().length, lessThan(10));
    });

    testWidgets('the gallery builds only the visible image', (tester) async {
      await _pump(
        tester,
        OfferCard(
          item: OfferItem.deal(
            _deal(
              images: [
                for (var i = 1; i <= 10; i++) 'assets/images/deals/d-$i.jpg',
              ],
            ),
          ),
          showGallery: true,
        ),
      );
      // The current page (and at most its neighbours), never all ten.
      expect(find.byType(CardImage).evaluate().length, lessThan(4));
    });
  });

  group('accessibility', () {
    Widget everyCard() => Column(
      spacing: 16,
      children: [
        AppCard(onTap: () {}, child: const Text('Basic card')),
        AppTileCard(
          icon: Icons.spa,
          headline: 'Wellness',
          text: '21 deals',
          onTap: () {},
        ),
        AppFeatureCard(
          icon: Icons.card_giftcard,
          headline: 'Gift',
          text: 'Gift a spa day.',
          ctaLabel: 'Buy',
          onCtaPressed: () {},
        ),
        OfferCard(
          item: OfferItem.deal(_deal(tag: 'new')),
          rating: const OfferRating(4.7, 100),
          onTap: () {},
          onAddToCart: () {},
          onFavoriteChanged: (_) {},
        ),
        AppInfoCard(
          icon: Icons.support_agent,
          heading: 'Support',
          subheading: 'Always here',
        ),
      ],
    );

    for (final brightness in Brightness.values) {
      testWidgets('tap targets, labels and contrast (${brightness.name})', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, everyCard(), brightness: brightness);
        await tester.pump();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    testWidgets('titles are headings for screen reader navigation', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const AppFeatureCard(headline: 'Verified partners', text: 'Checked.'),
      );
      final heading = tester.getSemantics(find.text('Verified partners'));
      expect(heading.getSemanticsData().flagsCollection.isHeader, isTrue);
      handle.dispose();
    });
  });
}

/// A horizontal feature card with a CTA at [width]; returns where the copy
/// and the CTA ended up.
Future<({Offset text, Offset cta})> _pumpWithCta(
  WidgetTester tester,
  double width,
) async {
  await _pump(
    tester,
    AppFeatureCard(
      layout: AppCardLayout.horizontal,
      headline: 'Headline',
      text: 'Supporting text',
      ctaLabel: 'Go',
      onCtaPressed: () {},
    ),
    width: width,
  );
  await tester.pump();
  return (
    text: tester.getTopLeft(find.text('Supporting text')),
    cta: tester.getTopLeft(find.byType(FilledButton)),
  );
}
