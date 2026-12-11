import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_breakpoints.dart';
import 'package:tickora/features/home/presentation/screens/home_screen.dart';
import 'package:tickora/features/home/presentation/widgets/recent_activity_section.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';

import '../../../../helpers/layout_matrix.dart';
import '../../../portfolio/fakes/order_builder.dart';
import '../../helpers/home_test_app.dart';

/// Root rule 15 for the Home tab: every window size, text scale and
/// brightness, for a first-time user, a returning user with wide figures,
/// and a section in error.
void main() {
  // Large positions so every figure is as wide as it realistically gets.
  final allTenHeld = <Holding>[
    for (final stock in StockCatalog.all)
      Holding(
        symbol: stock.symbol,
        quantity: 9999,
        costBasis: stock.seedPrice.times(9999),
      ),
  ];
  final orders = [
    for (var i = 0; i < 5; i++)
      buildOrder(
        id: 'o$i',
        symbol: StockCatalog.all[i].symbol,
        side: i.isEven ? OrderSide.sell : OrderSide.buy,
        quantity: 9999,
        realizedPnlPaise: -123456789,
      ),
  ];
  final everything = Watchlist(
    id: 'all',
    name: 'A watchlist with a long name',
    symbols: [for (final stock in StockCatalog.all) stock.symbol],
  );

  void expectFourTabNavigation(LayoutCase layout) {
    final compact =
        AppBreakpoints.classOf(layout.size.width) == WindowClass.compact;
    expect(find.byType(NavigationBar), compact ? findsOneWidget : findsNothing);
    expect(
      find.byType(NavigationRail),
      compact ? findsNothing : findsOneWidget,
    );
    for (final label in const [
      AppStrings.navHome,
      AppStrings.navWatchlist,
      AppStrings.navMarkets,
      AppStrings.navPortfolio,
    ]) {
      expect(find.text(label), findsWidgets);
    }
  }

  /// Scrolls Home's own list (not the navigation rail) to its last section,
  /// laying out every section on the way.
  Future<void> scrollToEnd(WidgetTester tester) => tester.scrollUntilVisible(
    find.byType(RecentActivitySection),
    200,
    scrollable: find
        .descendant(
          of: find.byType(HomeScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );

  testLayoutMatrix('first-time home lays out', (tester, layout) async {
    await HomeTestApp(watchlists: [everything]).pump(tester, sizeWindow: false);

    expect(find.text(HomeStrings.welcomeTitle), findsOneWidget);
    expectFourTabNavigation(layout);
    await scrollToEnd(tester);
    expect(find.text(HomeStrings.noOrders), findsOneWidget);
  });

  testLayoutMatrix('returning home with data lays out', (tester, layout) async {
    final app = HomeTestApp(
      holdings: allTenHeld,
      orders: orders,
      watchlists: [everything],
      balance: const Money(99999999999),
    );
    await app.pump(tester, sizeWindow: false);
    app.market
      ..setPrice('TCS', const Money(1))
      ..pause();
    await tester.pumpAndSettle();

    expectFourTabNavigation(layout);
    await scrollToEnd(tester);
    expect(find.byKey(const ValueKey('o0')), findsOneWidget);
  });

  testLayoutMatrix('home with a section in error lays out', (
    tester,
    layout,
  ) async {
    final app = HomeTestApp(orders: orders, watchlists: [everything]);
    app.holdingsRepository.fail(StorageFailure(Exception('locked')));
    await app.pump(tester, sizeWindow: false);

    expect(find.text(HomeStrings.accountErrorTitle), findsOneWidget);
    expectFourTabNavigation(layout);
    await scrollToEnd(tester);
  });

  testWidgets('the four-tab bottom bar fits at 320 dp with 2x text on Home', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await HomeTestApp().pump(tester, sizeWindow: false);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });
}
