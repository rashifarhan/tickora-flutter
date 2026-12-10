import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/settings/domain/entities/theme_preference.dart';

/// User preferences that survive restarts. Presentation only: nothing here
/// changes trading rules, balances or orders.
abstract interface class SettingsRepository {
  /// [ThemePreference.initial] when nothing was saved yet. Errs with a
  /// `StorageFailure` if preferences cannot be read.
  Future<Result<ThemePreference>> readThemePreference();

  Future<Result<void>> saveThemePreference(ThemePreference preference);
}
