import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:tickora/features/watchlist/presentation/widgets/delete_watchlist_dialog.dart';
import 'package:tickora/features/watchlist/presentation/widgets/stock_picker_sheet.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_name_dialog.dart';

/// The flows behind the list controls: ask the user (dialog or sheet), then
/// dispatch one intent to [WatchlistBloc]. No rules live here; the dialogs
/// use the domain name rules and the bloc does the rest.
abstract final class WatchlistActions {
  static Future<void> createList(BuildContext context) async {
    final bloc = context.read<WatchlistBloc>();
    final name = await WatchlistNameDialog.show(
      context,
      title: WatchlistStrings.createTitle,
      confirmLabel: WatchlistStrings.create,
      takenNames: _names(bloc.state),
    );
    if (name != null) bloc.add(WatchlistCreated(name));
  }

  static Future<void> renameList(BuildContext context, Watchlist list) async {
    final bloc = context.read<WatchlistBloc>();
    final name = await WatchlistNameDialog.show(
      context,
      title: WatchlistStrings.renameTitle,
      confirmLabel: WatchlistStrings.save,
      takenNames: _names(bloc.state, exceptId: list.id),
      initialName: list.name,
    );
    if (name != null) bloc.add(WatchlistRenamed(list.id, name));
  }

  static Future<void> deleteList(BuildContext context, Watchlist list) async {
    final bloc = context.read<WatchlistBloc>();
    if (await DeleteWatchlistDialog.show(context, list.name)) {
      bloc.add(WatchlistDeleted(list.id));
    }
  }

  static Future<void> addStocks(BuildContext context, Watchlist list) async {
    final bloc = context.read<WatchlistBloc>();
    final symbols = await StockPickerSheet.show(
      context,
      alreadyAdded: list.symbols.toSet(),
    );
    if (symbols != null && symbols.isNotEmpty) {
      bloc.add(WatchlistStocksAdded(list.id, symbols));
    }
  }

  static List<String> _names(WatchlistState state, {String? exceptId}) =>
      switch (state) {
        WatchlistReady(:final lists) => [
          for (final list in lists)
            if (list.id != exceptId) list.name,
        ],
        _ => const [],
      };
}
