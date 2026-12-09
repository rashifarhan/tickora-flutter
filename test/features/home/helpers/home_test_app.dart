import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/app.dart';
import 'package:tickora/app/router/app_pages.dart';
import 'package:tickora/app/router/app_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/home/presentation/bloc/account_summary_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/home_guidance_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/recent_orders_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/watchlist_preview_cubit.dart';
import 'package:tickora/features/home/presentation/screens/home_screen.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/usecases/value_portfolio.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';

import '../../../helpers/fake_market_repository.dart';
import '../../portfolio/fakes/fake_holdings_repository.dart';
import '../../portfolio/fakes/fake_order_history_repository.dart';
import '../../portfolio/fakes/fake_wallet_repository.dart';
import '../../watchlist/helpers/fake_active_watchlist_store.dart';
import '../../watchlist/helpers/fake_watchlist_repository.dart';
import 'fake_home_guidance_store.dart';

/// The real app shell and router with the Home tab wired to in-memory fakes
/// (the same wiring as `home_pages.dart`), a hand-driven market feed, and
/// placeholders for every other route.
final class HomeTestApp {
  HomeTestApp({
    List<Holding> holdings = const [],
    List<TradeOrder> orders = const [],
    List<Watchlist> watchlists = const [],
    String? activeWatchlistId,
    Money balance = const Money(10000000),
    FakeHomeGuidanceStore? guidanceStore,
  }) : holdingsRepository = FakeHoldingsRepository(holdings),
       historyRepository = FakeOrderHistoryRepository(orders),
       walletRepository = FakeWalletRepository(balance),
       watchlistRepository = FakeWatchlistRepository(watchlists),
       activeStore = FakeActiveWatchlistStore(activeWatchlistId),
       guidanceStore = guidanceStore ?? FakeHomeGuidanceStore();

  final FakeMarketRepository market = FakeMarketRepository();
  late final MarketCubit marketCubit = MarketCubit(market);
  final FakeHoldingsRepository holdingsRepository;
  final FakeOrderHistoryRepository historyRepository;
  final FakeWalletRepository walletRepository;
  final FakeWatchlistRepository watchlistRepository;
  final FakeActiveWatchlistStore activeStore;
  final FakeHomeGuidanceStore guidanceStore;

  late GoRouter router;

  /// The top route's location, including pushed routes.
  String get location => router.state.uri.toString();

  AppPages get _pages {
    const placeholders = AppPages.placeholders();
    return AppPages(
      home: () => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AccountSummaryCubit(
              walletRepository: walletRepository,
              holdingsRepository: holdingsRepository,
              marketRepository: market,
              valuePortfolio: const ValuePortfolio(),
            ),
          ),
          BlocProvider(
            create: (_) => WatchlistPreviewCubit(
              repository: watchlistRepository,
              activeStore: activeStore,
            ),
          ),
          BlocProvider(create: (_) => RecentOrdersCubit(historyRepository)),
          BlocProvider(
            create: (_) => HomeGuidanceCubit(
              store: guidanceStore,
              holdingsRepository: holdingsRepository,
              orderHistoryRepository: historyRepository,
            ),
          ),
        ],
        child: const HomeScreen(),
      ),
      watchlist: placeholders.watchlist,
      markets: placeholders.markets,
      portfolio: placeholders.portfolio,
      trade: placeholders.trade,
      confirmation: placeholders.confirmation,
      settings: placeholders.settings,
    );
  }

  /// Opens the app on Home and lets the fake streams deliver.
  ///
  /// By default the window is tall enough for every section to be built;
  /// layout tests pass `sizeWindow: false` and set the window themselves.
  Future<void> pump(WidgetTester tester, {bool sizeWindow = true}) async {
    if (sizeWindow) {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    router = createAppRouter(_pages)..go(AppRoutes.home);
    addTearDown(router.dispose);
    addTearDown(_dispose);
    await tester.pumpWidget(
      TickoraApp(
        router: router,
        providers: [BlocProvider<MarketCubit>.value(value: marketCubit)],
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> _dispose() async {
    await marketCubit.close();
    await market.dispose();
    await holdingsRepository.dispose();
    await historyRepository.dispose();
    await walletRepository.dispose();
    await watchlistRepository.dispose();
  }
}
