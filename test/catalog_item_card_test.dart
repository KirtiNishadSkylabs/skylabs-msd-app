import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msd/core/widgets/catalog_item_card.dart';

void main() {
  for (final scale in [1.0, 1.3, 1.6]) {
    testWidgets('card fits a 320px screen at text scale $scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: CatalogItemCard(
                  title:
                      'A very long deal title that wraps onto a second line and is clipped after',
                  price: 125000,
                  originalPrice: 150000,
                  discountPercent: 17,
                  vendorName: 'UrbanGlow Beauty & Care Private Limited India',
                  locationText:
                      'Connaught Place, Block A, Inner Circle, New Delhi',
                  distanceText: '125.9 km',
                  onAddToCart: () {},
                  onFavorite: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
