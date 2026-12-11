import 'package:get_it/get_it.dart';
import 'package:tickora/app/di/app_provider.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/database/app_database.dart';
import 'package:tickora/features/watchlist/data/repositories/prefs_active_watchlist_store.dart';
import 'package:tickora/features/watchlist/data/repositories/sqflite_watchlist_repository.dart';
import 'package:tickora/features/watchlist/domain/repositories/active_watchlist_store.dart';
import 'package:tickora/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:uuid/uuid.dart';

/// Registers the watchlist repository and the active-list store.
void registerWatchlistModule(GetIt locator) {
  locator
    ..registerLazySingleton<WatchlistRepository>(
      () => SqfliteWatchlistRepository(
        locator<AppDatabase>().db,
        clock: locator<Clock>(),
        newId: const Uuid().v4,
      ),
      dispose: (repository) async {
        if (repository is SqfliteWatchlistRepository) {
          await repository.dispose();
        }
      },
    )
    ..registerLazySingleton<ActiveWatchlistStore>(
      PrefsActiveWatchlistStore.new,
    );
}

/// Blocs this feature provides above the router. Empty if none.
List<AppProvider> watchlistAppProviders(GetIt locator) => const [];
