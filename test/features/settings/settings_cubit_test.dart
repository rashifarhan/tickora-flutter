import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/settings/domain/entities/theme_preference.dart';
import 'package:tickora/features/settings/domain/repositories/settings_repository.dart';
import 'package:tickora/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:tickora/features/settings/presentation/bloc/settings_state.dart';

/// In-memory settings with switchable failures.
final class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository({this.stored = ThemePreference.system});

  ThemePreference stored;
  bool failReads = false;
  bool failWrites = false;

  @override
  Future<Result<ThemePreference>> readThemePreference() async =>
      failReads ? Err(StorageFailure(Exception('read'))) : Ok(stored);

  @override
  Future<Result<void>> saveThemePreference(ThemePreference preference) async {
    if (failWrites) return Err(StorageFailure(Exception('write')));
    stored = preference;
    return const Ok(null);
  }
}

void main() {
  blocTest<SettingsCubit, SettingsState>(
    'load applies the saved choice',
    build: () =>
        SettingsCubit(FakeSettingsRepository(stored: ThemePreference.light)),
    act: (cubit) => cubit.load(),
    expect: () => [const SettingsState(themePreference: ThemePreference.light)],
  );

  test('starts in the dark theme before anything is read', () {
    final cubit = SettingsCubit(FakeSettingsRepository());
    addTearDown(cubit.close);
    expect(cubit.state.themePreference, ThemePreference.dark);
  });

  blocTest<SettingsCubit, SettingsState>(
    'a failed read keeps the dark theme',
    build: () => SettingsCubit(FakeSettingsRepository()..failReads = true),
    act: (cubit) => cubit.load(),
    expect: () => <SettingsState>[],
  );

  final saving = FakeSettingsRepository();
  blocTest<SettingsCubit, SettingsState>(
    'selecting applies at once and saves',
    build: () => SettingsCubit(saving),
    act: (cubit) => cubit.selectTheme(ThemePreference.light),
    expect: () => [const SettingsState(themePreference: ThemePreference.light)],
    verify: (_) => expect(saving.stored, ThemePreference.light),
  );

  blocTest<SettingsCubit, SettingsState>(
    'a failed save keeps the choice and reports it',
    build: () => SettingsCubit(FakeSettingsRepository()..failWrites = true),
    act: (cubit) => cubit.selectTheme(ThemePreference.light),
    expect: () => [
      const SettingsState(themePreference: ThemePreference.light),
      const SettingsState(
        themePreference: ThemePreference.light,
        saveFailed: true,
      ),
    ],
  );

  blocTest<SettingsCubit, SettingsState>(
    'selecting the current choice does nothing',
    build: () => SettingsCubit(FakeSettingsRepository()),
    act: (cubit) => cubit.selectTheme(ThemePreference.dark),
    expect: () => <SettingsState>[],
  );

  test('maps every preference to a theme mode', () {
    expect(themeModeOf(ThemePreference.system), ThemeMode.system);
    expect(themeModeOf(ThemePreference.light), ThemeMode.light);
    expect(themeModeOf(ThemePreference.dark), ThemeMode.dark);
  });
}
