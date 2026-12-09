import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/market/market_breadth.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/strings/market_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// Live market breadth: `▲ 6 rising  ▼ 3 falling  • 1 unchanged` above a
/// bar split in the same proportions.
///
/// Selects only the counts from `MarketCubit`, so it rebuilds when a count
/// changes, not on every tick. Labels wrap at large text sizes; direction is
/// carried by the arrows as well as the colour.
class LiveMarketBreadthBar extends StatelessWidget {
  const LiveMarketBreadthBar({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<MarketCubit, MarketSnapshot, MarketBreadth>(
        selector: MarketBreadth.of,
        builder: (context, breadth) => MarketBreadthBar(breadth: breadth),
      );
}

/// The breadth bar for given counts.
class MarketBreadthBar extends StatelessWidget {
  const MarketBreadthBar({required this.breadth, super.key});

  final MarketBreadth breadth;

  static const double _barHeight = 6;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    final style = Theme.of(context).textTheme.titleSmall;
    return Semantics(
      label: MarketStrings.breadth(
        advancing: breadth.advancing,
        declining: breadth.declining,
        unchanged: breadth.unchanged,
      ),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xxs,
            children: [
              Text(
                MarketStrings.rising(breadth.advancing),
                style: style?.copyWith(color: trading.gain),
              ),
              Text(
                MarketStrings.falling(breadth.declining),
                style: style?.copyWith(color: trading.loss),
              ),
              Text(
                MarketStrings.unchanged(breadth.unchanged),
                style: style?.copyWith(color: trading.secondaryText),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: AppRadii.pill,
            child: SizedBox(
              height: _barHeight,
              // Stretch: a childless ColoredBox otherwise sizes itself to
              // zero height and the bar is never painted.
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Segment(flex: breadth.advancing, color: trading.gain),
                  _Segment(flex: breadth.declining, color: trading.loss),
                  _Segment(
                    // An empty market still draws a neutral track.
                    flex: breadth.advancing + breadth.declining == 0
                        ? breadth.unchanged + 1
                        : breadth.unchanged,
                    color: trading.segmentFill,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.flex, required this.color});

  final int flex;
  final Color color;

  @override
  Widget build(BuildContext context) => flex == 0
      ? const SizedBox.shrink()
      : Expanded(
          flex: flex,
          child: ColoredBox(color: color),
        );
}
