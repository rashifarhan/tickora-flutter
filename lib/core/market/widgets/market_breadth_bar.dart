import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/market/market_breadth.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/strings/market_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// Live market breadth: rising, unchanged and falling counts above a bar
/// split in the same proportions.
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

/// The breadth for given counts: `▲ 6 rising`, `1 unchanged` and
/// `3 falling ▼` spread across one line (wrapping at large text), above a bar
/// of rounded segments in the same order and proportions.
class MarketBreadthBar extends StatelessWidget {
  const MarketBreadthBar({required this.breadth, super.key});

  final MarketBreadth breadth;

  static const double _barHeight = 8;
  static const double _segmentGap = AppSpacing.xxs;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    final style = Theme.of(context).textTheme.titleSmall;
    final moved = breadth.advancing + breadth.declining;
    final segments = [
      (flex: breadth.advancing, color: trading.gain),
      // An empty market still draws a neutral track.
      (
        flex: moved == 0 ? breadth.unchanged + 1 : breadth.unchanged,
        color: trading.neutralSegment,
      ),
      (flex: breadth.declining, color: trading.loss),
    ].where((segment) => segment.flex > 0);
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
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xxs,
            children: [
              Text(
                MarketStrings.rising(breadth.advancing),
                style: style?.copyWith(color: trading.gain),
              ),
              Text(
                MarketStrings.unchanged(breadth.unchanged),
                style: style?.copyWith(
                  color: trading.secondaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                MarketStrings.falling(breadth.declining),
                style: style?.copyWith(color: trading.loss),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: _barHeight,
            // Stretch: a childless box otherwise sizes itself to zero height
            // and the bar is never painted.
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _segmentGap,
              children: [
                for (final segment in segments)
                  Expanded(
                    flex: segment.flex,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: segment.color,
                        borderRadius: AppRadii.pill,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
