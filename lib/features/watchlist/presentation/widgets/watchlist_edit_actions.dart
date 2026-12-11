import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_actions.dart';

/// Rename and delete for the list being edited. Shown only in edit mode,
/// so the everyday view has no destructive controls. Wraps onto a second
/// line on narrow windows or large text.
class WatchlistEditActions extends StatelessWidget {
  const WatchlistEditActions({required this.list, super.key});

  final Watchlist list;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    child: Wrap(
      spacing: AppSpacing.xs,
      children: [
        TextButton.icon(
          onPressed: () =>
              unawaited(WatchlistActions.renameList(context, list)),
          icon: const Icon(Icons.edit_outlined),
          label: const Text(WatchlistStrings.renameList),
        ),
        TextButton.icon(
          onPressed: () =>
              unawaited(WatchlistActions.deleteList(context, list)),
          style: TextButton.styleFrom(
            foregroundColor: context.tradingTheme.loss,
          ),
          icon: const Icon(Icons.delete_outline),
          label: const Text(WatchlistStrings.deleteList),
        ),
      ],
    ),
  );
}
