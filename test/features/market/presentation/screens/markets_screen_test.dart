import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/stock_info.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/market_strings.dart';
import 'package:tickora/features/market/presentation/widgets/market_row.dart';

import '../../../../helpers/fake_market_repository.dart';
import '../../../../helpers/layout_matrix.dart';
import '../markets_test_app.dart';

void main() {
  FakeMarketRepository startMarket() {
    final market = FakeMarketRepository();
    addTearDown(market.dispose);
    return market;
  }

  /// Lets a market change reach the screen: one frame for `MarketCubit` to
  /// emit, one for the selectors listening to it.
  Future<void> deliver(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  /// Every widget built under [symbol]'s row, in tree order.
  List<Widget> rowWidgets(WidgetTester tester, String symbol) => tester
      .widgetList(
        find.descendant(
          of: find.byKey(ValueKey(symbol)),
          matching: find.byWidgetPredicate((_) => true),
        ),
      )
      .toList();

  testWidgets('lists every stock with its symbol, company and price', (
    tester,
  ) async {
    await pumpMarketsScreen(tester, startMarket());

    expect(find.text(AppStrings.simulatedMarket), findsOneWidget);
    expect(find.byType(MarketRow), findsNWidgets(StockCatalog.all.length));
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('Reliance Industries'), findsOneWidget);
    expect(find.text('₹1,434.60'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('AXISBANK'), 100);
    expect(find.text('Axis Bank'), findsOneWidget);
  });

  testWidgets('a tick for one symbol rebuilds only that row', (tester) async {
    final market = startMarket();
    await pumpMarketsScreen(tester, market);
    final visible = ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK'];
    final before = {for (final s in visible) s: rowWidgets(tester, s)};

    market.setPrice('TCS', const Money(383940));
    await deliver(tester);

    for (final symbol in visible) {
      final after = rowWidgets(tester, symbol);
      expect(after.length, before[symbol]!.length);
      final rebuilt = [
        for (var i = 0; i < after.length; i++)
          if (!identical(after[i], before[symbol]![i])) after[i],
      ];
      if (symbol == 'TCS') {
        expect(rebuilt, isNotEmpty, reason: 'the ticked row updates');
        // The row shell itself is not rebuilt, only its price cells.
        expect(
          identical(after.first, before[symbol]!.first),
          isTrue,
          reason: 'MarketRow keeps its widget',
        );
      } else {
        expect(rebuilt, isEmpty, reason: '$symbol must not rebuild');
      }
    }
    expect(find.text('₹3,839.40'), findsOneWidget);
  });

  testWidgets('the breadth bar follows the session direction of stocks', (
    tester,
  ) async {
    final market = startMarket();
    await pumpMarketsScreen(tester, market);
    expect(
      find.bySemanticsLabel(
        MarketStrings.breadth(advancing: 0, declining: 0, unchanged: 10),
      ),
      findsOneWidget,
    );

    market
      ..setPrice('TCS', const Money(383940))
      ..setPrice('INFY', const Money(172770));
    await deliver(tester);

    expect(
      find.bySemanticsLabel(
        MarketStrings.breadth(advancing: 1, declining: 1, unchanged: 8),
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapping a row opens the ticket for that symbol', (tester) async {
    await pumpMarketsScreen(tester, startMarket());

    await tester.tap(find.text('INFY'));
    await tester.pumpAndSettle();

    expect(find.text('ticket INFY'), findsOneWidget);
  });

  testWidgets('rows keep updating after the list is scrolled', (tester) async {
    final market = startMarket();
    await pumpMarketsScreen(tester, market);
    await tester.scrollUntilVisible(find.text('AXISBANK'), 100);

    market.setPrice('AXISBANK', const Money(112690));
    await deliver(tester);
    expect(find.text('₹1,126.90'), findsOneWidget);

    market.setPrice('AXISBANK', const Money(112680));
    await deliver(tester);
    expect(find.text('₹1,126.80'), findsOneWidget);
    expect(find.text('₹1,126.90'), findsNothing);
  });

  testWidgets('coming back to Markets shows the price that ticked while away', (
    tester,
  ) async {
    final market = startMarket();
    final router = await pumpMarketsScreen(tester, market);
    expect(find.text('₹3,839.35'), findsOneWidget);

    // `go` replaces the page, so Markets is disposed while away and rebuilt.
    router.go(AppRoutes.tradeFor('TCS'));
    await tester.pumpAndSettle();
    expect(find.byType(MarketRow), findsNothing);
    market.setPrice('TCS', const Money(384000));
    await deliver(tester);

    router.go(AppRoutes.markets);
    await tester.pumpAndSettle();

    expect(find.text('₹3,840.00'), findsOneWidget);
    expect(find.text('₹3,839.35'), findsNothing);
  });

  testWidgets('a paused feed shows a notice that resumes it', (tester) async {
    final market = startMarket();
    await pumpMarketsScreen(tester, market);
    expect(find.text(MarketStrings.feedPausedTitle), findsNothing);

    market.pause();
    await deliver(tester);
    expect(find.text(MarketStrings.feedPausedTitle), findsOneWidget);

    await tester.tap(find.text(MarketStrings.resumeFeed));
    await deliver(tester);

    expect(market.snapshot.status, FeedStatus.live);
    expect(find.text(MarketStrings.feedPausedTitle), findsNothing);
  });

  testWidgets('shows a loader before the list is decided', (tester) async {
    await pumpMarketsScreen(tester, startMarket(), load: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(MarketRow), findsNothing);
  });

  testWidgets('shows an empty state when no stocks are listed', (tester) async {
    await pumpMarketsScreen(tester, startMarket(), stocks: const []);

    expect(find.text(MarketStrings.emptyTitle), findsOneWidget);
    expect(find.text(AppStrings.retry), findsOneWidget);
  });

  testWidgets('shows an error with a retry when a stock has no price', (
    tester,
  ) async {
    const unknown = StockInfo(
      symbol: 'UNKNOWN',
      companyName: 'Unknown',
      seedPrice: Money(100),
    );
    await pumpMarketsScreen(tester, startMarket(), stocks: const [unknown]);

    expect(find.text(MarketStrings.errorTitle), findsOneWidget);
    expect(find.text(AppStrings.retry), findsOneWidget);
  });

  testLayoutMatrix('Markets screen lays out', (tester, layout) async {
    final market = startMarket()
      ..setPrice('TCS', const Money(383940))
      ..setPrice('INFY', const Money(172770))
      ..pause();

    await pumpMarketsScreen(tester, market);
    await tester.pumpAndSettle();

    expect(find.text(MarketStrings.feedPausedTitle), findsOneWidget);
    await tester.scrollUntilVisible(find.text('AXISBANK'), 200);
  });
}
