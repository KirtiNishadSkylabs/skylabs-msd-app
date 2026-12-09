import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msd/cards_showcase.dart';
import 'package:msd/theme.dart';

Future<void> _pump(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: MaterialTheme(ThemeData.light().textTheme).light(),
      home: const CardsShowcasePage(),
    ),
  );
}

void main() {
  for (final width in [400.0, 900.0]) {
    testWidgets(
      'every tab scrolls to the end without errors (${width.toInt()}px)',
      (tester) async {
        await _pump(tester, width);

        for (final tab in [
          'Cards',
          'Feature card',
          'Offer card',
          'Tile card',
        ]) {
          await tester.tap(find.widgetWithText(Tab, tab));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$tab tab');

          final scrollable = find.byType(Scrollable).last;
          for (var i = 0; i < 25; i++) {
            await tester.drag(scrollable, const Offset(0, -500));
            await tester.pump();
          }
          expect(tester.takeException(), isNull, reason: '$tab tab, scrolled');
        }
      },
    );
  }

  testWidgets('the offer tab filters and toggles update the cards', (
    tester,
  ) async {
    await _pump(tester, 400);
    await tester.tap(find.widgetWithText(Tab, 'Offer card'));
    await tester.pumpAndSettle();

    // Gallery on by default: deals show previous / next controls.
    expect(find.byTooltip(RegExp('Next image of')), findsWidgets);
    await tester.tap(find.widgetWithText(FilterChip, 'Image slider'));
    await tester.pumpAndSettle();
    expect(find.byTooltip(RegExp('Next image of')), findsNothing);

    // Favourite a card.
    await tester.tap(find.byTooltip(RegExp('^Save ')).first);
    await tester.pump();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });
}
