import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/theme/app_theme.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_bloc.dart';
import 'package:tickora/features/trading/presentation/screens/trade_screen.dart';

import '../../../helpers/fake_market_repository.dart';
import 'fake_ledger.dart';

/// Text the stand-in confirmation route shows, so tests can see navigation.
String confirmationFor(String orderId) => 'Confirmation $orderId';

/// The ticket on a real router, with fakes behind the bloc.
final class TicketApp {
  TicketApp({FakeMarketRepository? market, FakeLedger? ledger})
    : market = market ?? FakeMarketRepository(),
      ledger = ledger ?? FakeLedger();

  final FakeMarketRepository market;
  final FakeLedger ledger;

  late final GoRouter router;

  /// Pumps the ticket for [symbol] and lets it load.
  Future<void> pump(
    WidgetTester tester, {
    String symbol = 'TCS',
    OrderSide side = OrderSide.buy,
  }) async {
    router = GoRouter(
      initialLocation: AppRoutes.tradeFor(symbol),
      routes: [
        GoRoute(
          path: AppRoutes.trade,
          builder: (context, state) => BlocProvider(
            create: (_) => TradeTicketBloc(
              symbol: symbol,
              initialSide: side,
              clientOrderId: 'ticket-1',
              market: market,
              trading: ledger,
              wallet: ledger,
              holdings: ledger,
            ),
            child: TradeScreen(symbol: symbol),
          ),
        ),
        GoRoute(
          path: AppRoutes.confirmation,
          builder: (context, state) => Scaffold(
            body: Text(
              confirmationFor(
                state.pathParameters[AppRoutes.orderIdParam] ?? '',
              ),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(ledger.dispose);
    addTearDown(market.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        routerConfig: router,
      ),
    );
    await tester.pump();
  }

  String get location => router.routerDelegate.currentConfiguration.uri.path;
}
