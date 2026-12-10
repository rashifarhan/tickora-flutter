/// How the app chooses between the light and dark Ledger themes.
enum ThemePreference {
  /// Follow the device's light or dark setting.
  system,
  light,
  dark;

  /// Used until the user picks one: dark, the usual look for trading apps.
  /// The user can switch to light or the device setting in Settings.
  static const ThemePreference initial = ThemePreference.dark;
}
