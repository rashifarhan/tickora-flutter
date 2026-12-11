import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/app/di/injection.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/portfolio/domain/usecases/value_portfolio.dart';
import 'package:tickora/features/portfolio/presentation/bloc/held_shares_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/order_confirmation_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/orders_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/virtual_funds_cubit.dart';
import 'package:tickora/features/portfolio/presentation/screens/order_confirmation_screen.dart';
import 'package:tickora/features/portfolio/presentation/screens/portfolio_screen.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';

// Route widgets for the portfolio feature (holdings, orders, confirmation):
// wire blocs here, render the screen.

/// Switching segments only changes the query, so the route keeps this
/// element and the cubits (with their sort and filter) survive the switch.
Widget portfolioPage({required bool showOrders}) => MultiBlocProvider(
  providers: [
    BlocProvider(
      create: (_) => HoldingsCubit(
        holdingsRepository: resolve<HoldingsRepository>(),
        marketRepository: resolve<MarketRepository>(),
        valuePortfolio: resolve<ValuePortfolio>(),
      ),
    ),
    BlocProvider(
      create: (_) => OrdersCubit(
        resolve<OrderHistoryRepository>(),
        clock: resolve<Clock>(),
      ),
    ),
    BlocProvider(create: (_) => VirtualFundsCubit(resolve<WalletRepository>())),
  ],
  child: PortfolioScreen(showOrders: showOrders),
);

Widget confirmationPage(
  String orderId, {
  bool placed = false,
}) => MultiBlocProvider(
  providers: [
    BlocProvider(
      create: (_) => OrderConfirmationCubit(
        orderId: orderId,
        repository: resolve<OrderHistoryRepository>(),
      ),
    ),
    BlocProvider(create: (_) => VirtualFundsCubit(resolve<WalletRepository>())),
    BlocProvider(create: (_) => HeldSharesCubit(resolve<HoldingsRepository>())),
  ],
  child: OrderConfirmationScreen(orderId: orderId, placed: placed),
);
