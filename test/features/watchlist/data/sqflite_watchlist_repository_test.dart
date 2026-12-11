import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/database/app_database.dart';
import 'package:tickora/core/database/db_schema.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/features/watchlist/data/datasources/watchlist_local_data_source.dart';
import 'package:tickora/features/watchlist/data/repositories/sqflite_watchlist_repository.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/domain/watchlist_failure.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/test_database.dart';

/// Writes the new order, then hits a real SQLite error in the same
/// transaction, to prove the earlier writes roll back.
final class _FailsAfterWritingSource extends WatchlistLocalDataSource {
  @override
  Future<void> replaceSymbols(
    DatabaseExecutor db,
    String watchlistId,
    List<String> symbols,
  ) async {
    await super.replaceSymbols(db, watchlistId, symbols);
    await db.execute('INSERT INTO no_such_table VALUES (1)');
  }
}

void main() {
  late AppDatabase database;
  late SqfliteWatchlistRepository repository;
  var nextId = 0;

  SqfliteWatchlistRepository repositoryFor(
    AppDatabase database, {
    WatchlistLocalDataSource source = const WatchlistLocalDataSource(),
  }) => SqfliteWatchlistRepository(
    database.db,
    clock: FakeClock(),
    newId: () => 'list-${nextId++}',
    source: source,
  );

  Future<List<Watchlist>> listsOf(SqfliteWatchlistRepository repo) async =>
      switch (await repo.watchWatchlists().first) {
        Ok(:final value) => value,
        Err(:final failure) => fail('read failed: $failure'),
      };

  T okValue<T>(Result<T> result) => switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => fail('expected Ok, got $failure'),
  };

  Object? failureOf(Result<Object?> result) => switch (result) {
    Ok() => null,
    Err(:final failure) => failure,
  };

  setUp(() async {
    database = await openTestDatabase();
    repository = repositoryFor(database);
  });

  tearDown(() async {
    await repository.dispose();
    await database.close();
  });

  test('a new database has the default list with its five stocks', () async {
    final lists = await listsOf(repository);

    expect(lists, hasLength(1));
    expect(lists.single.name, AppStrings.defaultWatchlistName);
    expect(lists.single.symbols, StockCatalog.defaultWatchlistSymbols);
  });

  group('create', () {
    test('adds an empty list after the existing ones', () async {
      final created = okValue(await repository.create('  Banks '));

      expect(created.name, 'Banks');
      expect(created.symbols, isEmpty);
      final lists = await listsOf(repository);
      expect(lists.map((l) => l.name), [
        AppStrings.defaultWatchlistName,
        'Banks',
      ]);
    });

    test('rejects a duplicate name that differs only in case', () async {
      final result = await repository.create('MY WATCHLIST');

      expect(failureOf(result), const WatchlistNameTaken('MY WATCHLIST'));
      expect(await listsOf(repository), hasLength(1));
    });

    test('rejects a whitespace-only name', () async {
      expect(
        failureOf(await repository.create('   ')),
        const WatchlistNameEmpty(),
      );
    });

    test('accepts 30 characters and rejects 31', () async {
      expect(failureOf(await repository.create('a' * 30)), isNull);
      expect(
        failureOf(await repository.create('b' * 31)),
        const WatchlistNameTooLong(maxLength: 30),
      );
    });
  });

  group('rename', () {
    test('stores the trimmed name', () async {
      final list = (await listsOf(repository)).single;

      okValue(await repository.rename(list.id, ' Core '));

      expect((await listsOf(repository)).single.name, 'Core');
    });

    test('allows changing only the case of its own name', () async {
      final list = (await listsOf(repository)).single;

      expect(failureOf(await repository.rename(list.id, 'my watchlist')), null);
    });

    test("rejects another list's name, ignoring case", () async {
      final banks = okValue(await repository.create('Banks'));

      expect(
        failureOf(await repository.rename(banks.id, 'my WATCHLIST')),
        const WatchlistNameTaken('my WATCHLIST'),
      );
    });

    test('reports a list that no longer exists', () async {
      expect(
        failureOf(await repository.rename('missing', 'Name')),
        const WatchlistNotFound('missing'),
      );
    });
  });

  group('delete', () {
    test('removes the list and its items', () async {
      final list = (await listsOf(repository)).single;

      okValue(await repository.delete(list.id));

      expect(await listsOf(repository), isEmpty);
      expect(await database.db.query(DbSchema.watchlistItemTable), isEmpty);
    });

    test('reports a list that no longer exists', () async {
      expect(
        failureOf(await repository.delete('missing')),
        const WatchlistNotFound('missing'),
      );
    });
  });

  group('items', () {
    test('adds stocks at the end, skipping ones already present', () async {
      final list = (await listsOf(repository)).single;

      okValue(await repository.addSymbols(list.id, ['ITC', 'TCS', 'LT']));

      expect((await listsOf(repository)).single.symbols, [
        ...StockCatalog.defaultWatchlistSymbols,
        'ITC',
        'LT',
      ]);
    });

    test('rejects a symbol outside the catalog and adds nothing', () async {
      final list = (await listsOf(repository)).single;

      final result = await repository.addSymbols(list.id, ['ITC', 'NOPE']);

      expect(failureOf(result), const WatchlistUnknownStock('NOPE'));
      expect(
        (await listsOf(repository)).single.symbols,
        StockCatalog.defaultWatchlistSymbols,
      );
    });

    test('removes a stock and puts it back at the same place', () async {
      final list = (await listsOf(repository)).single;

      okValue(await repository.removeSymbol(list.id, 'INFY'));
      expect((await listsOf(repository)).single.symbols, [
        'RELIANCE',
        'TCS',
        'HDFCBANK',
        'SBIN',
      ]);

      okValue(await repository.insertSymbol(list.id, 'INFY', index: 2));
      expect(
        (await listsOf(repository)).single.symbols,
        StockCatalog.defaultWatchlistSymbols,
      );
    });

    test('the same stock can be in two lists', () async {
      final banks = okValue(await repository.create('Banks'));

      okValue(await repository.addSymbols(banks.id, ['SBIN']));

      final lists = await listsOf(repository);
      expect(lists.every((l) => l.contains('SBIN')), isTrue);
    });
  });

  group('reorder', () {
    test('stores the new order', () async {
      final list = (await listsOf(repository)).single;
      final reversed = list.symbols.reversed.toList();

      okValue(await repository.reorderSymbols(list.id, reversed));

      expect((await listsOf(repository)).single.symbols, reversed);
    });

    test('rejects a stale set of stocks and keeps the order', () async {
      final list = (await listsOf(repository)).single;

      final result = await repository.reorderSymbols(list.id, ['TCS', 'INFY']);

      expect(failureOf(result), WatchlistOutOfDate(list.id));
      expect((await listsOf(repository)).single.symbols, list.symbols);
    });

    test('rolls back every position when the transaction fails', () async {
      final failing = repositoryFor(
        database,
        source: _FailsAfterWritingSource(),
      );
      addTearDown(failing.dispose);
      final list = (await listsOf(failing)).single;

      final result = await failing.reorderSymbols(
        list.id,
        list.symbols.reversed.toList(),
      );

      expect(failureOf(result), isA<WatchlistStorageFailure>());
      expect((await listsOf(repository)).single.symbols, list.symbols);
    });
  });

  test('watchers receive the committed state after each change', () async {
    final emitted = <List<String>>[];
    final subscription = repository.watchWatchlists().listen(
      (result) => emitted.add(okValue(result).map((l) => l.name).toList()),
    );
    addTearDown(subscription.cancel);
    await pumpEventQueue();

    okValue(await repository.create('Banks'));
    await pumpEventQueue();

    expect(emitted, [
      [AppStrings.defaultWatchlistName],
      [AppStrings.defaultWatchlistName, 'Banks'],
    ]);
  });

  test('a watcher can stop listening and a new one can start', () async {
    final subscription = repository.watchWatchlists().listen((_) {});
    await pumpEventQueue();

    await expectLater(
      subscription.cancel().timeout(const Duration(seconds: 1)),
      completes,
    );
    expect(await listsOf(repository), hasLength(1));
  });

  group('after reopening the database file', () {
    late Directory directory;
    late String path;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('tickora_watchlist');
      path = '${directory.path}/${DbSchema.fileName}';
    });

    tearDown(() => directory.delete(recursive: true));

    Future<List<Watchlist>> reopenAndRead() async {
      final reopened = await openTestDatabase(path: path);
      final repo = repositoryFor(reopened);
      try {
        return await listsOf(repo);
      } finally {
        await repo.dispose();
        await reopened.close();
      }
    }

    test('lists, contents and order are restored', () async {
      final first = await openTestDatabase(path: path);
      final repo = repositoryFor(first);
      final seeded = (await listsOf(repo)).single;
      final banks = okValue(await repo.create('Banks'));
      okValue(await repo.addSymbols(banks.id, ['SBIN', 'AXISBANK']));
      okValue(
        await repo.reorderSymbols(seeded.id, seeded.symbols.reversed.toList()),
      );
      await repo.dispose();
      await first.close();

      final restored = await reopenAndRead();

      expect(restored.map((l) => l.name), [
        AppStrings.defaultWatchlistName,
        'Banks',
      ]);
      expect(restored.first.symbols, seeded.symbols.reversed);
      expect(restored.last.symbols, ['SBIN', 'AXISBANK']);
    });

    test('a removed stock is still gone after a restart', () async {
      final first = await openTestDatabase(path: path);
      final repo = repositoryFor(first);
      final seeded = (await listsOf(repo)).single;
      final removed = seeded.symbols[1];
      okValue(await repo.removeSymbol(seeded.id, removed));
      await repo.dispose();
      await first.close();

      final restored = (await reopenAndRead()).single.symbols;

      expect(restored, isNot(contains(removed)));
      expect(restored, [...seeded.symbols]..remove(removed));
    });

    test('a deleted default list is not recreated', () async {
      final first = await openTestDatabase(path: path);
      final repo = repositoryFor(first);
      okValue(await repo.delete((await listsOf(repo)).single.id));
      await repo.dispose();
      await first.close();

      expect(await reopenAndRead(), isEmpty);
    });
  });
}
