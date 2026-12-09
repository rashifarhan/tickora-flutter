import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/market/price_direction.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// Session change of [symbol] as a percentage only, `▲ +0.87%`, for compact
/// rows. Coloured by direction, and the arrow and sign carry it too.
///
/// Selects only this symbol's direction and change, so it rebuilds only when
/// those change, never for another stock's tick.
class LiveChangePercentText extends StatelessWidget {
  const LiveChangePercentText({required this.symbol, this.style, super.key});

  final String symbol;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        MarketCubit,
        MarketSnapshot,
        ({PriceDirection direction, Bps changeBps})?
      >(
        selector: (snapshot) => switch (snapshot.quoteOf(symbol)) {
          null => null,
          final quote => (
            direction: quote.direction,
            changeBps: quote.changeBps,
          ),
        },
        builder: (context, change) {
          if (change == null) {
            return Text(AppStrings.priceUnavailable, style: style);
          }
          final trading = context.tradingTheme;
          final (arrow, color) = switch (change.direction) {
            PriceDirection.up => (AppStrings.arrowUp, trading.gain),
            PriceDirection.down => (AppStrings.arrowDown, trading.loss),
            PriceDirection.unchanged => (
              AppStrings.arrowFlat,
              trading.secondaryText,
            ),
          };
          return Text(
            '$arrow ${MoneyFormat.percent(change.changeBps)}',
            style: style?.copyWith(color: color) ?? TextStyle(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        },
      );
}
