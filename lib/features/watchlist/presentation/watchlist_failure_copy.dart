import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/features/watchlist/domain/watchlist_failure.dart';

/// Turns a [WatchlistFailure] into actionable copy. Exhaustive, so a new
/// failure cannot ship without a message.
abstract final class WatchlistFailureCopy {
  static String message(WatchlistFailure failure) => switch (failure) {
    WatchlistNameEmpty() => WatchlistStrings.nameEmpty,
    WatchlistNameTooLong(:final maxLength) => WatchlistStrings.nameTooLong(
      maxLength,
    ),
    WatchlistNameTaken(:final name) => WatchlistStrings.nameTaken(name),
    WatchlistNotFound() => WatchlistStrings.listNotFound,
    WatchlistUnknownStock(:final symbol) => WatchlistStrings.unknownStock(
      symbol,
    ),
    WatchlistOutOfDate() => WatchlistStrings.outOfDate,
    WatchlistStorageFailure() => WatchlistStrings.storageFailed,
  };
}
