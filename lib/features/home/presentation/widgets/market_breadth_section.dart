import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/market/market_breadth.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/strings/market_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/home/presentation/widgets/feed_paused_note.dart';

/// Home's market pulse: one calm row, `▲ 6 rising · 1 unchanged · 3 falling
/// ▼`, that opens the Markets tab.
///
/// No proportional bar here: on Home it jumped in width on every count
/// change. Digits are tabular, so a changing count never shifts the row.
/// It selects only the counts, so it rebuilds when a count changes and not
/// on every tick.
class MarketBreadthSection extends StatelessWidget {
  const MarketBreadthSection({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    hint: HomeStrings.openMarkets,
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(AppRoutes.markets),
        child: Padding(
          // The chevron glyph sits inside about 8 dp of empty icon box, so
          // the end inset is smaller to make the visible gap on both sides
          // equal.
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.bar_chart,
                    size: AppSpacing.lg - AppSpacing.xxs,
                    color: context.tradingTheme.accent,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Expanded(child: LiveBreadthSummary()),
                  Icon(Icons.chevron_right, color: context.tradingTheme.muted),
                ],
              ),
              const FeedPausedNote(
                padding: EdgeInsets.only(top: AppSpacing.sm),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The three counts on one line, wrapping at large text sizes. Direction
/// reads from the arrows as well as the colour. Centred in its space, so the
/// gaps to the icons on either side are equal.
class LiveBreadthSummary extends StatelessWidget {
  const LiveBreadthSummary({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<MarketCubit, MarketSnapshot, MarketBreadth>(
        selector: MarketBreadth.of,
        builder: (context, breadth) {
          final trading = context.tradingTheme;
          // Body size, so the three counts fit one line on a phone, as a
          // summary row should; they wrap whole at large text sizes.
          final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          );
          final separator = TextSpan(
            text: HomeStrings.pulseSeparator,
            style: TextStyle(color: trading.muted),
          );
          return Text.rich(
            textAlign: TextAlign.center,
            TextSpan(
              style: style,
              children: [
                TextSpan(
                  text: MarketStrings.rising(breadth.advancing),
                  style: TextStyle(color: trading.gain),
                ),
                separator,
                TextSpan(
                  text: MarketStrings.unchanged(breadth.unchanged),
                  style: TextStyle(
                    color: trading.secondaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                separator,
                TextSpan(
                  text: MarketStrings.falling(breadth.declining),
                  style: TextStyle(color: trading.loss),
                ),
              ],
            ),
            semanticsLabel: MarketStrings.breadth(
              advancing: breadth.advancing,
              declining: breadth.declining,
              unchanged: breadth.unchanged,
            ),
          );
        },
      );
}
