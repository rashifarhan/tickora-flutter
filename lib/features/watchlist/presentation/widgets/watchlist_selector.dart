import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_actions.dart';

/// The list switcher: one chip per list (the open one filled), a + chip to
/// create a list, and Edit / Done at the end.
///
/// The chips scroll sideways rather than wrapping, so many lists or large
/// text never push the rows away; Edit stays pinned outside the scroll so
/// it is always in reach.
class WatchlistSelector extends StatelessWidget {
  const WatchlistSelector({
    required this.lists,
    required this.activeId,
    required this.isEditing,
    super.key,
  });

  final List<Watchlist> lists;
  final String activeId;
  final bool isEditing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          container: true,
          label: WatchlistStrings.listsLabel,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
            child: Row(
              children: [
                for (final list in lists)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: AppSpacing.xs,
                    ),
                    child: ChoiceChip(
                      label: Text(list.name),
                      selected: list.id == activeId,
                      onSelected: (_) => context.read<WatchlistBloc>().add(
                        WatchlistSelected(list.id),
                      ),
                    ),
                  ),
                ActionChip(
                  label: const Icon(Icons.add),
                  tooltip: WatchlistStrings.newList,
                  onPressed: () =>
                      unawaited(WatchlistActions.createList(context)),
                ),
              ],
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.xxs,
          end: AppSpacing.xxs,
        ),
        child: _EditButton(isEditing: isEditing),
      ),
    ],
  );
}

class _EditButton extends StatelessWidget {
  const _EditButton({required this.isEditing});

  final bool isEditing;

  @override
  Widget build(BuildContext context) => Semantics(
    hint: isEditing ? WatchlistStrings.doneHint : WatchlistStrings.editHint,
    child: TextButton(
      onPressed: () =>
          context.read<WatchlistBloc>().add(const WatchlistEditModeToggled()),
      child: Text(isEditing ? WatchlistStrings.done : WatchlistStrings.edit),
    ),
  );
}
