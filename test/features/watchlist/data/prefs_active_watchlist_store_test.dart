import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/watchlist/data/repositories/prefs_active_watchlist_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<String?> readId(PrefsActiveWatchlistStore store) async =>
      switch (await store.readActiveId()) {
        Ok(:final value) => value,
        Err(:final failure) => fail('read failed: $failure'),
      };

  test('reads null when nothing was saved', () async {
    expect(await readId(PrefsActiveWatchlistStore()), isNull);
  });

  test('a saved id is read back by a new store', () async {
    final result = await PrefsActiveWatchlistStore().writeActiveId('list-7');

    expect(result, isA<Ok<void>>());
    expect(await readId(PrefsActiveWatchlistStore()), 'list-7');
  });
}
