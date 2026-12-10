import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_pages.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/app/router/home_shell.dart';
import 'package:tickora/app/router/not_found_screen.dart';
import 'package:tickora/core/constants/stock_catalog.dart';

/// All routes live here. Tabs use a stateful shell so each tab keeps its own
/// navigation stack and scroll position. Full-screen flows (ticket,
/// confirmation, settings) sit above the shell on the root navigator.
GoRouter createAppRouter(AppPages pages) => GoRouter(
  initialLocation: AppRoutes.initial,
  errorBuilder: (context, state) => const NotFoundScreen(),
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => HomeShell(navigationShell: shell),
      branches: [
        _tab(AppRoutes.home, (_) => pages.home()),
        _tab(AppRoutes.watchlist, (_) => pages.watchlist()),
        _tab(AppRoutes.markets, (_) => pages.markets()),
        _tab(
          AppRoutes.portfolio,
          (state) => pages.portfolio(
            showOrders:
                state.uri.queryParameters[AppRoutes.portfolioViewParam] ==
                AppRoutes.portfolioOrdersValue,
          ),
        ),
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
        return pages.trade(
          symbol,
          sell:
              state.uri.queryParameters[AppRoutes.sideParam] ==
              AppRoutes.sellValue,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.confirmation,
      builder: (context, state) {
        final orderId = state.pathParameters[AppRoutes.orderIdParam];
        if (orderId == null || orderId.isEmpty) return const NotFoundScreen();
        return pages.confirmation(
          orderId,
          placed:
              state.uri.queryParameters[AppRoutes.placedParam] ==
              AppRoutes.placedValue,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => pages.settings(),
    ),
  ],
);

StatefulShellBranch _tab(String path, Widget Function(GoRouterState) page) =>
    StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, state) => page(state))],
    );
