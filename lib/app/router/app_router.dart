import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/app/router/home_shell.dart';
import 'package:tickora/app/router/not_found_screen.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/features/market/presentation/screens/markets_screen.dart';
import 'package:tickora/features/orders/presentation/screens/order_confirmation_screen.dart';
import 'package:tickora/features/orders/presentation/screens/orders_screen.dart';
import 'package:tickora/features/portfolio/presentation/screens/holdings_screen.dart';
import 'package:tickora/features/settings/presentation/screens/settings_screen.dart';
import 'package:tickora/features/trading/presentation/screens/trade_screen.dart';
import 'package:tickora/features/watchlist/presentation/screens/watchlist_screen.dart';

/// All routes live here. Tabs use a stateful shell so each tab keeps its own
/// navigation stack and scroll position. Full-screen flows (ticket,
/// confirmation, settings) sit above the shell on the root navigator.
GoRouter createAppRouter() => GoRouter(
  initialLocation: AppRoutes.initial,
  errorBuilder: (context, state) => const NotFoundScreen(),
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => HomeShell(navigationShell: shell),
      branches: [
        _tab(AppRoutes.watchlist, const WatchlistScreen()),
        _tab(AppRoutes.markets, const MarketsScreen()),
        _tab(AppRoutes.holdings, const HoldingsScreen()),
        _tab(AppRoutes.orders, const OrdersScreen()),
      ],
    ),
    GoRoute(
      path: AppRoutes.trade,
      builder: (context, state) {
        final symbol = state.pathParameters[AppRoutes.symbolParam];
        // Only catalog symbols are tradable; anything else is a dead link.
        if (symbol == null || !StockCatalog.contains(symbol)) {
          return const NotFoundScreen();
        }
        return TradeScreen(symbol: symbol);
      },
    ),
    GoRoute(
      path: AppRoutes.confirmation,
      builder: (context, state) {
        final orderId = state.pathParameters[AppRoutes.orderIdParam];
        if (orderId == null || orderId.isEmpty) return const NotFoundScreen();
        return OrderConfirmationScreen(orderId: orderId);
      },
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);

StatefulShellBranch _tab(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => screen)],
);
