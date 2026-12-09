import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/widgets/app_empty_state.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_actions.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_rows_sliver.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_selector.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_toolbar.dart';

/// List chips, the active list's toolbar, and its rows (or an empty state),
/// all in one scroll view so short or landscape windows never overflow.
class WatchlistContent extends StatelessWidget {
  const WatchlistContent({
    required this.lists,
    required this.active,
    super.key,
  });

  final List<Watchlist> lists;
  final Watchlist active;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        sliver: SliverToBoxAdapter(
          child: WatchlistSelector(lists: lists, activeId: active.id),
        ),
      ),
      SliverToBoxAdapter(child: WatchlistToolbar(list: active)),
      if (active.symbols.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppEmptyState(
            icon: Icons.playlist_add,
            title: WatchlistStrings.emptyListTitle,
            message: WatchlistStrings.emptyListMessage,
            actionLabel: WatchlistStrings.addStocks,
            onAction: () =>
                unawaited(WatchlistActions.addStocks(context, active)),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            0,
            AppSpacing.sm,
            AppSpacing.xl,
          ),
          sliver: WatchlistRowsSliver(list: active),
        ),
    ],
  );
}
