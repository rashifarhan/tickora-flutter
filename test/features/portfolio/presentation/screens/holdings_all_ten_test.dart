import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/presentation/widgets/holding_row_content.dart';

import '../portfolio_harness.dart';

/// One share of every stock, bought at its seed price, so P&L starts at zero.
final List<Holding> _allTenAtSeed = [
  for (final stock in StockCatalog.all)
    Holding(symbol: stock.symbol, quantity: 1, costBasis: stock.seedPrice),
];

Money _pnlOf(WidgetTester tester, String symbol) => tester
    .widget<HoldingRowContent>(
      find.descendant(
        of: find.byKey(ValueKey(symbol)),
        matching: find.byType(HoldingRowContent),
      ),
    )
    .holding
    .pnl;

Future<void> _scrollTo(WidgetTester tester, String symbol) =>
    tester.scrollUntilVisible(
      find.byKey(ValueKey(symbol)),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );

void main() {
  testWidgets('with all 10 stocks held, every row follows ticks while '
      'scrolling', (tester) async {
    final harness = PortfolioHarness(holdings: _allTenAtSeed);
    await harness.pump(tester, AppRoutes.portfolio);
    // Equal P&L everywhere, so the symbol tie-break decides the order.
    final symbols = [for (final s in StockCatalog.all) s.symbol]..sort();

    for (var step = 1; step <= 3; step++) {
      for (final stock in StockCatalog.all) {
        harness.market.setPrice(
          stock.symbol,
          stock.seedPrice + Money(5 * step),
        );
      }
      await tester.pumpAndSettle();

      for (final symbol in step.isOdd ? symbols : symbols.reversed) {
        await _scrollTo(tester, symbol);
        expect(_pnlOf(tester, symbol), Money(5 * step), reason: symbol);
      }
    }

    // A tick that arrives while scrolled to the end reaches the visible row.
    final last = symbols.last;
    await _scrollTo(tester, last);
    final seed = StockCatalog.all.firstWhere((s) => s.symbol == last).seedPrice;
    harness.market.setPrice(last, seed + const Money(100));
    await tester.pumpAndSettle();

    expect(_pnlOf(tester, last), const Money(100));
    expect(tester.takeException(), isNull);
  });
}
