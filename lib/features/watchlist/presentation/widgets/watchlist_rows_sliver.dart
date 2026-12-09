import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_row.dart';

/// The rows of [list] in a rounded card group, reorderable by their ≡
/// handles. Each row is keyed by its symbol, so after a move or removal
/// every row keeps its own live price binding.
class WatchlistRowsSliver extends StatelessWidget {
  const WatchlistRowsSliver({required this.list, super.key});

  final Watchlist list;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final symbols = list.symbols;
    return DecoratedSliver(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: AppRadii.card,
        border: Border.all(color: scheme.outlineVariant),
      ),
      sliver: SliverReorderableList(
        itemCount: symbols.length,
        itemBuilder: (context, index) => WatchlistRow(
          key: ValueKey(symbols[index]),
          watchlistId: list.id,
          symbol: symbols[index],
          index: index,
          count: symbols.length,
        ),
        onReorderItem: (from, to) {
          unawaited(HapticFeedback.selectionClick());
          context.read<WatchlistBloc>().add(
            WatchlistReordered(list.id, from: from, to: to),
          );
        },
        proxyDecorator: (child, index, animation) => Material(
          color: scheme.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.input,
            side: BorderSide(color: scheme.outline),
          ),
          child: child,
        ),
      ),
    );
  }
}
