import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/market/widgets/live_price_text.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/strings/market_strings.dart';
import 'package:tickora/features/home/presentation/widgets/live_change_percent_text.dart';
import 'package:tickora/features/home/presentation/widgets/market_breadth_section.dart';
import 'package:tickora/features/home/presentation/widgets/watchlist_preview_row.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';

import '../../../portfolio/fakes/order_builder.dart';
import '../../helpers/home_test_app.dart';

void main() {
  const tcsSeed = 383935;
  final core = Watchlist(
    id: 'core',
    name: 'Core',
    symbols: const ['RELIANCE', 'TCS', 'INFY', 'ITC', 'SBIN', 'LT', 'HDFCBANK'],
  );

  /// Lets the tick travel feed → MarketCubit / cubits → widgets, then draws
  /// one frame.
  Future<void> deliverTick(WidgetTester tester) => tester.pump(Duration.zero);

  Finder rowOf(String symbol) => find.byKey(ValueKey(symbol));

  Finder priceTextIn(String symbol) => find.descendant(
    of: find.byWidgetPredicate((w) => w is LivePriceText && w.symbol == symbol),
    matching: find.byType(Text),
  );

  testWidgets('the preview shows the first five stocks of the active list', (
    tester,
  ) async {
    final app = HomeTestApp(watchlists: [core], activeWatchlistId: 'core');
    await app.pump(tester);

    expect([
      for (final row in tester.widgetList<WatchlistPreviewRow>(
        find.byType(WatchlistPreviewRow),
      ))
        row.symbol,
    ], core.symbols.take(5));
    expect(find.text('Core'), findsOneWidget);
    expect(find.text(HomeStrings.showingCount(5, 7)), findsOneWidget);
  });

  testWidgets('only the ticked watchlist-preview row rebuilds', (tester) async {
    final app = HomeTestApp(watchlists: [core]);
    await app.pump(tester);
    final shown = core.symbols.take(5);
    // A widget instance is replaced only when its parent rebuilds, so an
    // identical instance after the tick proves nothing above it rebuilt.
    final rowsBefore = {for (final s in shown) s: tester.widget(rowOf(s))};
    final pricesBefore = {
      for (final s in shown) s: tester.widget(priceTextIn(s)),
    };

    app.market.setPrice('TCS', const Money(tcsSeed + 500));
    await deliverTick(tester);

    for (final symbol in shown) {
      expect(tester.widget(rowOf(symbol)), same(rowsBefore[symbol]));
    }
    expect(tester.widget(priceTextIn('TCS')), isNot(same(pricesBefore['TCS'])));
    for (final symbol in shown.where((s) => s != 'TCS')) {
      expect(tester.widget(priceTextIn(symbol)), same(pricesBefore[symbol]));
    }
    expect(
      tester.widget<Text>(priceTextIn('TCS')).data,
      MoneyFormat.rupees(const Money(tcsSeed + 500)),
    );
  });

  testWidgets('the market pulse follows the feed', (tester) async {
    String shownPulse() => tester
        .widget<Text>(
          find.descendant(
            of: find.byType(LiveBreadthSummary),
            matching: find.byType(Text),
          ),
        )
        .textSpan!
        .toPlainText();
    final app = HomeTestApp();
    await app.pump(tester);
    expect(
      shownPulse(),
      allOf(
        contains(MarketStrings.rising(0)),
        contains(MarketStrings.unchanged(10)),
        contains(MarketStrings.falling(0)),
      ),
    );

    app.market
      ..setPrice('TCS', const Money(tcsSeed + 5))
      ..setPrice('INFY', const Money(172770));
    await deliverTick(tester);

    expect(
      shownPulse(),
      allOf(
        contains(MarketStrings.rising(1)),
        contains(MarketStrings.unchanged(8)),
        contains(MarketStrings.falling(1)),
      ),
    );
  });

  testWidgets('a watchlist-preview row shows its live change in percent', (
    tester,
  ) async {
    final app = HomeTestApp(watchlists: [core]);
    await app.pump(tester);
    Finder changeOf(String symbol) => find.descendant(
      of: rowOf(symbol),
      matching: find.byType(LiveChangePercentText),
    );
    expect(changeOf('TCS'), findsOneWidget);

    // +₹38.40 on ₹3,839.35 is 100.02 bps, rounded to 100.
    app.market.setPrice('TCS', const Money(tcsSeed + 3840));
    await deliverTick(tester);

    expect(
      find.descendant(
        of: changeOf('TCS'),
        matching: find.text('${AppStrings.arrowUp} +1.00%'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the summary updates on a tick of a held stock', (tester) async {
    final app = HomeTestApp(
      holdings: const [
        Holding(symbol: 'TCS', quantity: 2, costBasis: Money(2 * tcsSeed)),
      ],
    );
    await app.pump(tester);

    app.market.setPrice('TCS', const Money(tcsSeed + 500));
    await deliverTick(tester);

    expect(
      find.text(
        MoneyFormat.rupees(const Money(10000000 + 2 * (tcsSeed + 500))),
      ),
      findsOneWidget,
    );
    // Holdings value inside the hero follows the tick too.
    expect(
      find.text(MoneyFormat.rupees(const Money(2 * (tcsSeed + 500)))),
      findsOneWidget,
    );
  });

  testWidgets('a paused feed is noted on price sections and clears itself', (
    tester,
  ) async {
    final app = HomeTestApp(watchlists: [core]);
    await app.pump(tester);
    expect(find.text(HomeStrings.pricesPaused), findsNothing);

    app.market.pause();
    await deliverTick(tester);
    // Summary, breadth and watchlist preview each say so.
    expect(find.text(HomeStrings.pricesPaused), findsNWidgets(3));
    expect(priceTextIn('TCS'), findsOneWidget);

    app.market.resume();
    await deliverTick(tester);
    expect(find.text(HomeStrings.pricesPaused), findsNothing);
  });

  testWidgets('a failing section offers retry while the others stay', (
    tester,
  ) async {
    final app = HomeTestApp(
      watchlists: [core],
      orders: [buildOrder(id: 'o1')],
    );
    app.holdingsRepository.fail(StorageFailure(Exception('locked')));
    await app.pump(tester);

    expect(find.text(HomeStrings.accountErrorTitle), findsOneWidget);
    expect(find.byType(WatchlistPreviewRow), findsNWidgets(5));
    expect(find.byKey(const ValueKey('o1')), findsOneWidget);

    app.holdingsRepository.commit(const []);
    await tester.tap(find.text(AppStrings.retry));
    await tester.pumpAndSettle();

    expect(find.text(HomeStrings.accountErrorTitle), findsNothing);
    expect(find.text(HomeStrings.accountValueLabel), findsOneWidget);
  });

  testWidgets('returning to Home shows a newly chosen active list', (
    tester,
  ) async {
    final banks = Watchlist(
      id: 'banks',
      name: 'Banks',
      symbols: const ['HDFCBANK', 'SBIN'],
    );
    final app = HomeTestApp(
      watchlists: [core, banks],
      activeWatchlistId: 'core',
    );
    await app.pump(tester);

    app.router.go('/watchlist');
    await tester.pumpAndSettle();
    await app.activeStore.writeActiveId('banks');
    app.router.go('/home');
    await tester.pumpAndSettle();

    expect(find.text('Banks'), findsOneWidget);
    expect(find.byType(WatchlistPreviewRow), findsNWidgets(2));
  });
}
