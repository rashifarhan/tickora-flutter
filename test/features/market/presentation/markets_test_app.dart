import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/stock_info.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/core/theme/app_theme.dart';
import 'package:tickora/features/market/presentation/bloc/markets_cubit.dart';
import 'package:tickora/features/market/presentation/screens/markets_screen.dart';

/// Pumps the Markets screen wired like `marketsPage()`, with an app-scoped
/// [MarketCubit] over [repository] and a stub ticket route.
///
/// Create [repository] inside the test body, so its stream events run in the
/// test's fake zone.
Future<GoRouter> pumpMarketsScreen(
  WidgetTester tester,
  MarketRepository repository, {
  List<StockInfo> stocks = StockCatalog.all,
  bool load = true,
}) async {
  final market = MarketCubit(repository);
  addTearDown(market.close);
  final router = GoRouter(
    initialLocation: AppRoutes.markets,
    routes: [
      GoRoute(
        path: AppRoutes.markets,
        builder: (context, state) => RepositoryProvider.value(
          value: repository,
          child: BlocProvider(
            create: (_) {
              final cubit = MarketsCubit(repository, stocks: stocks);
              if (load) cubit.load();
              return cubit;
            },
            child: const MarketsScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.trade,
        builder: (context, state) => Scaffold(
          body: Text('ticket ${state.pathParameters[AppRoutes.symbolParam]}'),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    BlocProvider.value(
      value: market,
      child: MaterialApp.router(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
  return router;
}
