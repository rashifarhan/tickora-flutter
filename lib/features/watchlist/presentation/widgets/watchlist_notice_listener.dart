import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_notice.dart';
import 'package:tickora/features/watchlist/presentation/watchlist_failure_copy.dart';

/// Shows each new [WatchlistNotice] once as a snackbar: the Undo bar after a
/// removal, or what went wrong after a failed change.
class WatchlistNoticeListener extends StatelessWidget {
  const WatchlistNoticeListener({required this.child, super.key});

  final Widget child;

  static bool _isNewNotice(WatchlistState previous, WatchlistState current) =>
      current is WatchlistReady &&
      current.notice != null &&
      (previous is! WatchlistReady || previous.noticeId != current.noticeId);

  @override
  Widget build(BuildContext context) =>
      BlocListener<WatchlistBloc, WatchlistState>(
        listenWhen: _isNewNotice,
        listener: (context, state) {
          if (state case WatchlistReady(notice: final notice?)) {
            _show(context, notice);
          }
        },
        child: child,
      );

  static void _show(BuildContext context, WatchlistNotice notice) {
    final bloc = context.read<WatchlistBloc>();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(switch (notice) {
        StockRemovedNotice(:final removal) => SnackBar(
          content: Text(
            WatchlistStrings.removed(removal.symbol, removal.watchlistName),
          ),
          // Undo is offered briefly, like any snackbar, not kept forever.
          persist: false,
          action: SnackBarAction(
            label: WatchlistStrings.undo,
            onPressed: () => bloc.add(WatchlistStockRestored(removal)),
          ),
        ),
        WatchlistActionFailed(:final failure) => SnackBar(
          content: Text(WatchlistFailureCopy.message(failure)),
        ),
      });
  }
}
