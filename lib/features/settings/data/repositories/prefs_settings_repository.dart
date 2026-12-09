import 'package:shared_preferences/shared_preferences.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/settings/domain/entities/theme_preference.dart';
import 'package:tickora/features/settings/domain/repositories/settings_repository.dart';

/// [SettingsRepository] in shared preferences.
///
/// The instance is fetched lazily, so registering this repository needs no
/// async startup step.
final class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository({this._preferences = SharedPreferences.getInstance});

  static const String _themeKey = 'settings.theme';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<Result<ThemePreference>> readThemePreference() async {
    try {
      final stored = (await _preferences()).getString(_themeKey);
      // An unknown stored value (from a future version) falls back to the
      // device setting instead of failing.
      final preference = ThemePreference.values.firstWhere(
        (value) => value.name == stored,
        orElse: () => ThemePreference.system,
      );
      return Ok(preference);
    } on Exception catch (error, stackTrace) {
      AppLogger.error('Theme preference could not be read', error, stackTrace);
      return Err(StorageFailure(error));
    }
  }

  @override
  Future<Result<void>> saveThemePreference(ThemePreference preference) async {
    try {
      final saved = await (await _preferences()).setString(
        _themeKey,
        preference.name,
      );
      return saved
          ? const Ok(null)
          : Err(StorageFailure(StateError('Theme preference not saved')));
    } on Exception catch (error, stackTrace) {
      AppLogger.error('Theme preference could not be saved', error, stackTrace);
      return Err(StorageFailure(error));
    }
  }
}
