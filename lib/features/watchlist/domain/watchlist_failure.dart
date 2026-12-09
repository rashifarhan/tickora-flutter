import 'package:tickora/core/result/failure.dart';

/// Why a watchlist could not be read or changed. Presentation switches over
/// this family exhaustively and builds copy from the carried values.
sealed class WatchlistFailure extends Failure {
  const WatchlistFailure();
}

/// The name is empty once surrounding whitespace is removed.
final class WatchlistNameEmpty extends WatchlistFailure {
  const WatchlistNameEmpty();
}

/// The trimmed name is longer than [maxLength] characters.
final class WatchlistNameTooLong extends WatchlistFailure {
  const WatchlistNameTooLong({required this.maxLength});

  final int maxLength;

  @override
  List<Object> get props => [maxLength];
}

/// Another watchlist already uses [name], ignoring case.
final class WatchlistNameTaken extends WatchlistFailure {
  const WatchlistNameTaken(this.name);

  final String name;

  @override
  List<Object> get props => [name];
}

/// No watchlist has this id (it was deleted meanwhile).
final class WatchlistNotFound extends WatchlistFailure {
  const WatchlistNotFound(this.watchlistId);

  final String watchlistId;

  @override
  List<Object> get props => [watchlistId];
}

/// The symbol is not one of the tradable stocks.
final class WatchlistUnknownStock extends WatchlistFailure {
  const WatchlistUnknownStock(this.symbol);

  final String symbol;

  @override
  List<Object> get props => [symbol];
}

/// A reorder named a different set of stocks than the list holds, so the
/// caller's copy is stale. Nothing changed.
final class WatchlistOutOfDate extends WatchlistFailure {
  const WatchlistOutOfDate(this.watchlistId);

  final String watchlistId;

  @override
  List<Object> get props => [watchlistId];
}

/// Local storage failed and the change was rolled back. Nothing changed.
final class WatchlistStorageFailure extends WatchlistFailure {
  const WatchlistStorageFailure(this.cause);

  /// For logging only.
  final Object cause;

  @override
  List<Object> get props => [cause];
}
