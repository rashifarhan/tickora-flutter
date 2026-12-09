import 'dart:io';

import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tickora/core/database/db_schema.dart';

/// Picks the SQLite backend for the current platform.
///
/// Android, iOS and macOS use the sqflite plugin. Windows and Linux use the
/// FFI implementation so `flutter run` works there with no extra setup.
abstract final class DatabaseFactoryProvider {
  static DatabaseFactory forCurrentPlatform() {
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      return databaseFactoryFfi;
    }
    return sqflite.databaseFactory;
  }

  /// Full path of the app database file for [factory].
  static Future<String> databasePath(DatabaseFactory factory) async {
    final directory = await factory.getDatabasesPath();
    // Forward slashes are valid on every platform, including Windows.
    return '$directory/${DbSchema.fileName}';
  }
}
