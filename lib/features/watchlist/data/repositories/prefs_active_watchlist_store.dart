import 'package:shared_preferences/shared_preferences.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/watchlist/domain/repositories/active_watchlist_store.dart';

/// [ActiveWatchlistStore] in shared preferences.
///
/// The instance is fetched lazily, so registering this store needs no async
/// startup step.
final class PrefsActiveWatchlistStore implements ActiveWatchlistStore {
  PrefsActiveWatchlistStore({
    this._preferences = SharedPreferences.getInstance,
  });

  static const String _key = 'watchlist.activeId';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<Result<String?>> readActiveId() async {
    try {
      final preferences = await _preferences();
      return Ok(preferences.getString(_key));
    } on Exception catch (error, stackTrace) {
      AppLogger.error('Active watchlist could not be read', error, stackTrace);
      return Err(StorageFailure(error));
    }
  }

  @override
  Future<Result<void>> writeActiveId(String watchlistId) async {
    try {
      final preferences = await _preferences();
      final saved = await preferences.setString(_key, watchlistId);
      return saved
          ? const Ok(null)
          : Err(StorageFailure(StateError('Preference not saved')));
    } on Exception catch (error, stackTrace) {
      AppLogger.error('Active watchlist could not be saved', error, stackTrace);
      return Err(StorageFailure(error));
    }
  }
}
