import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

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

  Future<PortfolioHarness> openConfirmation(
    WidgetTester tester,
    String orderId,
  ) async {
    final harness = PortfolioHarness(
      orders: [sell, buy],
      balance: const Money(9926275),
    );
    await harness.pump(tester, AppRoutes.confirmationFor(orderId));
    return harness;
  }

  testWidgets('shows what a sell did, read from the ledger by id', (
    tester,
  ) async {
    await openConfirmation(tester, 'sell-1');

    expect(find.text(PortfolioStrings.soldHeadline(3, 'INFY')), findsOneWidget);
    expect(find.text(PortfolioStrings.sideSell), findsOneWidget);
    expect(find.text(PortfolioStrings.shareCount(3)), findsOneWidget);
    expect(find.text(MoneyFormat.rupees(const Money(24575))), findsOneWidget);
    // Order value and amount credited.
    expect(find.text(MoneyFormat.rupees(const Money(73725))), findsNWidgets(2));
    expect(find.text(PortfolioStrings.amountCredited), findsOneWidget);
    expect(find.text(PortfolioStrings.sharesRemoved), findsOneWidget);
    expect(find.text(PortfolioStrings.signedShares(-3)), findsOneWidget);
    expect(find.textContaining('+₹12.75'), findsOneWidget);
    expect(find.text(PortfolioStrings.virtualFundsNow), findsOneWidget);
    expect(find.text(MoneyFormat.rupees(const Money(9926275))), findsOneWidget);
  });

  testWidgets('a buy shows the amount debited and shares added, no P&L', (
    tester,
  ) async {
    await openConfirmation(tester, 'buy-1');

    expect(
      find.text(PortfolioStrings.boughtHeadline(2, 'TCS')),
      findsOneWidget,
    );
    expect(find.text(PortfolioStrings.amountDebited), findsOneWidget);
    expect(find.text(PortfolioStrings.signedShares(2)), findsOneWidget);
    expect(find.text(PortfolioStrings.realisedPnlLong), findsNothing);
  });

  testWidgets('offers no Back to the ticket', (tester) async {
    await openConfirmation(tester, 'buy-1');

    expect(find.byType(BackButton), findsNothing);
  });

  final destinations = {
    PortfolioStrings.viewHoldings: AppRoutes.portfolio,
    PortfolioStrings.viewOrders: AppRoutes.portfolioOrders,
    PortfolioStrings.backToMarkets: AppRoutes.markets,
  };
  for (final MapEntry(key: label, value: route) in destinations.entries) {
    testWidgets('"$label" goes to $route', (tester) async {
      final harness = await openConfirmation(tester, 'buy-1');

      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(harness.location, route);
    });
  }

  testWidgets('an unknown id shows not found with a way back', (tester) async {
    final harness = await openConfirmation(tester, 'missing');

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
      find.text(PortfolioStrings.boughtHeadline(2, 'TCS')),
      findsOneWidget,
    );
  });
}
