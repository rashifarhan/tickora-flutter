import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/strings/market_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// Says plainly that prices are frozen while the feed is paused, with a way
/// to resume. Selects only the feed status, so ticks never rebuild it.
class FeedPausedBanner extends StatelessWidget {
  const FeedPausedBanner({required this.onResume, super.key});

  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<MarketCubit, MarketSnapshot, FeedStatus>(
        selector: (snapshot) => snapshot.status,
        builder: (context, status) => switch (status) {
          FeedStatus.live => const SizedBox.shrink(),
          FeedStatus.paused => _PausedNotice(onResume: onResume),
        },
      );
}

class _PausedNotice extends StatelessWidget {
  const _PausedNotice({required this.onResume});

  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trading = context.tradingTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: trading.segmentFill,
            borderRadius: AppRadii.card,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.pause_circle_outline, color: trading.accent),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        MarketStrings.feedPausedTitle,
                        style: textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  MarketStrings.feedPausedMessage,
                  style: textTheme.bodyMedium?.copyWith(
                    color: trading.secondaryText,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                OutlinedButton(
                  onPressed: onResume,
                  child: const Text(MarketStrings.resumeFeed),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
