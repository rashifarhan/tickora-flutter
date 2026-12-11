import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/app.dart';
import 'package:tickora/app/router/app_pages.dart';
import 'package:tickora/app/router/app_router.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/usecases/value_portfolio.dart';
import 'package:tickora/features/portfolio/presentation/bloc/held_shares_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/order_confirmation_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/orders_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/virtual_funds_cubit.dart';
import 'package:tickora/features/portfolio/presentation/screens/order_confirmation_screen.dart';
import 'package:tickora/features/portfolio/presentation/screens/portfolio_screen.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/fake_market_repository.dart';
import '../fakes/fake_holdings_repository.dart';
import '../fakes/fake_order_history_repository.dart';
import '../fakes/fake_wallet_repository.dart';

/// The real app shell and router with the portfolio pages wired to
/// in-memory fakes (the same wiring as `portfolio_pages.dart`), and
/// placeholders for every other feature.
final class PortfolioHarness {
  PortfolioHarness({
    List<Holding> holdings = const [],
    List<TradeOrder> orders = const [],
    Money balance = const Money(10000000),
    FakeClock? clock,
  }) : clock = clock ?? FakeClock(),
       holdingsRepository = FakeHoldingsRepository(holdings),
       historyRepository = FakeOrderHistoryRepository(orders),
       walletRepository = FakeWalletRepository(balance);

  final FakeMarketRepository market = FakeMarketRepository();

  /// Decides which orders count as today and yesterday.
  final FakeClock clock;
  final FakeHoldingsRepository holdingsRepository;
  final FakeOrderHistoryRepository historyRepository;
  final FakeWalletRepository walletRepository;

  late GoRouter router;

  /// The top route's location, including pushed routes.
  String get location => router.state.uri.toString();

  AppPages get _pages {
    const placeholders = AppPages.placeholders();
    return AppPages(
      home: placeholders.home,
      watchlist: placeholders.watchlist,
      markets: placeholders.markets,
      trade: placeholders.trade,
      settings: placeholders.settings,
      portfolio: ({required showOrders}) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => HoldingsCubit(
              holdingsRepository: holdingsRepository,
              marketRepository: market,
              valuePortfolio: const ValuePortfolio(),
            ),
          ),
          BlocProvider(
            create: (_) => OrdersCubit(historyRepository, clock: clock),
          ),
          BlocProvider(create: (_) => VirtualFundsCubit(walletRepository)),
        ],
        child: PortfolioScreen(showOrders: showOrders),
      ),
      confirmation: (orderId, {required placed}) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => OrderConfirmationCubit(
              orderId: orderId,
              repository: historyRepository,
            ),
          ),
          BlocProvider(create: (_) => VirtualFundsCubit(walletRepository)),
          BlocProvider(create: (_) => HeldSharesCubit(holdingsRepository)),
        ],
        child: OrderConfirmationScreen(orderId: orderId, placed: placed),
      ),
    );
  }

  /// Opens the app at [location] and lets the fake streams deliver.
  ///
  /// By default the window is tall enough for every row to be built; layout
  /// tests pass `sizeWindow: false` and set the window themselves.
  Future<void> pump(
    WidgetTester tester,
    String location, {
    bool sizeWindow = true,
  }) async {
    if (sizeWindow) {
      tester.view
        ..physicalSize = const Size(800, 1800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    router = createAppRouter(_pages)..go(location);
    addTearDown(router.dispose);
    addTearDown(_dispose);
    await tester.pumpWidget(TickoraApp(router: router));
    await tester.pumpAndSettle();
  }

  Future<void> _dispose() async {
    await market.dispose();
    await holdingsRepository.dispose();
    await historyRepository.dispose();
    await walletRepository.dispose();
  }
}
