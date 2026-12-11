import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/widgets/add_stocks_button.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_column_header.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_edit_actions.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_empty_list.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_rows_sliver.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_selector.dart';

/// List chips, the edit-mode list actions, the column header, the active
/// list's rows and the Add stocks button (or an empty state), all in one
/// scroll view so short or landscape windows never overflow and the button
/// never covers a row.
class WatchlistContent extends StatelessWidget {
  const WatchlistContent({
    required this.lists,
    required this.active,
    required this.isEditing,
    super.key,
  });

  final List<Watchlist> lists;
  final Watchlist active;
  final bool isEditing;

  static const EdgeInsets _sideInsets = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
  );

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.only(
          top: AppSpacing.xs,
          bottom: AppSpacing.sm,
        ),
        sliver: SliverToBoxAdapter(
          child: WatchlistSelector(
            lists: lists,
            activeId: active.id,
            isEditing: isEditing,
          ),
        ),
      ),
      if (isEditing)
        SliverToBoxAdapter(child: WatchlistEditActions(list: active)),
      if (active.symbols.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: WatchlistEmptyList(list: active),
        )
      else ...[
        SliverPadding(
          padding: _sideInsets,
          sliver: SliverToBoxAdapter(
            child: WatchlistColumnHeader(isEditing: isEditing),
          ),
        ),
        SliverPadding(
          padding: _sideInsets,
          sliver: WatchlistRowsSliver(list: active, isEditing: isEditing),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.xl,
          ),
          sliver: SliverToBoxAdapter(child: AddStocksButton(list: active)),
        ),
      ],
    ],
  );
}
