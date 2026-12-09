import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:tickora/app/di/modules/portfolio_module.dart';
import 'package:tickora/app/router/pages/portfolio_pages.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_theme.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/fake_market_repository.dart';
import '../fakes/fake_holdings_repository.dart';
import '../fakes/fake_order_history_repository.dart';
import '../fakes/fake_wallet_repository.dart';
import '../fakes/order_builder.dart';

/// The production page builders resolve their repositories from the locator
/// and the portfolio module registers what they need beyond the ledger.
void main() {
  final locator = GetIt.instance;
  late FakeMarketRepository market;
  late FakeHoldingsRepository holdings;
  late FakeOrderHistoryRepository history;
  late FakeWalletRepository wallet;

  setUp(() async {
    await locator.reset();
    market = FakeMarketRepository();
    holdings = FakeHoldingsRepository([
      const Holding(symbol: 'TCS', quantity: 2, costBasis: Money(767870)),
    ]);
    history = FakeOrderHistoryRepository([buildOrder(id: 'o1')]);
    wallet = FakeWalletRepository();
    locator
      ..registerSingleton<Clock>(FakeClock())
      ..registerSingleton<MarketRepository>(market)
      ..registerSingleton<HoldingsRepository>(holdings)
      ..registerSingleton<OrderHistoryRepository>(history)
      ..registerSingleton<WalletRepository>(wallet);
    registerPortfolioModule(locator);
  });

  tearDown(() async {
    await locator.reset(dispose: false);
    await market.dispose();
    await holdings.dispose();
    await history.dispose();
    await wallet.dispose();
  });

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: page));
    await tester.pumpAndSettle();
  }

  testWidgets('the portfolio page wires holdings, orders and funds', (
    tester,
  ) async {
    await pumpPage(tester, portfolioPage(showOrders: false));

    expect(find.byKey(const ValueKey('TCS')), findsOneWidget);
    expect(
      find.text(MoneyFormat.rupees(const Money(10000000))),
      findsOneWidget,
    );
  });

  testWidgets('the confirmation page reads the order by id', (tester) async {
    await pumpPage(tester, confirmationPage('o1'));

    expect(
      find.text(PortfolioStrings.boughtHeadline(1, 'TCS')),
      findsOneWidget,
    );
  });
}
