import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/watchlist/domain/repositories/active_watchlist_store.dart';

/// In-memory [ActiveWatchlistStore].
final class FakeActiveWatchlistStore implements ActiveWatchlistStore {
  FakeActiveWatchlistStore([this.activeId]);

  String? activeId;

  @override
  Future<Result<String?>> readActiveId() async => Ok(activeId);

  @override
  Future<Result<void>> writeActiveId(String watchlistId) async {
    activeId = watchlistId;
    return const Ok(null);
  }
}
