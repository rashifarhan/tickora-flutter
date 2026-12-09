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
import 'package:tickora/features/home/presentation/widgets/home_section.dart';

/// How many simulated stocks are up, down and unchanged, live from the
/// single feed. Tapping opens the Markets tab.
class MarketBreadthSection extends StatelessWidget {
  const MarketBreadthSection({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trading = context.tradingTheme;
    return HomeSection(
      title: HomeStrings.marketTitle,
      actionLabel: HomeStrings.openMarkets,
      onAction: () => context.go(AppRoutes.markets),
      child: InkWell(
        onTap: () => context.go(AppRoutes.markets),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                HomeStrings.breadthCaption,
                style: textTheme.bodySmall?.copyWith(color: trading.muted),
              ),
              const SizedBox(height: AppSpacing.xxs),
              const _BreadthLine(),
              const FeedPausedNote(
                padding: EdgeInsets.only(top: AppSpacing.sm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `▲ 6 up · ▼ 3 down · 1 unchanged`. Selects only the counts, so it
/// rebuilds when a count changes and not on every tick.
class _BreadthLine extends StatelessWidget {
  const _BreadthLine();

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
          style: Theme.of(context).textTheme.titleSmall,
        ),
      );
}
