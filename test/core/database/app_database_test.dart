import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/database/app_database.dart';
import 'package:tickora/core/database/db_schema.dart';
import 'package:tickora/core/strings/app_strings.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase database;
  late Database db;

  setUp(() async {
    database = await openTestDatabase();
    db = database.db;
  });

  tearDown(() => database.close());

  Future<void> insertWatchlist(String id, String name) =>
      db.insert(DbSchema.watchlistTable, {
        DbSchema.colId: id,
        DbSchema.colName: name,
        DbSchema.colPosition: 1,
        DbSchema.colCreatedAt: 0,
      });

  group('first-launch seed', () {
    test('inserts every catalog stock', () async {
      final rows = await db.query(DbSchema.stockTable);
      expect(rows.length, StockCatalog.all.length);
    });

    test('credits the starting wallet once', () async {
      final rows = await db.query(DbSchema.walletTable);
      expect(rows, [
        {
          DbSchema.colId: DbSchema.walletRowId,
          DbSchema.colBalancePaise: kStartingWallet.paise,
        },
      ]);
    });

    test('creates the default watchlist with its symbols in order', () async {
      final lists = await db.query(DbSchema.watchlistTable);
      expect(lists.single[DbSchema.colName], AppStrings.defaultWatchlistName);

      final items = await db.query(
        DbSchema.watchlistItemTable,
        orderBy: DbSchema.colPosition,
      );
      expect(
        items.map((r) => r[DbSchema.colSymbol]),
        StockCatalog.defaultWatchlistSymbols,
      );
    });

    test('starts with no holdings and no orders', () async {
      expect(await db.query(DbSchema.holdingTable), isEmpty);
      expect(await db.query(DbSchema.tradeOrderTable), isEmpty);
    });
  });

  group('constraints', () {
    test('foreign keys are enforced', () async {
      final row = await db.rawQuery('PRAGMA foreign_keys');
      expect(row.single.values.single, 1);

      await expectLater(
        db.insert(DbSchema.holdingTable, {
          DbSchema.colSymbol: 'UNKNOWN',
          DbSchema.colQuantity: 1,
          DbSchema.colCostBasisPaise: 100,
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('wallet balance can never go negative', () async {
      await expectLater(
        db.update(DbSchema.walletTable, {DbSchema.colBalancePaise: -1}),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('only one wallet row can exist', () async {
      await expectLater(
        db.insert(DbSchema.walletTable, {
          DbSchema.colId: 2,
          DbSchema.colBalancePaise: 0,
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('a holding needs a positive quantity', () async {
      await expectLater(
        db.insert(DbSchema.holdingTable, {
          DbSchema.colSymbol: 'TCS',
          DbSchema.colQuantity: 0,
          DbSchema.colCostBasisPaise: 0,
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('an order side must be BUY or SELL', () async {
      await expectLater(
        db.insert(DbSchema.tradeOrderTable, {
          DbSchema.colId: 'o1',
          DbSchema.colClientOrderId: 'c1',
          DbSchema.colSymbol: 'TCS',
          DbSchema.colSide: 'HOLD',
          DbSchema.colQuantity: 1,
          DbSchema.colPricePaise: 100,
          DbSchema.colValuePaise: 100,
          DbSchema.colExecutedAt: 0,
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('a client order id can only be used once', () async {
      Map<String, Object> order(String id) => {
        DbSchema.colId: id,
        DbSchema.colClientOrderId: 'same-client-id',
        DbSchema.colSymbol: 'TCS',
        DbSchema.colSide: 'BUY',
        DbSchema.colQuantity: 1,
        DbSchema.colPricePaise: 100,
        DbSchema.colValuePaise: 100,
        DbSchema.colExecutedAt: 0,
      };
      await db.insert(DbSchema.tradeOrderTable, order('o1'));
      await expectLater(
        db.insert(DbSchema.tradeOrderTable, order('o2')),
        throwsA(isA<DatabaseException>()),
      );
    });

    group('money and quantity columns reject non-integer values', () {
      Map<String, Object?> order({
        Object quantity = 1,
        Object price = 100,
        Object value = 100,
        Object? realizedPnl,
      }) => {
        DbSchema.colId: 'o1',
        DbSchema.colClientOrderId: 'c1',
        DbSchema.colSymbol: 'TCS',
        DbSchema.colSide: 'SELL',
        DbSchema.colQuantity: quantity,
        DbSchema.colPricePaise: price,
        DbSchema.colValuePaise: value,
        DbSchema.colRealizedPnlPaise: realizedPnl,
        DbSchema.colExecutedAt: 0,
      };

      Map<String, Object> holding({Object quantity = 1, Object cost = 100}) => {
        DbSchema.colSymbol: 'TCS',
        DbSchema.colQuantity: quantity,
        DbSchema.colCostBasisPaise: cost,
      };

      final rejected = <String, Future<Object?> Function(Database db)>{
        'fractional holding quantity': (db) =>
            db.insert(DbSchema.holdingTable, holding(quantity: 1.5)),
        'fractional cost basis': (db) =>
            db.insert(DbSchema.holdingTable, holding(cost: 100.5)),
        'text cost basis': (db) =>
            db.insert(DbSchema.holdingTable, holding(cost: 'abc')),
        'fractional order quantity': (db) =>
            db.insert(DbSchema.tradeOrderTable, order(quantity: 0.5)),
        'fractional order price': (db) =>
            db.insert(DbSchema.tradeOrderTable, order(price: 24575.5)),
        'fractional order value': (db) =>
            db.insert(DbSchema.tradeOrderTable, order(value: 73725.25)),
        'fractional realised P&L': (db) =>
            db.insert(DbSchema.tradeOrderTable, order(realizedPnl: -0.5)),
        'fractional wallet balance': (db) => db.update(DbSchema.walletTable, {
          DbSchema.colBalancePaise: 9999999.5,
        }),
      };

      for (final MapEntry(key: name, value: write) in rejected.entries) {
        test('rejects a $name', () async {
          await expectLater(write(db), throwsA(isA<DatabaseException>()));
        });
      }

      test('accepts whole values, including a null realised P&L', () async {
        await db.insert(DbSchema.holdingTable, holding());
        await db.insert(DbSchema.tradeOrderTable, order());
        await db.insert(DbSchema.tradeOrderTable, {
          ...order(realizedPnl: -250),
          DbSchema.colId: 'o2',
          DbSchema.colClientOrderId: 'c2',
        });
        expect(await db.query(DbSchema.tradeOrderTable), hasLength(2));
      });
    });

    test('watchlist names are unique ignoring case', () async {
      await expectLater(
        insertWatchlist('w2', AppStrings.defaultWatchlistName.toUpperCase()),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('a blank watchlist name is rejected', () async {
      await expectLater(
        insertWatchlist('w2', '   '),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('deleting a watchlist removes its items', () async {
      await db.delete(DbSchema.watchlistTable);
      expect(await db.query(DbSchema.watchlistItemTable), isEmpty);
    });
  });

  group('reopening an existing database', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('tickora_db_test');
    });

    tearDown(() => tempDir.delete(recursive: true));

    test('does not recreate a default watchlist the user deleted', () async {
      final path = '${tempDir.path}/${DbSchema.fileName}';

      final first = await openTestDatabase(path: path);
      await first.db.delete(DbSchema.watchlistTable);
      await first.close();

      final reopened = await openTestDatabase(path: path);
      addTearDown(reopened.close);
      expect(await reopened.db.query(DbSchema.watchlistTable), isEmpty);
    });

    test('keeps the wallet balance instead of re-crediting it', () async {
      final path = '${tempDir.path}/${DbSchema.fileName}';

      final first = await openTestDatabase(path: path);
      await first.db.update(DbSchema.walletTable, {
        DbSchema.colBalancePaise: 123,
      });
      await first.close();

      final reopened = await openTestDatabase(path: path);
      addTearDown(reopened.close);
      final rows = await reopened.db.query(DbSchema.walletTable);
      expect(rows.single[DbSchema.colBalancePaise], 123);
    });

    test('upgrading a version 1 database keeps its orders and adds '
        'rejected_order', () async {
      final path = '${tempDir.path}/${DbSchema.fileName}';
      sqfliteFfiInit();
      final v1 = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            for (final statement in DbSchema.createV1) {
              await db.execute(statement);
            }
          },
        ),
      );
      await v1.insert(DbSchema.stockTable, {
        DbSchema.colSymbol: 'TCS',
        DbSchema.colCompanyName: 'Tata Consultancy Services',
      });
      await v1.insert(DbSchema.tradeOrderTable, {
        DbSchema.colId: 'o1',
        DbSchema.colClientOrderId: 'c1',
        DbSchema.colSymbol: 'TCS',
        DbSchema.colSide: 'BUY',
        DbSchema.colQuantity: 1,
        DbSchema.colPricePaise: 100,
        DbSchema.colValuePaise: 100,
        DbSchema.colExecutedAt: 0,
      });
      await v1.close();

      final upgraded = await openTestDatabase(path: path);
      addTearDown(upgraded.close);

      expect(await upgraded.db.getVersion(), DbSchema.version);
      expect(await upgraded.db.query(DbSchema.tradeOrderTable), hasLength(1));
      expect(await upgraded.db.query(DbSchema.rejectedOrderTable), isEmpty);
    });
  });
}
