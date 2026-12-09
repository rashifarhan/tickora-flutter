import 'dart:async';

import 'package:tickora/core/database/app_database.dart';
import 'package:tickora/core/logging/app_logger.dart';

/// Opens storage and registers dependencies, one attempt at a time.
///
/// A failed attempt is rolled back completely: registrations are discarded
/// and a database that did open is closed, so a retry starts clean and
/// never runs against half-initialised state. The database file itself is
/// never touched.
final class AppStarter {
  AppStarter({
    required this._openDatabase,
    required this._registerDependencies,
    required this._discardDependencies,
  });

  final Future<AppDatabase> Function() _openDatabase;
  final Future<void> Function(AppDatabase database) _registerDependencies;
  final Future<void> Function() _discardDependencies;

  Future<bool>? _inFlight;
  bool _started = false;

  /// Returns whether the app is ready. Calls made while an attempt is running
  /// share that attempt; calls after a success return at once.
  Future<bool> start() {
    if (_started) return Future.value(true);
    return _inFlight ??= _attempt().whenComplete(() => _inFlight = null);
  }

  Future<bool> _attempt() async {
    AppDatabase? database;
    try {
      database = await _openDatabase();
      await _registerDependencies(database);
      _started = true;
      return true;
    } on Object catch (error, stackTrace) {
      AppLogger.error('Startup failed', error, stackTrace);
      await _rollBack(database);
      return false;
    }
  }

  Future<void> _rollBack(AppDatabase? database) async {
    try {
      await _discardDependencies();
      if (database != null && database.db.isOpen) await database.close();
    } on Object catch (error, stackTrace) {
      // Already on the failure path; the retry screen is shown either way.
      AppLogger.error('Startup rollback failed', error, stackTrace);
    }
  }
}
