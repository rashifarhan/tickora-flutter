import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tickora/core/database/app_database.dart';

import 'fake_clock.dart';

/// Opens the real schema on the sqflite FFI backend.
///
/// Pass a file [path] to test reopen behaviour; the default is a fresh
/// in-memory database per call.
Future<AppDatabase> openTestDatabase({
  String path = inMemoryDatabasePath,
  FakeClock? clock,
}) {
  sqfliteFfiInit();
  var nextId = 0;
  return AppDatabase.open(
    factory: databaseFactoryFfi,
    path: path,
    clock: clock ?? FakeClock(),
    newId: () => 'id-${nextId++}',
  );
}
