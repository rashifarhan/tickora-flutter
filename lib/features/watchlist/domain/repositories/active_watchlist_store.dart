import 'package:tickora/core/result/result.dart';

/// Remembers which watchlist the user last had open, across restarts.
abstract interface class ActiveWatchlistStore {
  /// The stored id, or null if none was saved.
  Future<Result<String?>> readActiveId();

  Future<Result<void>> writeActiveId(String watchlistId);
}
