// End-to-end flow on a real device or simulator:
//   flutter test integration_test/app_flow_test.dart -d <device-id>
//
// Create a list → add RELIANCE → buy → check wallet and holding → sell all →
// check order history → reopen the database and the app → state restored.
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tickora/app/app.dart';
import 'package:tickora/app/di/injection.dart';
import 'package:tickora/core/clock/system_clock.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/database/app_database.dart';
import 'package:tickora/core/database/database_factory_provider.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/portfolio/presentation/widgets/holding_row.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_row.dart';
import 'package:tickora/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_row.dart';
import 'package:uuid/uuid.dart';

const _listName = 'Flow list';
const _symbol = 'RELIANCE';
const _quantity = 5;

/// Fixed seed: the feed's random walk is the same on every run.
const _feedSeed = 20261211;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  late Directory tempDir;
  late String dbPath;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('tickora_flow_');
    dbPath = '${tempDir.path}/tickora.db';
  });

  tearDown(() async {
    // Safe if the test already stopped the app: the locator is then empty.
    await disposeDependencies();
    await tempDir.delete(recursive: true);
  });

  testWidgets('create a list, buy and sell RELIANCE, and find it all after '
      'reopening the app', (tester) async {
    tester.testTextInput.register();
    await _startApp(tester, dbPath);
    await _tapIfShown(tester, find.text(HomeStrings.welcomeDismiss));

    // Create a list and add RELIANCE.
    await _navTo(tester, AppStrings.navWatchlist);
    await _tap(tester, find.byTooltip(WatchlistStrings.newList));
    await tester.enterText(find.byType(TextField).first, _listName);
    await _tap(tester, find.text(WatchlistStrings.create));
    await _tap(tester, find.text(WatchlistStrings.addStocks));
    await _tap(tester, find.text(_symbol));
    await _tap(tester, find.text(WatchlistStrings.addSelected(1)));

    // Buy from the watchlist row.
    await _tap(tester, _inRow(WatchlistRow, _symbol));
    await tester.enterText(find.byType(TextField).first, '$_quantity');
    await _tap(tester, find.text(TradingStrings.buyShares(_quantity)));
    await _waitFor(tester, find.text(PortfolioStrings.done));

    final buy = (await _orders()).single;
    expect(buy.side, OrderSide.buy);
    expect(buy.quantity, _quantity);
    expect(buy.value, buy.price.times(_quantity));
    final afterBuy = kStartingWallet - buy.value;
    expect(await _balance(), afterBuy);
    expect(await _holdings(), [
      Holding(symbol: _symbol, quantity: _quantity, costBasis: buy.value),
    ]);
    await _tap(tester, find.text(PortfolioStrings.done));

    // Sell everything from the holdings row.
    await _navTo(tester, AppStrings.navPortfolio);
    await _tap(tester, _inRow(HoldingRow, _symbol));
    await tester.enterText(find.byType(TextField).first, '$_quantity');
    await _tap(tester, find.text(TradingStrings.sellShares(_quantity)));
    await _waitFor(tester, find.text(PortfolioStrings.done));

    final orders = await _orders();
    expect(orders, hasLength(2));
    final sell = orders.first; // newest first
    expect(sell.side, OrderSide.sell);
    expect(sell.quantity, _quantity);
    expect(sell.realizedPnl, sell.value - buy.value);
    final afterSell = afterBuy + sell.value;
    expect(await _balance(), afterSell);
    expect(await _holdings(), isEmpty);
    await _tap(tester, find.text(PortfolioStrings.done));

    await _tap(tester, find.text(PortfolioStrings.ordersSegment));
    await _waitFor(tester, find.byType(OrderRow));
    expect(_inRow(OrderRow, _symbol), findsNWidgets(2));

    // Close everything, then open the same database file again.
    await _stopApp(tester);
    await _startApp(tester, dbPath);

    expect(await _balance(), afterSell);
    expect(await _holdings(), isEmpty);
    expect(await _orders(), orders);
    final lists = await _watchlists();
    expect(lists.map((list) => list.name), contains(_listName));
    expect(lists.firstWhere((list) => list.name == _listName).symbols, [
      _symbol,
    ]);

    await _navTo(tester, AppStrings.navWatchlist);
    await _tap(tester, find.text(_listName));
    expect(_inRow(WatchlistRow, _symbol), findsOneWidget);
    await _navTo(tester, AppStrings.navPortfolio);
    await _tap(tester, find.text(PortfolioStrings.ordersSegment));
    await _waitFor(tester, find.byType(OrderRow));
    expect(_inRow(OrderRow, _symbol), findsNWidgets(2));

    await _stopApp(tester);
  }, timeout: const Timeout(Duration(minutes: 5)));
}

/// Opens the database at [path] and starts the app the way `bootstrap`
/// does, with a seeded feed.
Future<void> _startApp(WidgetTester tester, String path) async {
  final factory = DatabaseFactoryProvider.forCurrentPlatform();
  const clock = SystemClock();
  final database = await AppDatabase.open(
    factory: factory,
    path: path,
    clock: clock,
    newId: const Uuid().v4,
  );
  await configureDependencies(
    database: database,
    clock: clock,
    feedRandom: Random(_feedSeed),
  );
  await tester.pumpWidget(
    TickoraApp(
      router: resolve(),
      providers: appScopedProviders(),
      themeMode: selectThemeMode,
    ),
  );
  await _pumpFor(tester, 1500);
}

/// Unmounts the app (closing its blocs), then disposes the dependencies,
/// which closes the database: the same as the process ending.
Future<void> _stopApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await _pumpFor(tester, 300);
  await disposeDependencies();
}

Future<Money> _balance() async {
  final result = await resolve<WalletRepository>().watchBalance().first;
  return _ok<Money>(result);
}

Future<List<Holding>> _holdings() async {
  final result = await resolve<HoldingsRepository>().watchHoldings().first;
  return _ok<List<Holding>>(result);
}

Future<List<TradeOrder>> _orders() async {
  final result = await resolve<OrderHistoryRepository>().watchOrders().first;
  return _ok<List<TradeOrder>>(result);
}

Future<List<Watchlist>> _watchlists() async {
  final result = await resolve<WatchlistRepository>().watchWatchlists().first;
  return _ok<List<Watchlist>>(result);
}

T _ok<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => fail('Expected a value, got $failure'),
};

/// [text] inside a [row] widget. Tab screens stay alive behind the visible
/// one, so a bare text finder could match a hidden screen.
Finder _inRow(Type row, String text) =>
    find.descendant(of: find.byType(row), matching: find.text(text));

Future<void> _navTo(WidgetTester tester, String label) => _tap(
  tester,
  find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _waitFor(tester, finder);
  await tester.tap(finder.first);
  await _pumpFor(tester, 600);
}

Future<void> _tapIfShown(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) await _tap(tester, finder);
}

/// Pumps until [finder] matches, for up to 10 s. The feed keeps animating,
/// so `pumpAndSettle` would never settle.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
    await _pumpFor(tester, 100);
  }
  expect(finder, findsAtLeastNWidgets(1));
}

Future<void> _pumpFor(WidgetTester tester, int milliseconds) =>
    tester.pump(Duration(milliseconds: milliseconds));
