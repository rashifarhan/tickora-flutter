import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/app/di/injection.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/features/home/domain/repositories/home_guidance_store.dart';
import 'package:tickora/features/home/presentation/bloc/account_summary_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/home_guidance_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/recent_orders_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/watchlist_preview_cubit.dart';
import 'package:tickora/features/home/presentation/screens/home_screen.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/portfolio/domain/usecases/value_portfolio.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';
import 'package:tickora/features/watchlist/domain/repositories/active_watchlist_store.dart';
import 'package:tickora/features/watchlist/domain/repositories/watchlist_repository.dart';

// Route widgets for the home feature: wire blocs here, render the screen.

/// The Home tab. One small cubit per section, each over the same
/// repositories the other tabs use; prices come from the app-scoped
/// `MarketCubit`. The tab branch stays alive, so sections keep their state
/// while the user is on another tab.
Widget homePage() => MultiBlocProvider(
  providers: [
    BlocProvider(
      create: (_) => AccountSummaryCubit(
        walletRepository: resolve<WalletRepository>(),
        holdingsRepository: resolve<HoldingsRepository>(),
        marketRepository: resolve<MarketRepository>(),
        valuePortfolio: resolve<ValuePortfolio>(),
      ),
    ),
    BlocProvider(
      create: (_) => WatchlistPreviewCubit(
        repository: resolve<WatchlistRepository>(),
        activeStore: resolve<ActiveWatchlistStore>(),
      ),
    ),
    BlocProvider(
      create: (_) => RecentOrdersCubit(resolve<OrderHistoryRepository>()),
    ),
    BlocProvider(
      create: (_) => HomeGuidanceCubit(
        store: resolve<HomeGuidanceStore>(),
        holdingsRepository: resolve<HoldingsRepository>(),
        orderHistoryRepository: resolve<OrderHistoryRepository>(),
      ),
    ),
  ],
  child: const HomeScreen(),
);
