import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/presentation/widgets/holding_row.dart';
import 'package:tickora/features/portfolio/presentation/widgets/holding_row_content.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_row.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

import '../../fakes/order_builder.dart';
import '../portfolio_harness.dart';

// Seed prices from StockCatalog: bought at seed, P&L starts at zero.
const _infySeed = 172775;
const _itcSeed = 45535;
const _tcsSeed = 383935;

Holding _atSeed(String symbol, int seedPaise, {int quantity = 1}) => Holding(
  symbol: symbol,
  quantity: quantity,
  costBasis: Money(seedPaise * quantity),
);

final List<Holding> _threeHoldings = [
  _atSeed('INFY', _infySeed),
  _atSeed('ITC', _itcSeed),
  _atSeed('TCS', _tcsSeed),
];

HoldingRowContent _contentOf(WidgetTester tester, String symbol) =>
    tester.widget<HoldingRowContent>(
      find.descendant(
        of: find.byKey(ValueKey(symbol)),
        matching: find.byType(HoldingRowContent),
      ),
    );

Finder _chip(String label) => find.widgetWithText(ChoiceChip, label);

double _topOf(WidgetTester tester, String symbol) =>
    tester.getTopLeft(find.byKey(ValueKey(symbol))).dy;

void main() {
  group('holdings', () {
    testWidgets('only the ticked row rebuilds; the list does not', (
      tester,
    ) async {
      final harness = PortfolioHarness(holdings: _threeHoldings);
      await harness.pump(tester, AppRoutes.portfolio);
      final rowsBefore = {
        for (final symbol in ['INFY', 'ITC', 'TCS'])
          symbol: tester.widget<HoldingRow>(find.byKey(ValueKey(symbol))),
      };
      final contentBefore = {
        for (final symbol in ['INFY', 'ITC', 'TCS'])
          symbol: _contentOf(tester, symbol),
      };

      // TCS falls but stays last, so the order does not change.
      harness.market.setPrice('TCS', const Money(_tcsSeed - 500));
      await tester.pumpAndSettle();

      for (final symbol in ['INFY', 'ITC', 'TCS']) {
        expect(
          tester.widget<HoldingRow>(find.byKey(ValueKey(symbol))),
          same(rowsBefore[symbol]),
          reason: 'the list rebuilt $symbol',
        );
      }
      expect(_contentOf(tester, 'TCS'), isNot(same(contentBefore['TCS'])));
      expect(_contentOf(tester, 'TCS').holding.pnl, const Money(-500));
      expect(_contentOf(tester, 'INFY'), same(contentBefore['INFY']));
      expect(_contentOf(tester, 'ITC'), same(contentBefore['ITC']));
    });

    testWidgets('P&L shows a sign and an arrow, not colour alone', (
      tester,
    ) async {
      final harness = PortfolioHarness(holdings: _threeHoldings);
      await harness.pump(tester, AppRoutes.portfolio);

      harness.market.setPrice('TCS', const Money(_tcsSeed - 500));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('${AppStrings.arrowDown} −₹5.00'),
        findsWidgets,
      );
    });

    testWidgets('the summary follows ticks and equals the rows', (
      tester,
    ) async {
      final harness = PortfolioHarness(holdings: _threeHoldings);
      await harness.pump(tester, AppRoutes.portfolio);
      const invested = Money(_infySeed + _itcSeed + _tcsSeed);
      // Invested and current value are equal at the seed price.
      expect(find.text(MoneyFormat.rupees(invested)), findsNWidgets(2));

      harness.market.setPrice('INFY', const Money(_infySeed + 1000));
      await tester.pumpAndSettle();

      expect(
        find.text(MoneyFormat.rupees(invested + const Money(1000))),
        findsOneWidget,
      );
      expect(find.textContaining('+₹10.00'), findsNWidgets(2));
    });

    testWidgets('a row that crosses zero moves up the P&L sort', (
      tester,
    ) async {
      final harness = PortfolioHarness(holdings: _threeHoldings);
      await harness.pump(tester, AppRoutes.portfolio);
      expect(_topOf(tester, 'TCS'), greaterThan(_topOf(tester, 'INFY')));

      harness.market.setPrice('TCS', const Money(_tcsSeed + 5));
      await tester.pumpAndSettle();

      expect(_topOf(tester, 'TCS'), lessThan(_topOf(tester, 'INFY')));
    });

    testWidgets('sorting by current value reorders the rows', (tester) async {
      final harness = PortfolioHarness(holdings: _threeHoldings);
      await harness.pump(tester, AppRoutes.portfolio);

      await tester.tap(_chip(PortfolioStrings.sortCurrentValue));
      await tester.pumpAndSettle();

      expect(_topOf(tester, 'TCS'), lessThan(_topOf(tester, 'INFY')));
      expect(_topOf(tester, 'INFY'), lessThan(_topOf(tester, 'ITC')));
    });

    testWidgets('selling a holding to zero removes its row', (tester) async {
      final harness = PortfolioHarness(holdings: _threeHoldings);
      await harness.pump(tester, AppRoutes.portfolio);

      harness.holdingsRepository.commit(_threeHoldings.take(2).toList());
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('TCS')), findsNothing);
      expect(find.byKey(const ValueKey('INFY')), findsOneWidget);
    });

    testWidgets('tapping a row opens the ticket on the Sell side', (
      tester,
    ) async {
      final harness = PortfolioHarness(holdings: _threeHoldings);
      await harness.pump(tester, AppRoutes.portfolio);

      await tester.tap(find.byKey(const ValueKey('ITC')));
      await tester.pumpAndSettle();

      expect(harness.location, AppRoutes.tradeFor('ITC', sell: true));
    });

    testWidgets('no holdings shows the empty state with a way to markets', (
      tester,
    ) async {
      final harness = PortfolioHarness();
      await harness.pump(tester, AppRoutes.portfolio);
      expect(find.text(PortfolioStrings.holdingsEmptyTitle), findsOneWidget);

      await tester.tap(find.text(PortfolioStrings.browseMarkets).first);
      await tester.pumpAndSettle();

      expect(harness.location, AppRoutes.markets);
    });

    testWidgets('a ledger failure shows an error that can be retried', (
      tester,
    ) async {
      final harness = PortfolioHarness(holdings: _threeHoldings);
      harness.holdingsRepository.fail(const StorageFailure('disk'));
      await harness.pump(tester, AppRoutes.portfolio);
      expect(find.text(PortfolioStrings.holdingsErrorTitle), findsOneWidget);

      harness.holdingsRepository.commit(_threeHoldings);
      await tester.tap(find.text(AppStrings.retry));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('TCS')), findsOneWidget);
    });
  });

  group('orders', () {
    final orders = [
      buildOrder(
        id: 'o2',
        symbol: 'INFY',
        side: OrderSide.sell,
        realizedPnlPaise: -1250,
      ),
      buildOrder(id: 'o1'),
    ];

    testWidgets('the segment switch changes the route and keeps state', (
      tester,
    ) async {
      final harness = PortfolioHarness(
        holdings: _threeHoldings,
        orders: orders,
      );
      await harness.pump(tester, AppRoutes.portfolio);

      await tester.tap(find.text(PortfolioStrings.ordersSegment));
      await tester.pumpAndSettle();
      expect(harness.location, AppRoutes.portfolioOrders);
      expect(find.byType(OrderRow), findsNWidgets(2));

      await tester.tap(_chip(PortfolioStrings.filterSell));
      await tester.pumpAndSettle();
      await tester.tap(find.text(PortfolioStrings.holdingsSegment));
      await tester.pumpAndSettle();
      expect(harness.location, AppRoutes.portfolio);
      await tester.tap(find.text(PortfolioStrings.ordersSegment));
      await tester.pumpAndSettle();

      expect(find.byType(OrderRow), findsOneWidget);
    });

    testWidgets('lists orders newest first and filters by side', (
      tester,
    ) async {
      final harness = PortfolioHarness(orders: orders);
      await harness.pump(tester, AppRoutes.portfolioOrders);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('o2'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const ValueKey('o1'))).dy),
      );
      expect(find.textContaining('−₹12.50'), findsOneWidget);

      await tester.tap(_chip(PortfolioStrings.filterBuy));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('o1')), findsOneWidget);
      expect(find.byKey(const ValueKey('o2')), findsNothing);

      await tester.tap(_chip(PortfolioStrings.filterSell));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('o2')), findsOneWidget);
      expect(find.byKey(const ValueKey('o1')), findsNothing);
    });

    testWidgets('a filter with no match says so', (tester) async {
      final harness = PortfolioHarness(orders: [buildOrder(id: 'o1')]);
      await harness.pump(tester, AppRoutes.portfolioOrders);

      await tester.tap(_chip(PortfolioStrings.filterSell));
      await tester.pumpAndSettle();

      expect(find.text(PortfolioStrings.noSellOrders), findsOneWidget);
    });

    testWidgets('no orders shows the empty state', (tester) async {
      final harness = PortfolioHarness();
      await harness.pump(tester, AppRoutes.portfolioOrders);

      expect(find.text(PortfolioStrings.ordersEmptyTitle), findsOneWidget);
    });

    testWidgets('tapping an order opens its confirmation', (tester) async {
      final harness = PortfolioHarness(orders: orders);
      await harness.pump(tester, AppRoutes.portfolioOrders);

      await tester.tap(find.byKey(const ValueKey('o1')));
      await tester.pumpAndSettle();

      expect(harness.location, AppRoutes.confirmationFor('o1'));
      expect(
        find.text(PortfolioStrings.boughtHeadline(1, 'TCS')),
        findsOneWidget,
      );
    });
  });
}
