import 'package:flutter/widgets.dart';
import 'package:tickora/features/trading/presentation/screens/trade_screen.dart';

// Route widgets for the trading feature: wire blocs here, render the screen.

Widget tradePage(String symbol, {required bool sell}) =>
    TradeScreen(symbol: symbol);
