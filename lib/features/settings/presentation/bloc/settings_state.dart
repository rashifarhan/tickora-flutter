import 'package:equatable/equatable.dart';
import 'package:tickora/features/settings/domain/entities/theme_preference.dart';

/// App-wide settings as the UI sees them.
final class SettingsState extends Equatable {
  const SettingsState({
    this.themePreference = ThemePreference.initial,
    this.saveFailed = false,
  });

  final ThemePreference themePreference;

  /// The last change applies now but could not be saved, so it is lost on
  /// restart. The screen says so once.
  final bool saveFailed;

  @override
  List<Object> get props => [themePreference, saveFailed];
}
