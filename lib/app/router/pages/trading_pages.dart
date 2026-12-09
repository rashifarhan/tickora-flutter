import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/app/di/injection.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/repositories/trading_repository.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_bloc.dart';
import 'package:tickora/features/trading/presentation/screens/trade_screen.dart';
import 'package:uuid/uuid.dart';

// Route widgets for the trading feature: wire blocs here, render the screen.

Widget tradePage(String symbol, {required bool sell}) => BlocProvider(
  // Runs once per opened ticket, so the client order id is generated once
  // and every submit of this ticket carries the same id.
  create: (_) => TradeTicketBloc(
    symbol: symbol,
    initialSide: sell ? OrderSide.sell : OrderSide.buy,
    clientOrderId: const Uuid().v4(),
    market: resolve<MarketRepository>(),
    trading: resolve<TradingRepository>(),
    wallet: resolve<WalletRepository>(),
    holdings: resolve<HoldingsRepository>(),
  ),
  child: TradeScreen(symbol: symbol),
);
