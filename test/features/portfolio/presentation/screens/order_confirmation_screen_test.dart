import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_result_mark.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/rejection_reason.dart';

import '../../fakes/order_builder.dart';
import '../portfolio_harness.dart';

void main() {
  final sell = buildOrder(
    id: 'sell-1',
    symbol: 'INFY',
    side: OrderSide.sell,
    quantity: 3,
    pricePaise: 24575,
    realizedPnlPaise: 1275,
  );
  final buy = buildOrder(id: 'buy-1', quantity: 2);
  final rejected = buildRejected(id: 'rej-1');

  PortfolioHarness harnessWithOrders() {
    final harness = PortfolioHarness(
      orders: [sell, buy],
      holdings: const [
        Holding(symbol: 'TCS', quantity: 3, costBasis: Money(1151805)),
      ],
      balance: const Money(9926275),
    );
    harness.historyRepository.rejected = [rejected];
    return harness;
  }

  Future<PortfolioHarness> open(
    WidgetTester tester,
    String orderId, {
    bool placed = true,
  }) async {
    final harness = harnessWithOrders();
    await harness.pump(
      tester,
      AppRoutes.confirmationFor(orderId, placed: placed),
    );
    return harness;
  }

  group('right after an executed order', () {
    testWidgets('a buy says what happened, the amount and what you own now', (
      tester,
    ) async {
      await open(tester, 'buy-1');

      expect(find.byType(OrderResultMark), findsOneWidget);
      expect(find.text(PortfolioStrings.orderExecuted), findsOneWidget);
      expect(
        find.text(PortfolioStrings.boughtSentence(2, 'TCS')),
        findsOneWidget,
      );
      expect(find.text(MoneyFormat.rupees(buy.value)), findsOneWidget);
      expect(find.text(PortfolioStrings.paidFromFunds), findsOneWidget);
      expect(find.text(PortfolioStrings.sharesOwnedNow('TCS')), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(
        find.text(MoneyFormat.rupees(const Money(9926275))),
        findsOneWidget,
      );
      expect(find.text(PortfolioStrings.realisedPnlLong), findsNothing);
    });

    testWidgets('a sell shows the money added and the realised P&L', (
      tester,
    ) async {
      await open(tester, 'sell-1');

      expect(
        find.text(PortfolioStrings.soldSentence(3, 'INFY')),
        findsOneWidget,
      );
      expect(find.text(PortfolioStrings.addedToFunds), findsOneWidget);
      expect(find.text(PortfolioStrings.realisedPnlLong), findsOneWidget);
      expect(find.textContaining('+₹12.75'), findsOneWidget);
      // Shares of INFY held now: none.
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('the mark draws in, and is still when motion is reduced', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      await open(tester, 'buy-1');

      final scale = tester
          .widgetList<ScaleTransition>(
            find.descendant(
              of: find.byType(OrderResultMark),
              matching: find.byType(ScaleTransition),
            ),
          )
          .first;
      expect(scale.scale.value, 1);
    });

    testWidgets('Done returns to the screen the order came from', (
      tester,
    ) async {
      final harness = harnessWithOrders();
      await harness.pump(tester, AppRoutes.portfolioOrders);
      unawaited(
        harness.router.push(AppRoutes.confirmationFor('buy-1', placed: true)),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(PortfolioStrings.done));
      await tester.tap(find.text(PortfolioStrings.done));
      await tester.pumpAndSettle();

      expect(harness.location, AppRoutes.portfolioOrders);
    });

    testWidgets('Done with nothing underneath goes Home', (tester) async {
      final harness = await open(tester, 'buy-1');

      await tester.ensureVisible(find.text(PortfolioStrings.done));
      await tester.tap(find.text(PortfolioStrings.done));
      await tester.pumpAndSettle();

      expect(harness.location, AppRoutes.home);
    });
  });

  group('right after a rejected order', () {
    testWidgets('says it was not placed, why, and that nothing changed', (
      tester,
    ) async {
      await open(tester, 'rej-1');

      expect(find.text(PortfolioStrings.orderNotPlaced), findsOneWidget);
      expect(
        find.text(PortfolioStrings.triedBuySentence(30, 'TCS')),
        findsOneWidget,
      );
      expect(
        find.text(
          PortfolioStrings.notEnoughFundsReason(
            needed: MoneyFormat.rupees(const Money(11580300)),
            available: MoneyFormat.rupees(const Money(9471395)),
            shortfall: MoneyFormat.rupees(const Money(2108905)),
          ),
        ),
        findsOneWidget,
      );
      expect(find.text(PortfolioStrings.nothingChanged), findsOneWidget);
      expect(find.text(PortfolioStrings.changeOrder), findsOneWidget);
      expect(find.text(PortfolioStrings.orderExecuted), findsNothing);
    });

    testWidgets('a sell with no shares explains there was nothing to sell', (
      tester,
    ) async {
      final harness = harnessWithOrders();
      harness.historyRepository.rejected = [
        buildRejected(
          id: 'rej-2',
          side: OrderSide.sell,
          quantity: 1,
          reason: const NotEnoughShares(held: 0),
        ),
      ];
      await harness.pump(
        tester,
        AppRoutes.confirmationFor('rej-2', placed: true),
      );

      expect(find.text(PortfolioStrings.noSharesReason('TCS')), findsOneWidget);
    });

    testWidgets('Change order returns to the ticket; Done closes both', (
      tester,
    ) async {
      final harness = harnessWithOrders();
      await harness.pump(tester, AppRoutes.portfolio);
      unawaited(harness.router.push(AppRoutes.tradeFor('TCS')));
      await tester.pumpAndSettle();
      unawaited(
        harness.router.push(AppRoutes.confirmationFor('rej-1', placed: true)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(PortfolioStrings.changeOrder));
      await tester.pumpAndSettle();
      expect(harness.location, AppRoutes.tradeFor('TCS'));

      unawaited(
        harness.router.push(AppRoutes.confirmationFor('rej-1', placed: true)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(PortfolioStrings.done));
      await tester.tap(find.text(PortfolioStrings.done));
      await tester.pumpAndSettle();
      expect(harness.location, AppRoutes.portfolio);
    });
  });

  group('opened later from the history', () {
    testWidgets('is "Order details" without the just-placed headline', (
      tester,
    ) async {
      await open(tester, 'buy-1', placed: false);

      expect(find.text(PortfolioStrings.orderDetailsTitle), findsOneWidget);
      expect(find.byType(OrderResultMark), findsNothing);
      expect(find.text(PortfolioStrings.orderExecuted), findsNothing);
      expect(
        find.text(PortfolioStrings.boughtSentence(2, 'TCS')),
        findsOneWidget,
      );
      expect(find.text(PortfolioStrings.done), findsNothing);
    });

    final destinations = {
      PortfolioStrings.viewHoldings: AppRoutes.portfolio,
      PortfolioStrings.viewOrders: AppRoutes.portfolioOrders,
    };
    for (final MapEntry(key: label, value: route) in destinations.entries) {
      testWidgets('"$label" goes to $route', (tester) async {
        final harness = await open(tester, 'buy-1', placed: false);

        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();

        expect(harness.location, route);
      });
    }

    testWidgets('a rejected attempt shows its reason with no actions to '
        'resubmit', (tester) async {
      await open(tester, 'rej-1', placed: false);

      expect(find.text(PortfolioStrings.orderDetailsTitle), findsOneWidget);
      expect(find.text(PortfolioStrings.nothingChanged), findsOneWidget);
      expect(find.text(PortfolioStrings.changeOrder), findsNothing);
    });
  });

  testWidgets('an unknown id shows not found with a way back', (tester) async {
    final harness = await open(tester, 'missing', placed: false);

    expect(find.text(PortfolioStrings.orderNotFoundTitle), findsOneWidget);
    await tester.ensureVisible(find.text(PortfolioStrings.backToMarkets));
    await tester.tap(find.text(PortfolioStrings.backToMarkets));
    await tester.pumpAndSettle();

    expect(harness.location, AppRoutes.markets);
  });

  testWidgets('a storage failure offers a retry', (tester) async {
    final harness = PortfolioHarness(orders: [buy]);
    harness.historyRepository.lookupFailure = const StorageFailure('disk');
    await harness.pump(tester, AppRoutes.confirmationFor('buy-1'));
    expect(find.text(PortfolioStrings.orderErrorTitle), findsOneWidget);

    harness.historyRepository.lookupFailure = null;
    await tester.tap(find.text(AppStrings.retry));
    await tester.pumpAndSettle();

    expect(
      find.text(PortfolioStrings.boughtSentence(2, 'TCS')),
      findsOneWidget,
    );
  });
}
