import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/market/widgets/market_breadth_bar.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/home/presentation/widgets/feed_paused_note.dart';
import 'package:tickora/features/home/presentation/widgets/home_section.dart';

/// "Market pulse": how many simulated stocks are rising, unchanged and
/// falling, live from the single feed. "Explore" and the card itself open the
/// Markets tab.
///
/// The bar and the caption select only counts, so they rebuild when a count
/// changes and not on every tick.
class MarketBreadthSection extends StatelessWidget {
  const MarketBreadthSection({super.key});

  @override
  Widget build(BuildContext context) {
    void openMarkets() => context.go(AppRoutes.markets);
    return HomeSection(
      title: HomeStrings.marketPulseTitle,
      actionLabel: HomeStrings.explore,
      actionSemanticLabel: HomeStrings.exploreMarkets,
      onAction: openMarkets,
      child: Semantics(
        hint: HomeStrings.openMarkets,
        child: InkWell(
          onTap: openMarkets,
          child: const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LiveMarketBreadthBar(),
                SizedBox(height: AppSpacing.sm),
                _StockCountCaption(),
                FeedPausedNote(padding: EdgeInsets.only(top: AppSpacing.sm)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Across the 10 simulated stocks", counted from the feed.
class _StockCountCaption extends StatelessWidget {
  const _StockCountCaption();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<MarketCubit, MarketSnapshot, int>(
        selector: (snapshot) => snapshot.quotes.length,
        builder: (context, count) => Text(
          HomeStrings.breadthCaption(count),
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.tradingTheme.muted),
        ),
      );
}
