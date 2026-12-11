import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/app_starter.dart';
import 'package:tickora/core/database/app_database.dart';

import '../helpers/test_database.dart';

void main() {
  late int opened;
  late int discarded;
  late List<AppDatabase> databases;

  setUp(() {
    opened = 0;
    discarded = 0;
    databases = [];
  });

  tearDown(() async {
    for (final db in databases) {
      if (db.db.isOpen) await db.close();
    }
  });

  Future<AppDatabase> openDatabase() async {
    opened++;
    final db = await openTestDatabase();
    databases.add(db);
    return db;
  }

  Future<void> discard() async => discarded++;

  test(
    'concurrent starts share one attempt and open the database once',
    () async {
      final register = Completer<void>();
      final starter = AppStarter(
        openDatabase: openDatabase,
        registerDependencies: (_) => register.future,
        discardDependencies: discard,
      );

      final first = starter.start();
      final second = starter.start();
      register.complete();

      expect(await Future.wait([first, second]), [true, true]);
      expect(opened, 1);
    },
  );

  test('a start after success does not reopen the database', () async {
    final starter = AppStarter(
      openDatabase: openDatabase,
      registerDependencies: (_) async {},
      discardDependencies: discard,
    );

    await starter.start();
    expect(await starter.start(), isTrue);
    expect(opened, 1);
  });

  test(
    'a failure after opening closes the database and discards registrations',
    () async {
      final starter = AppStarter(
        openDatabase: openDatabase,
        registerDependencies: (_) async =>
            throw StateError('registration failed'),
        discardDependencies: discard,
      );

      expect(await starter.start(), isFalse);
      expect(databases.single.db.isOpen, isFalse);
      expect(discarded, 1);
    },
  );

  test('a failed open can be retried and then succeeds', () async {
    var attempts = 0;
    final starter = AppStarter(
      openDatabase: () async {
        if (attempts++ == 0) throw StateError('disk busy');
        return await openDatabase();
      },
      registerDependencies: (_) async {},
      discardDependencies: discard,
    );

    expect(await starter.start(), isFalse);
    expect(await starter.start(), isTrue);
    expect(opened, 1);
  });
}
