import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/presentation/widgets/holding_row.dart';
import 'package:tickora/features/portfolio/presentation/widgets/holding_row_content.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_row.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_status_pill.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_time_format.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

import '../../../../helpers/fake_clock.dart';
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

bool _isSelected(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(_chip(label)).selected;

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

    testWidgets('sort chips show P&L selected first and follow a tap', (
      tester,
    ) async {
      final harness = PortfolioHarness(holdings: _threeHoldings);
      await harness.pump(tester, AppRoutes.portfolio);
      expect(_isSelected(tester, PortfolioStrings.sortPnl), isTrue);
      expect(_isSelected(tester, PortfolioStrings.sortSymbol), isFalse);

      await tester.tap(_chip(PortfolioStrings.sortSymbol));
      await tester.pumpAndSettle();

      expect(_isSelected(tester, PortfolioStrings.sortSymbol), isTrue);
      expect(_isSelected(tester, PortfolioStrings.sortPnl), isFalse);
      expect(_topOf(tester, 'INFY'), lessThan(_topOf(tester, 'ITC')));
      expect(_topOf(tester, 'ITC'), lessThan(_topOf(tester, 'TCS')));
    });

    testWidgets('the unrealised P&L tip and the simulated note follow', (
      tester,
    ) async {
      final harness = PortfolioHarness(holdings: _threeHoldings);
      await harness.pump(tester, AppRoutes.portfolio);

      expect(find.text(PortfolioStrings.unrealisedPnlTipTitle), findsOneWidget);
      expect(find.text(PortfolioStrings.simulatedAccountNote), findsOneWidget);
      expect(
        _topOf(tester, 'TCS'),
        lessThan(
          tester
              .getTopLeft(find.text(PortfolioStrings.unrealisedPnlTipTitle))
              .dy,
        ),
      );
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

    testWidgets('groups orders under Today, Yesterday and a date', (
      tester,
    ) async {
      final clock = FakeClock(DateTime(2026, 12, 9, 15).toUtc());
      DateTime daysAgo(int days) => DateTime(2026, 12, 9 - days, 11).toUtc();
      final harness = PortfolioHarness(
        clock: clock,
        orders: [
          buildOrder(id: 'today', executedAt: daysAgo(0)),
          buildOrder(id: 'yesterday', executedAt: daysAgo(1)),
          buildOrder(id: 'older', executedAt: daysAgo(2)),
        ],
      );
      await harness.pump(tester, AppRoutes.portfolioOrders);

      final olderHeading = formatOrderDay(DateTime(2026, 12, 7));
      double topOf(Finder finder) => tester.getTopLeft(finder).dy;
      final headings = [
        find.text(PortfolioStrings.today),
        find.byKey(const ValueKey('today')),
        find.text(PortfolioStrings.yesterday),
        find.byKey(const ValueKey('yesterday')),
        find.text(olderHeading),
        find.byKey(const ValueKey('older')),
      ];
      for (var i = 1; i < headings.length; i++) {
        expect(topOf(headings[i - 1]), lessThan(topOf(headings[i])));
      }
      expect(olderHeading, '07 Dec 2026');
    });

    testWidgets('each order card shows side, status, total and the time', (
      tester,
    ) async {
      final harness = PortfolioHarness(
        orders: [buildOrder(id: 'o1', quantity: 2)],
      );
      await harness.pump(tester, AppRoutes.portfolioOrders);
      final card = find.byKey(const ValueKey('o1'));
      Finder inCard(String text) =>
          find.descendant(of: card, matching: find.text(text));

      expect(inCard(PortfolioStrings.sideBuy), findsOneWidget);
      expect(inCard(PortfolioStrings.statusExecuted), findsOneWidget);
      expect(inCard(PortfolioStrings.shareCount(2)), findsOneWidget);
      expect(inCard(MoneyFormat.rupees(const Money(767870))), findsOneWidget);
      expect(
        inCard(formatOrderClockTime(DateTime.utc(2026, 12, 9, 4, 30))),
        findsOneWidget,
      );
      expect(find.text(PortfolioStrings.ordersIntro), findsOneWidget);
      expect(find.text(PortfolioStrings.ordersFooterNote), findsOneWidget);
    });

    testWidgets('the Executed pill is accent green with a tick', (
      tester,
    ) async {
      final harness = PortfolioHarness(orders: [buildOrder(id: 'o1')]);
      await harness.pump(tester, AppRoutes.portfolioOrders);
      final trading = Theme.of(tester.element(find.byKey(const ValueKey('o1'))))
          .extension<TradingTheme>()!;

      final pill = find.byType(OrderStatusPill);
      final label = tester.widget<Text>(
        find.descendant(
          of: pill,
          matching: find.text(PortfolioStrings.statusExecuted),
        ),
      );
      expect(label.style?.color, trading.accent);
      expect(
        find.descendant(
          of: pill,
          matching: find.byIcon(Icons.check_circle_outline),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a rejected attempt shows Rejected, the shares and why, and '
        'follows the side filter', (tester) async {
      final harness = PortfolioHarness(orders: [buildOrder(id: 'o1')]);
      harness.historyRepository.rejected = [
        buildRejected(id: 'r1', side: OrderSide.sell, quantity: 5),
      ];
      await harness.pump(tester, AppRoutes.portfolioOrders);
      final card = find.byKey(const ValueKey('r1'));
      Finder inCard(String text) =>
          find.descendant(of: card, matching: find.text(text));

      expect(inCard(PortfolioStrings.statusRejected), findsOneWidget);
      expect(inCard(PortfolioStrings.shareCount(5)), findsOneWidget);
      expect(inCard(PortfolioStrings.notEnoughFundsShort), findsOneWidget);

      await tester.tap(_chip(PortfolioStrings.filterBuy));
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      expect(find.byKey(const ValueKey('o1')), findsOneWidget);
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
        find.text(PortfolioStrings.boughtSentence(1, 'TCS')),
        findsOneWidget,
      );
    });
  });
}
