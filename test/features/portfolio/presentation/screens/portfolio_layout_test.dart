import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_breakpoints.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/presentation/widgets/holding_row.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

import '../../../../helpers/layout_matrix.dart';
import '../../fakes/order_builder.dart';
import '../portfolio_harness.dart';

/// Root rule 15 for the Portfolio tab and the confirmation screen: every
/// window size, text scale and brightness, with wide (crore-scale) figures.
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
  final orders = <TradeOrder>[
    for (var i = 0; i < 12; i++)
      buildOrder(
        id: 'o$i',
        symbol: StockCatalog.all[i % StockCatalog.all.length].symbol,
        side: i.isEven ? OrderSide.sell : OrderSide.buy,
        quantity: 9999,
        realizedPnlPaise: -123456789,
        // Three orders a day, so the list has several day headings.
        executedAt: DateTime.utc(
          2026,
          12,
          9,
          4,
          30,
        ).subtract(Duration(days: i ~/ 3)),
      ),
  ];

  void expectShellNavigation(WidgetTester tester, LayoutCase layout) {
    final compact =
        AppBreakpoints.classOf(layout.size.width) == WindowClass.compact;
    expect(find.byType(NavigationBar), compact ? findsOneWidget : findsNothing);
    expect(
      find.byType(NavigationRail),
      compact ? findsNothing : findsOneWidget,
    );
  }

  /// Scrolls the screen's own list (not the navigation rail) until [target]
  /// is built, laying out every row on the way.
  Future<void> scrollTo(
    WidgetTester tester,
    Finder target, {
    required Type list,
  }) => tester.scrollUntilVisible(
    target,
    200,
    scrollable: find
        .descendant(of: find.byType(list), matching: find.byType(Scrollable))
        .first,
  );

  testLayoutMatrix('portfolio holdings lay out', (tester, layout) async {
    final harness = PortfolioHarness(holdings: allTenHeld);
    await harness.pump(tester, AppRoutes.portfolio, sizeWindow: false);
    harness.market.setPrice('TCS', const Money(1));
    await tester.pumpAndSettle();

    expectShellNavigation(tester, layout);
    // TCS fell to the bottom of the P&L sort.
    await scrollTo(
      tester,
      find.byKey(const ValueKey('TCS')),
      list: CustomScrollView,
    );
    expect(find.byType(HoldingRow), findsWidgets);
  });

  testLayoutMatrix('empty portfolio lays out', (tester, layout) async {
    final harness = PortfolioHarness();
    await harness.pump(tester, AppRoutes.portfolio, sizeWindow: false);

    expect(find.text(PortfolioStrings.holdingsEmptyTitle), findsOneWidget);
    expectShellNavigation(tester, layout);
  });

  testLayoutMatrix('portfolio orders lay out', (tester, layout) async {
    final harness = PortfolioHarness(orders: orders);
    await harness.pump(tester, AppRoutes.portfolioOrders, sizeWindow: false);

    expectShellNavigation(tester, layout);
    await scrollTo(
      tester,
      find.byKey(const ValueKey('o11')),
      list: CustomScrollView,
    );
  });

  testLayoutMatrix('order success result lays out', (tester, layout) async {
    final harness = PortfolioHarness(orders: orders);
    await harness.pump(
      tester,
      AppRoutes.confirmationFor('o0', placed: true),
      sizeWindow: false,
    );

    expect(
      find.text(PortfolioStrings.soldSentence(9999, 'RELIANCE')),
      findsOneWidget,
    );
    await scrollTo(tester, find.text(PortfolioStrings.done), list: ListView);
  });

  testLayoutMatrix('order rejected result lays out', (tester, layout) async {
    final harness = PortfolioHarness(orders: orders);
    harness.historyRepository.rejected = [buildRejected(id: 'r0')];
    await harness.pump(
      tester,
      AppRoutes.confirmationFor('r0', placed: true),
      sizeWindow: false,
    );

    await scrollTo(
      tester,
      find.text(PortfolioStrings.changeOrder),
      list: ListView,
    );
  });

  testLayoutMatrix('order details lay out', (tester, layout) async {
    final harness = PortfolioHarness(orders: orders);
    await harness.pump(
      tester,
      AppRoutes.confirmationFor('o0'),
      sizeWindow: false,
    );

    await scrollTo(
      tester,
      find.text(PortfolioStrings.viewOrders),
      list: ListView,
    );
  });

  testLayoutMatrix('unknown order lays out', (tester, layout) async {
    final harness = PortfolioHarness();
    await harness.pump(
      tester,
      AppRoutes.confirmationFor('missing'),
      sizeWindow: false,
    );

    expect(find.text(PortfolioStrings.orderNotFoundTitle), findsOneWidget);
  });
}
