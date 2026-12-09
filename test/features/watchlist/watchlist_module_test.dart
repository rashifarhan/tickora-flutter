import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tickora/app/di/injection.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/features/watchlist/domain/repositories/active_watchlist_store.dart';
import 'package:tickora/features/watchlist/domain/repositories/watchlist_repository.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/test_database.dart';

void main() {
  test(
    'the app resolves a watchlist repository over the app database',
    () async {
      SharedPreferences.setMockInitialValues({});
      final database = await openTestDatabase();
      await configureDependencies(database: database, clock: FakeClock());
      addTearDown(disposeDependencies);

      final lists = await resolve<WatchlistRepository>()
          .watchWatchlists()
          .first;

      expect(
        switch (lists) {
          Ok(:final value) => value.map((l) => l.name),
          Err() => null,
        },
        [AppStrings.defaultWatchlistName],
      );
      expect(
        await resolve<ActiveWatchlistStore>().readActiveId(),
        isA<Ok<String?>>(),
      );
    },
  );
}
