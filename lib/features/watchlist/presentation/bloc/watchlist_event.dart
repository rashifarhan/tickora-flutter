part of 'watchlist_bloc.dart';

sealed class WatchlistEvent {
  const WatchlistEvent();
}

/// Load the lists and follow changes. Also used to retry after a failure.
final class WatchlistStarted extends WatchlistEvent {
  const WatchlistStarted();
}

final class WatchlistSelected extends WatchlistEvent {
  const WatchlistSelected(this.watchlistId);

  final String watchlistId;
}

/// Committed lists from the repository.
final class _WatchlistsUpdated extends WatchlistEvent {
  const _WatchlistsUpdated(this.result);

  final Result<List<Watchlist>> result;
}

/// A change to stored lists. Commands run one at a time, in order.
sealed class WatchlistCommand extends WatchlistEvent {
  const WatchlistCommand();
}

final class WatchlistCreated extends WatchlistCommand {
  const WatchlistCreated(this.name);

  final String name;
}

final class WatchlistRenamed extends WatchlistCommand {
  const WatchlistRenamed(this.watchlistId, this.name);

  final String watchlistId;
  final String name;
}

final class WatchlistDeleted extends WatchlistCommand {
  const WatchlistDeleted(this.watchlistId);

  final String watchlistId;
}

final class WatchlistStocksAdded extends WatchlistCommand {
  const WatchlistStocksAdded(this.watchlistId, this.symbols);

  final String watchlistId;
  final List<String> symbols;
}

final class WatchlistStockRemoved extends WatchlistCommand {
  const WatchlistStockRemoved(this.watchlistId, this.symbol);

  final String watchlistId;
  final String symbol;
}

/// Undo of a [StockRemovedNotice].
final class WatchlistStockRestored extends WatchlistCommand {
  const WatchlistStockRestored(this.removal);

  final StockRemoval removal;
}

/// A drag-and-drop move, with indices as a reorderable list reports them:
/// [newIndex] counts the dragged row's old slot, so a move down is one past
/// the final position.
final class WatchlistReordered extends WatchlistCommand {
  const WatchlistReordered(
    this.watchlistId, {
    required this.oldIndex,
    required this.newIndex,
  });

  final String watchlistId;
  final int oldIndex;
  final int newIndex;
}
