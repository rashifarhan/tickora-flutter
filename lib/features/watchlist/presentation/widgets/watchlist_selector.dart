import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_actions.dart';

/// A scrollable row of list chips plus "New list". Scrolls sideways rather
/// than wrapping, so many lists or large text never push the rows away.
class WatchlistSelector extends StatelessWidget {
  const WatchlistSelector({
    required this.lists,
    required this.activeId,
    super.key,
  });

  final List<Watchlist> lists;
  final String activeId;

  static const OutlinedBorder _pill = RoundedRectangleBorder(
    borderRadius: AppRadii.pill,
  );

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: WatchlistStrings.listsLabel,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: [
          for (final list in lists)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: ChoiceChip(
                label: Text(list.name),
                selected: list.id == activeId,
                shape: _pill,
                showCheckmark: false,
                onSelected: (_) => context.read<WatchlistBloc>().add(
                  WatchlistSelected(list.id),
                ),
              ),
            ),
          ActionChip(
            avatar: const Icon(Icons.add),
            label: const Text(WatchlistStrings.newList),
            shape: _pill,
            onPressed: () => unawaited(WatchlistActions.createList(context)),
          ),
        ],
      ),
    ),
  );
}
