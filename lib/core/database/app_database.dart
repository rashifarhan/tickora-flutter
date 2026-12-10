import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/database/db_schema.dart';
import 'package:tickora/core/strings/app_strings.dart';

/// Owns the SQLite connection: configuration, schema creation, seeding and
/// migrations. Repositories receive [db] and never open their own.
final class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  /// Opens (creating on first launch) the database at [path].
  ///
  /// Seeding happens only in `onCreate`, so anything the user deletes later,
  /// such as the default watchlist, is never recreated. Errors propagate to
  /// the caller (bootstrap), which shows a retry screen; the file is never
  /// deleted to "recover".
  static Future<AppDatabase> open({
    required DatabaseFactory factory,
    required String path,
    required Clock clock,
    required String Function() newId,
  }) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: DbSchema.version,
        onConfigure: _configure,
        onCreate: (db, _) => _create(db, clock: clock, newId: newId),
        onUpgrade: _upgrade,
      ),
    );
    return AppDatabase._(db);
  }

  Future<void> close() => db.close();

  static Future<void> _configure(Database db) async {
    // SQLite ignores FOREIGN KEY clauses unless this is on, per connection.
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Adds what each later version needs; existing rows are never touched.
  static Future<void> _upgrade(Database db, int from, int to) async {
    if (from < 2) {
      final batch = db.batch();
      DbSchema.createV2.forEach(batch.execute);
      await batch.commit(noResult: true);
    }
  }

  static Future<void> _create(
    Database db, {
    required Clock clock,
    required String Function() newId,
  }) async {
    final batch = db.batch();
    DbSchema.createV1.forEach(batch.execute);
    DbSchema.createV2.forEach(batch.execute);

    for (final stock in StockCatalog.all) {
      batch.insert(DbSchema.stockTable, {
        DbSchema.colSymbol: stock.symbol,
        DbSchema.colCompanyName: stock.companyName,
      });
    }

    batch.insert(DbSchema.walletTable, {
      DbSchema.colId: DbSchema.walletRowId,
      DbSchema.colBalancePaise: kStartingWallet.paise,
    });

    final watchlistId = newId();
    batch.insert(DbSchema.watchlistTable, {
      DbSchema.colId: watchlistId,
      DbSchema.colName: AppStrings.defaultWatchlistName,
      DbSchema.colPosition: 0,
      DbSchema.colCreatedAt: clock.now().toUtc().millisecondsSinceEpoch,
    });
    const symbols = StockCatalog.defaultWatchlistSymbols;
    for (var position = 0; position < symbols.length; position++) {
      batch.insert(DbSchema.watchlistItemTable, {
        DbSchema.colWatchlistId: watchlistId,
        DbSchema.colSymbol: symbols[position],
        DbSchema.colPosition: position,
      });
    }

    await batch.commit(noResult: true);
  }
}
