import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tickora/core/database/db_schema.dart';
import 'package:tickora/features/watchlist/data/models/watchlist_row_mapper.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';

/// Parameterized SQL over the `watchlist` and `watchlist_item` tables.
///
/// Every method takes the executor to run on, so the repository can group
/// several of them into one transaction. Errors propagate as
/// [DatabaseException]; the repository turns them into failures.
class WatchlistLocalDataSource {
  const WatchlistLocalDataSource();

  static const String _w = DbSchema.watchlistTable;
  static const String _i = DbSchema.watchlistItemTable;

  static const String _selectJoined =
      '''
SELECT w.${DbSchema.colId}, w.${DbSchema.colName},
  i.${DbSchema.colSymbol} AS ${WatchlistRowMapper.itemSymbol}
FROM $_w w
LEFT JOIN $_i i ON i.${DbSchema.colWatchlistId} = w.${DbSchema.colId}''';

  // created_at and id break ties so the order is total and stable.
  static const String _orderBy =
      '''
ORDER BY w.${DbSchema.colPosition}, w.${DbSchema.colCreatedAt},
  w.${DbSchema.colId}, i.${DbSchema.colPosition}''';

  /// Every watchlist in display order, each with its symbols in order.
  Future<List<Watchlist>> readAll(DatabaseExecutor db) async =>
      WatchlistRowMapper.fromJoinedRows(
        await db.rawQuery('$_selectJoined\n$_orderBy'),
      );

  /// One watchlist, or null if [watchlistId] does not exist.
  Future<Watchlist?> readOne(DatabaseExecutor db, String watchlistId) async {
    final lists = WatchlistRowMapper.fromJoinedRows(
      await db.rawQuery(
        '$_selectJoined\nWHERE w.${DbSchema.colId} = ?\n$_orderBy',
        [watchlistId],
      ),
    );
    return lists.isEmpty ? null : lists.first;
  }

  /// Names of every list except [exceptId], for uniqueness checks.
  Future<List<String>> namesExcept(
    DatabaseExecutor db, {
    String? exceptId,
  }) async {
    final rows = await db.query(
      _w,
      columns: [DbSchema.colName],
      where: exceptId == null ? null : '${DbSchema.colId} != ?',
      whereArgs: exceptId == null ? null : [exceptId],
    );
    return [for (final row in rows) row[DbSchema.colName]! as String];
  }

  /// Inserts [watchlist] (without items) after every existing list.
  Future<void> insertWatchlist(
    DatabaseExecutor db,
    Watchlist watchlist, {
    required DateTime createdAt,
  }) async {
    final rows = await db.rawQuery(
      'SELECT COALESCE(MAX(${DbSchema.colPosition}), -1) + 1 AS next '
      'FROM $_w',
    );
    final position = rows.first['next']! as int;
    await db.insert(
      _w,
      WatchlistRowMapper.toWatchlistRow(
        watchlist,
        position: position,
        createdAt: createdAt,
      ),
    );
  }

  /// Returns the number of lists renamed (0 or 1).
  Future<int> rename(DatabaseExecutor db, String watchlistId, String name) =>
      db.update(
        _w,
        {DbSchema.colName: name},
        where: '${DbSchema.colId} = ?',
        whereArgs: [watchlistId],
      );

  /// Deletes the list; its items go with it (`ON DELETE CASCADE`). Returns
  /// the number of lists deleted (0 or 1).
  Future<int> delete(DatabaseExecutor db, String watchlistId) =>
      db.delete(_w, where: '${DbSchema.colId} = ?', whereArgs: [watchlistId]);

  /// Replaces the list's items with [symbols], positions 0..n-1.
  ///
  /// Run inside a transaction: the delete and inserts must land together.
  /// Rewriting every row keeps positions contiguous and needs no UPSERT,
  /// which older Android SQLite versions lack.
  Future<void> replaceSymbols(
    DatabaseExecutor db,
    String watchlistId,
    List<String> symbols,
  ) async {
    final batch = db.batch()
      ..delete(
        _i,
        where: '${DbSchema.colWatchlistId} = ?',
        whereArgs: [watchlistId],
      );
    for (var position = 0; position < symbols.length; position++) {
      batch.insert(
        _i,
        WatchlistRowMapper.toItemRow(
          watchlistId,
          symbols[position],
          position: position,
        ),
      );
    }
    await batch.commit(noResult: true);
  }
}
