import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/home/data/repositories/prefs_home_guidance_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<bool> readDismissed(PrefsHomeGuidanceStore store) async =>
      switch (await store.readWelcomeDismissed()) {
        Ok(:final value) => value,
        Err(:final failure) => fail('read failed: $failure'),
      };

  test('the welcome card is not dismissed on a fresh install', () async {
    expect(await readDismissed(PrefsHomeGuidanceStore()), isFalse);
  });

  test('a dismissal is read back by a new store', () async {
    final result = await PrefsHomeGuidanceStore().dismissWelcome();

    expect(result, isA<Ok<void>>());
    expect(await readDismissed(PrefsHomeGuidanceStore()), isTrue);
  });

  test('unreadable preferences err instead of throwing', () async {
    final store = PrefsHomeGuidanceStore(
      preferences: () => Future.error(Exception('disk unavailable')),
    );

    final failure = switch (await store.readWelcomeDismissed()) {
      Err(:final failure) => failure,
      Ok() => null,
    };

    expect(failure, isA<StorageFailure>());
  });
}
