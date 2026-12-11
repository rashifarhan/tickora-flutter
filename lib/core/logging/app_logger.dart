import 'dart:developer' as developer;

/// The only logging entry point (`print` is banned by lint).
///
/// Debug and info messages are dropped in release builds. Never pass balances
/// or full order payloads as messages.
abstract final class AppLogger {
  static const bool _isRelease = bool.fromEnvironment('dart.vm.product');
  static const String _name = 'tickora';

  static void debug(String message) {
    if (_isRelease) return;
    developer.log(message, name: _name, level: 500);
  }

  static void info(String message) {
    if (_isRelease) return;
    developer.log(message, name: _name, level: 800);
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    developer.log(
      message,
      name: _name,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
