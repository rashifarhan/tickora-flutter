import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tickora/app/di/modules/home_module.dart';
import 'package:tickora/app/di/modules/portfolio_module.dart';
import 'package:tickora/app/router/pages/home_pages.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_theme.dart';
import 'package:tickora/features/home/data/repositories/prefs_home_guidance_store.dart';
import 'package:tickora/features/home/domain/repositories/home_guidance_store.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/domain/repositories/active_watchlist_store.dart';
import 'package:tickora/features/watchlist/domain/repositories/watchlist_repository.dart';

import '../../helpers/fake_market_repository.dart';
import '../portfolio/fakes/fake_holdings_repository.dart';
import '../portfolio/fakes/fake_order_history_repository.dart';
import '../portfolio/fakes/fake_wallet_repository.dart';
import '../portfolio/fakes/order_builder.dart';
import '../watchlist/helpers/fake_active_watchlist_store.dart';
import '../watchlist/helpers/fake_watchlist_repository.dart';

/// The production Home page resolves every section's repository from the
/// locator, and the home module registers the guidance store.
void main() {
  final locator = GetIt.instance;
  late FakeMarketRepository market;
  late FakeHoldingsRepository holdings;
  late FakeOrderHistoryRepository history;
  late FakeWalletRepository wallet;
  late FakeWatchlistRepository watchlists;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await locator.reset();
    market = FakeMarketRepository();
    holdings = FakeHoldingsRepository();
    history = FakeOrderHistoryRepository([buildOrder(id: 'o1')]);
    wallet = FakeWalletRepository();
    watchlists = FakeWatchlistRepository([
      Watchlist(id: 'w', name: 'Core', symbols: const ['TCS']),
    ]);
    locator
      ..registerSingleton<MarketRepository>(market)
      ..registerSingleton<HoldingsRepository>(holdings)
      ..registerSingleton<OrderHistoryRepository>(history)
      ..registerSingleton<WalletRepository>(wallet)
      ..registerSingleton<WatchlistRepository>(watchlists)
      ..registerSingleton<ActiveWatchlistStore>(FakeActiveWatchlistStore());
    registerPortfolioModule(locator);
    registerHomeModule(locator);
  });

  tearDown(() async {
    await locator.reset(dispose: false);
    await market.dispose();
    await holdings.dispose();
    await history.dispose();
    await wallet.dispose();
    await watchlists.dispose();
  });

  test('the home module registers the preferences guidance store', () {
    expect(locator<HomeGuidanceStore>(), isA<PrefsHomeGuidanceStore>());
  });

  testWidgets('the home page wires every section', (tester) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final marketCubit = MarketCubit(market);
    addTearDown(marketCubit.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: marketCubit,
        child: MaterialApp(theme: AppTheme.light(), home: homePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(HomeStrings.accountValueLabel), findsOneWidget);
    expect(find.text('Core'), findsOneWidget);
    expect(find.byKey(const ValueKey('TCS')), findsOneWidget);
    expect(find.byKey(const ValueKey('o1')), findsOneWidget);
    expect(find.text(HomeStrings.welcomeTitle), findsOneWidget);
  });
}
