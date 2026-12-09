import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_actions.dart';

/// The full-width "+ Add stocks" pill that opens the stock picker for
/// [list]. It sits after the rows (or in the empty state), never over them.
class AddStocksButton extends StatelessWidget {
  const AddStocksButton({required this.list, super.key});

  final Watchlist list;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: () => unawaited(WatchlistActions.addStocks(context, list)),
      icon: const Icon(Icons.add),
      label: const Text(
        WatchlistStrings.addStocks,
        textAlign: TextAlign.center,
      ),
    ),
  );
}
