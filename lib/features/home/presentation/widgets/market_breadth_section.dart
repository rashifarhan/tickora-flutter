import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/market/widgets/market_breadth_bar.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/home/presentation/widgets/feed_paused_note.dart';

/// A compact card with how many simulated stocks are rising, falling and
/// unchanged, live from the single feed. The whole card opens the Markets
/// tab.
///
/// The bar selects only the counts, so it rebuilds when a count changes and
/// not on every tick.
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
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LiveMarketBreadthBar(),
              const SizedBox(height: AppSpacing.xs),
              Text(
                HomeStrings.breadthCaption,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.tradingTheme.muted),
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
