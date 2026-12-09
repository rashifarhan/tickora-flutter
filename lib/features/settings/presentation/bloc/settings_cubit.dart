import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/settings/domain/entities/theme_preference.dart';
import 'package:tickora/features/settings/domain/repositories/settings_repository.dart';
import 'package:tickora/features/settings/presentation/bloc/settings_state.dart';

/// App-scoped settings. Starts on the device theme and switches to the saved
/// choice as soon as it is read.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository) : super(const SettingsState());

  final SettingsRepository _repository;

  /// Reads the saved choice. A read failure keeps the device theme, which
  /// is a safe default, so there is nothing to show the user.
  Future<void> load() async {
    final result = await _repository.readThemePreference();
    if (isClosed) return;
    if (result case Ok(value: final preference)) {
      emit(SettingsState(themePreference: preference));
    }
  }

  /// Applies [preference] at once, then saves it.
  Future<void> selectTheme(ThemePreference preference) async {
    if (preference == state.themePreference) return;
    emit(SettingsState(themePreference: preference));
    final result = await _repository.saveThemePreference(preference);
    if (isClosed) return;
    if (result is Err) {
      emit(SettingsState(themePreference: preference, saveFailed: true));
    }
  }
}

/// The Flutter [ThemeMode] for a [ThemePreference].
ThemeMode themeModeOf(ThemePreference preference) => switch (preference) {
  ThemePreference.system => ThemeMode.system,
  ThemePreference.light => ThemeMode.light,
  ThemePreference.dark => ThemeMode.dark,
};

/// The current theme mode, for the app root. Rebuilds only when it changes.
ThemeMode selectThemeMode(BuildContext context) =>
    context.select<SettingsCubit, ThemeMode>(
      (cubit) => themeModeOf(cubit.state.themePreference),
    );
