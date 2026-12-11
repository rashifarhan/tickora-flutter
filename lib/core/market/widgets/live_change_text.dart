import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/market/price_direction.dart';
import 'package:tickora/core/market/quote.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// Session change of [symbol] as `▲ +₹12.50 (+0.87%)`, coloured by direction.
/// Direction is never colour-only: the arrow and sign carry it too.
class LiveChangeText extends StatelessWidget {
  const LiveChangeText({required this.symbol, this.style, super.key});

  final String symbol;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<MarketCubit, MarketSnapshot, Quote?>(
        selector: (snapshot) => snapshot.quoteOf(symbol),
        builder: (context, quote) {
          if (quote == null) {
            return Text(AppStrings.priceUnavailable, style: style);
          }
          final trading = context.tradingTheme;
          final (arrow, color) = switch (quote.direction) {
            PriceDirection.up => (AppStrings.arrowUp, trading.gain),
            PriceDirection.down => (AppStrings.arrowDown, trading.loss),
            PriceDirection.unchanged => (
              AppStrings.arrowFlat,
              trading.secondaryText,
            ),
          };
          return Text(
            '$arrow ${MoneyFormat.rupees(quote.change, signed: true)} '
            '(${MoneyFormat.percent(quote.changeBps)})',
            style: style?.copyWith(color: color) ?? TextStyle(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        },
      );
}
