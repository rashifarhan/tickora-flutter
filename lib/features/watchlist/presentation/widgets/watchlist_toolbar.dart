import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_actions.dart';

/// Stock count, "Add stocks" and the list's rename/delete menu. Wraps onto
/// more lines instead of overflowing on narrow windows or large text.
class WatchlistToolbar extends StatelessWidget {
  const WatchlistToolbar({required this.list, super.key});

  final Watchlist list;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.xs,
      AppSpacing.sm,
      AppSpacing.xs,
    ),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        Text(
          WatchlistStrings.stockCount(list.symbols.length),
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.tradingTheme.muted),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xxs,
          children: [
            OutlinedButton.icon(
              onPressed: () =>
                  unawaited(WatchlistActions.addStocks(context, list)),
              icon: const Icon(Icons.add),
              label: const Text(WatchlistStrings.addStocks),
            ),
            _ListMenu(list: list),
          ],
        ),
      ],
    ),
  );
}

enum _ListAction { rename, delete }

class _ListMenu extends StatelessWidget {
  const _ListMenu({required this.list});

  final Watchlist list;

  @override
  Widget build(BuildContext context) => PopupMenuButton<_ListAction>(
    tooltip: WatchlistStrings.listOptions,
    icon: const Icon(Icons.more_vert),
    onSelected: (action) => unawaited(switch (action) {
      _ListAction.rename => WatchlistActions.renameList(context, list),
      _ListAction.delete => WatchlistActions.deleteList(context, list),
    }),
    itemBuilder: (_) => const [
      PopupMenuItem(
        value: _ListAction.rename,
        child: Text(WatchlistStrings.renameList),
      ),
      PopupMenuItem(
        value: _ListAction.delete,
        child: Text(WatchlistStrings.deleteList),
      ),
    ],
  );
}
