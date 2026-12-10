import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/market/market_breadth.dart';
import 'package:tickora/core/market/widgets/market_breadth_bar.dart';
import 'package:tickora/core/strings/market_strings.dart';
import 'package:tickora/core/theme/app_theme.dart';

import '../../../helpers/layout_matrix.dart';

void main() {
  Widget app(MarketBreadth breadth) => MaterialApp(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    home: Scaffold(body: MarketBreadthBar(breadth: breadth)),
  );

  const breadth = MarketBreadth(advancing: 6, declining: 3, unchanged: 1);

  testWidgets('labels each count with an arrow, not colour alone', (
    tester,
  ) async {
    await tester.pumpWidget(app(breadth));

    expect(find.text(MarketStrings.rising(6)), findsOneWidget);
    expect(find.text(MarketStrings.falling(3)), findsOneWidget);
    expect(find.text(MarketStrings.unchanged(1)), findsOneWidget);
  });

  testWidgets('splits the bar in proportion to the counts', (tester) async {
    await tester.pumpWidget(app(breadth));

    final flexes = tester
        .widgetList<Expanded>(find.byType(Expanded))
        .map((e) => e.flex);
    // Same order as the labels: rising, unchanged, falling.
    expect(flexes, [6, 1, 3]);
  });

  testWidgets('paints every segment at the full bar height', (tester) async {
    await tester.pumpWidget(app(breadth));

    final segments = find.descendant(
      of: find.byType(Expanded),
      matching: find.byType(DecoratedBox),
    );
    expect(segments, findsNWidgets(3));
    for (final element in segments.evaluate()) {
      final size = (element.renderObject! as RenderBox).size;
      expect(size.height, 8);
      expect(size.width, greaterThan(0));
    }
  });

  testWidgets('spreads rising, unchanged and falling across one line', (
    tester,
  ) async {
    await tester.pumpWidget(app(breadth));

    final rising = tester.getRect(find.text(MarketStrings.rising(6)));
    final unchanged = tester.getRect(find.text(MarketStrings.unchanged(1)));
    final falling = tester.getRect(find.text(MarketStrings.falling(3)));
    expect(rising.top, unchanged.top);
    expect(unchanged.top, falling.top);
    expect(rising.right, lessThan(unchanged.left));
    expect(unchanged.right, lessThan(falling.left));
    // Falling sits at the far edge, under which the red segment ends.
    expect(falling.right, tester.getRect(find.byType(MarketBreadthBar)).right);
  });

  testWidgets('draws a neutral track when nothing has moved', (tester) async {
    await tester.pumpWidget(
      app(const MarketBreadth(advancing: 0, declining: 0, unchanged: 0)),
    );

    expect(tester.widgetList(find.byType(Expanded)), hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testLayoutMatrix('breadth bar fits', (tester, _) async {
    await tester.pumpWidget(app(breadth));
  });
}
