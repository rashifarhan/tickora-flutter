import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/strings/market_strings.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/market/presentation/bloc/market_breadth.dart';

/// `▲ 6 up · ▼ 3 down · 1 unchanged`. Its own small selector: it rebuilds
/// only when a count changes, never the list around it.
class MarketBreadthText extends StatelessWidget {
  const MarketBreadthText({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<MarketCubit, MarketSnapshot, MarketBreadth>(
        selector: MarketBreadth.of,
        builder: (context, breadth) => Text(
          MarketStrings.breadth(
            advancing: breadth.advancing,
            declining: breadth.declining,
            unchanged: breadth.unchanged,
          ),
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.tradingTheme.secondaryText),
        ),
      );
}
