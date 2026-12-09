import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/market/quote.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';

/// The live last traded price of [symbol]. Rebuilds only when that symbol's
/// quote changes.
///
/// The market feature owns the tick flash inside this widget; callers only
/// pass a symbol and a style, so the API stays stable.
class LivePriceText extends StatelessWidget {
  const LivePriceText({required this.symbol, this.style, super.key});

  final String symbol;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<MarketCubit, MarketSnapshot, Quote?>(
        selector: (snapshot) => snapshot.quoteOf(symbol),
        builder: (context, quote) => Text(
          quote == null
              ? AppStrings.priceUnavailable
              : MoneyFormat.rupees(quote.ltp),
          style: style,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
}
