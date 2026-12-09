import 'package:flutter/material.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/widgets/add_stocks_button.dart';

/// What an empty list shows: what to do next, and the same Add stocks
/// button the rows end with.
class WatchlistEmptyList extends StatelessWidget {
  const WatchlistEmptyList({required this.list, super.key});

  final Watchlist list;

  // Same proportions as the shared AppEmptyState, whose action button is
  // outlined; here the action is the screen's primary one.
  static const double _iconSize = 40;
  static const double _maxWidth = 360;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = context.tradingTheme.muted;
    // Scrolls on its own like AppEmptyState: the sliver sizes it from
    // intrinsic heights, which can fall short of the laid-out text.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.playlist_add, size: _iconSize, color: muted),
              const SizedBox(height: AppSpacing.md),
              Text(
                WatchlistStrings.emptyListTitle,
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                WatchlistStrings.emptyListMessage,
                style: textTheme.bodyMedium?.copyWith(color: muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              AddStocksButton(list: list),
            ],
          ),
        ),
      ),
    );
  }
}
