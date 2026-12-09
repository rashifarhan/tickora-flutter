import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/settings/data/repositories/prefs_settings_repository.dart';
import 'package:tickora/features/settings/domain/entities/theme_preference.dart';

Object? valueOf<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => failure,
};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('defaults to the device theme when nothing is saved', () async {
    final result = await PrefsSettingsRepository().readThemePreference();
    expect(valueOf(result), ThemePreference.system);
  });

  test('saves and reads back every choice', () async {
    final repository = PrefsSettingsRepository();
    for (final preference in ThemePreference.values) {
      expect(await repository.saveThemePreference(preference), isA<Ok<void>>());
      expect(valueOf(await repository.readThemePreference()), preference);
    }
  });

  test('an unknown stored value falls back to the device theme', () async {
    SharedPreferences.setMockInitialValues({'settings.theme': 'sepia'});
    final result = await PrefsSettingsRepository().readThemePreference();
    expect(valueOf(result), ThemePreference.system);
  });

  test('a storage error is a value, not a throw', () async {
    final repository = PrefsSettingsRepository(
      preferences: () => Future.error(Exception('disk')),
    );
    expect(
      await repository.readThemePreference(),
      isA<Err<ThemePreference>>().having(
        (err) => err.failure,
        'failure',
        isA<StorageFailure>(),
      ),
    );
    expect(
      await repository.saveThemePreference(ThemePreference.dark),
      isA<Err<void>>(),
    );
  });
}
