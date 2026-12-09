import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';

/// Persistent, ordered watchlists.
///
/// Every command runs in one transaction: it fully applies or changes
/// nothing. Commands err with a `WatchlistFailure` and never throw.
abstract interface class WatchlistRepository {
  /// Emits every watchlist (in display order) on listen, then again after
  /// every committed change. Errs with `WatchlistStorageFailure` if the
  /// lists cannot be read.
  Stream<Result<List<Watchlist>>> watchWatchlists();

  /// Creates an empty list named [name] (validated by `WatchlistNameRules`)
  /// after the existing ones.
  Future<Result<Watchlist>> create(String name);

  Future<Result<void>> rename(String watchlistId, String name);

  /// Deletes the list and its items. Seeding happens only when the database
  /// is created, so a deleted default list never comes back.
  Future<Result<void>> delete(String watchlistId);

  /// Appends [symbols] in the given order, skipping any already present.
  Future<Result<void>> addSymbols(String watchlistId, List<String> symbols);

  /// Removes [symbol]; succeeds without change if it is not present.
  Future<Result<void>> removeSymbol(String watchlistId, String symbol);

  /// Puts [symbol] back at [index] (clamped), e.g. to undo a removal.
  /// Succeeds without change if it is already present.
  Future<Result<void>> insertSymbol(
    String watchlistId,
    String symbol, {
    required int index,
  });

  /// Stores [symbols] as the new order. They must be exactly the stocks the
  /// list holds, otherwise it errs with `WatchlistOutOfDate`.
  Future<Result<void>> reorderSymbols(String watchlistId, List<String> symbols);
}
