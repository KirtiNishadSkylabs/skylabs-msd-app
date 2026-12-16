import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:msd/m3_showcase.dart';

/// The 25 components of https://m3.material.io/components that the showcase
/// covers, in page order (the header is shown upper-cased).
const _sections = [
  'App bars',
  'Badges',
  'Buttons',
  'Cards',
  'Carousel',
  'Checkbox',
  'Chips',
  'Date & time pickers',
  'Dialogs',
  'Divider',
  'Lists',
  'Loading & progress',
  'Menus',
  'Navigation',
  'Radio button',
  'Scroll fields',
  'Search',
  'Sheets',
  'Sliders',
  'Snackbar',
  'Switch',
  'Tabs',
  'Text fields',
  'Toolbars',
  'Tooltips',
];

Future<void> _pumpShowcase(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 800); // phone-sized
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(home: M3ShowcasePage()));
  await tester.pump();
}

Finder get _page => find.byType(Scrollable).first;

Future<void> _goTo(WidgetTester tester, Finder target) =>
    tester.scrollUntilVisible(target, 400, scrollable: _page);

void main() {
  testWidgets('M3ShowcasePage renders without errors', (tester) async {
    await _pumpShowcase(tester);
    expect(find.text('M3 Component Showcase'), findsAtLeastNWidgets(1));
  });

  testWidgets('every M3 component section renders without layout errors', (
    tester,
  ) async {
    await _pumpShowcase(tester);

    for (final name in _sections) {
      debugPrint('GOTO ' + name);
      await _goTo(tester, find.text(name.toUpperCase()));
      await tester.pump();
      // takeException() surfaces overflow / build errors of that section.
      expect(tester.takeException(), isNull, reason: 'section "$name"');
    }
    // And on past the last section.
    await tester.drag(_page, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('radio buttons are driven by RadioGroup', (tester) async {
    await _pumpShowcase(tester);
    final tile = find.widgetWithText(RadioListTile<int>, 'Option 2');
    await _goTo(tester, tile);

    await tester.tap(tile);
    await tester.pump();

    final group = tester.widget<RadioGroup<int>>(find.byType(RadioGroup<int>));
    expect(group.groupValue, 1);
  });

  testWidgets('tristate checkbox cycles null -> false -> true -> null', (
    tester,
  ) async {
    await _pumpShowcase(tester);
    await _goTo(tester, find.text('Tristate'));

    final box = find.byWidgetPredicate((w) => w is Checkbox && w.tristate);
    expect(tester.widget<Checkbox>(box).value, isNull);
    for (final expected in [false, true, null]) {
      await tester.tap(box);
      await tester.pump();
      expect(tester.widget<Checkbox>(box).value, expected);
    }
  });

  testWidgets('uses the SDK carousel, secondary tabs and the side sheet', (
    tester,
  ) async {
    await _pumpShowcase(tester);

    await _goTo(tester, find.byType(CarouselView).first);
    expect(find.byType(CarouselView), findsWidgets);

    await _goTo(tester, find.text('Overview'));
    expect(find.text('Specs'), findsWidgets);

    await _goTo(tester, find.text('Open side sheet'));
    await tester.tap(find.text('Open side sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Side sheet'), findsOneWidget);
  });

  testWidgets('progress indicators and sliders follow the 2024 spec', (
    tester,
  ) async {
    await _pumpShowcase(tester);
    await _goTo(tester, find.byType(LinearProgressIndicator).first);
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator).first,
          )
          .year2023,
      isFalse,
    );
    await _goTo(tester, find.byType(Slider).first);
    expect(tester.widget<Slider>(find.byType(Slider).first).year2023, isFalse);
  });
}
