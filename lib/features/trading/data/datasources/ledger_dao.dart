import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tickora/core/database/db_schema.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/trading/data/models/holding_model.dart';
import 'package:tickora/features/trading/data/models/rejected_order_model.dart';
import 'package:tickora/features/trading/data/models/trade_order_model.dart';
import 'package:tickora/features/trading/domain/entities/rejected_order.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// Parameterized SQL for the ledger tables.
///
/// Every method takes the executor to run on, so the repository can call
/// them inside one transaction. Errors propagate; the repository decides how
/// to report them.
final class LedgerDao {
  const LedgerDao();

  static const String _byId = '${DbSchema.colId} = ?';
  static const String _bySymbol = '${DbSchema.colSymbol} = ?';
  static const String _byClientOrderId = '${DbSchema.colClientOrderId} = ?';

  // rowid breaks ties between orders executed in the same millisecond, so
  // the later insert is listed first.
  static const String _newestFirst =
      '${DbSchema.colExecutedAt} DESC, rowid DESC';
  static const String _newestRejectedFirst =
      '${DbSchema.colRejectedAt} DESC, rowid DESC';

  Future<Money> readBalance(DatabaseExecutor db) async {
    final rows = await db.query(
      DbSchema.walletTable,
      columns: [DbSchema.colBalancePaise],
      where: _byId,
      whereArgs: [DbSchema.walletRowId],
    );
    if (rows case [{DbSchema.colBalancePaise: final int paise}]) {
      return Money(paise);
    }
    throw StateError('Wallet row missing or malformed');
  }

  Future<void> writeBalance(DatabaseExecutor db, Money balance) async {
    final updated = await db.update(
      DbSchema.walletTable,
      {DbSchema.colBalancePaise: balance.paise},
      where: _byId,
      whereArgs: [DbSchema.walletRowId],
    );
    if (updated != 1) throw StateError('Wallet row missing');
  }

  Future<Holding?> readHolding(DatabaseExecutor db, String symbol) async {
    final rows = await db.query(
      DbSchema.holdingTable,
      where: _bySymbol,
      whereArgs: [symbol],
    );
    return rows.isEmpty ? null : HoldingModel.fromRow(rows.first);
  }

  /// Every holding, sorted by symbol.
  Future<List<Holding>> readHoldings(DatabaseExecutor db) async {
    final rows = await db.query(
      DbSchema.holdingTable,
      orderBy: DbSchema.colSymbol,
    );
    return List.unmodifiable(rows.map(HoldingModel.fromRow));
  }

  /// Inserts, updates or, at zero shares, deletes the holding of [symbol].
  /// [existed] says whether the transaction found a row for it.
  Future<void> writeHolding(
    DatabaseExecutor db, {
    required String symbol,
    required bool existed,
    required int quantity,
    required Money costBasis,
  }) async {
    if (quantity == 0) {
      await db.delete(
        DbSchema.holdingTable,
        where: _bySymbol,
        whereArgs: [symbol],
      );
      return;
    }
    final values = <String, Object?>{
      DbSchema.colQuantity: quantity,
      DbSchema.colCostBasisPaise: costBasis.paise,
    };
    if (existed) {
      await db.update(
        DbSchema.holdingTable,
        values,
        where: _bySymbol,
        whereArgs: [symbol],
      );
    } else {
      await db.insert(DbSchema.holdingTable, {
        DbSchema.colSymbol: symbol,
        ...values,
      });
    }
  }

  Future<bool> orderExists(DatabaseExecutor db, String clientOrderId) async {
    final rows = await db.query(
      DbSchema.tradeOrderTable,
      columns: [DbSchema.colId],
      where: _byClientOrderId,
      whereArgs: [clientOrderId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> insertOrder(DatabaseExecutor db, TradeOrder order) =>
      db.insert(DbSchema.tradeOrderTable, TradeOrderModel.toRow(order));

  /// Every order, newest first.
  Future<List<TradeOrder>> readOrders(DatabaseExecutor db) async {
    final rows = await db.query(
      DbSchema.tradeOrderTable,
      orderBy: _newestFirst,
    );
    return List.unmodifiable(rows.map(TradeOrderModel.fromRow));
  }

  Future<TradeOrder?> readOrder(DatabaseExecutor db, String id) async {
    final rows = await db.query(
      DbSchema.tradeOrderTable,
      where: _byId,
      whereArgs: [id],
    );
    return rows.isEmpty ? null : TradeOrderModel.fromRow(rows.first);
  }

  Future<void> insertRejected(DatabaseExecutor db, RejectedOrder order) =>
      db.insert(DbSchema.rejectedOrderTable, RejectedOrderModel.toRow(order));

  /// Every rejected attempt, newest first.
  Future<List<RejectedOrder>> readRejected(DatabaseExecutor db) async {
    final rows = await db.query(
      DbSchema.rejectedOrderTable,
      orderBy: _newestRejectedFirst,
    );
    return List.unmodifiable(rows.map(RejectedOrderModel.fromRow));
  }

  Future<RejectedOrder?> readRejectedOrder(
    DatabaseExecutor db,
    String id,
  ) async {
    final rows = await db.query(
      DbSchema.rejectedOrderTable,
      where: _byId,
      whereArgs: [id],
    );
    return rows.isEmpty ? null : RejectedOrderModel.fromRow(rows.first);
  }
}
