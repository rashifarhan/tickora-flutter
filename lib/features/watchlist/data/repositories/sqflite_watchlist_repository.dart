import 'dart:async';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/watchlist/data/datasources/watchlist_local_data_source.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:tickora/features/watchlist/domain/watchlist_failure.dart';
import 'package:tickora/features/watchlist/domain/watchlist_name_rules.dart';

/// [WatchlistRepository] over the app's SQLite database.
///
/// Each command validates first, then writes inside one transaction, so a
/// failure leaves the database untouched. Watchers get a fresh read after
/// every commit; sqflite runs statements on one connection in order, so
/// those reads arrive in commit order.
final class SqfliteWatchlistRepository implements WatchlistRepository {
  SqfliteWatchlistRepository(
    this._db, {
    required this._clock,
    required this._newId,
    this._source = const WatchlistLocalDataSource(),
  });

  final Database _db;
  final Clock _clock;
  final String Function() _newId;
  final WatchlistLocalDataSource _source;
  final StreamController<Result<List<Watchlist>>> _changes =
      StreamController.broadcast();

  @override
  Stream<Result<List<Watchlist>>> watchWatchlists() {
    StreamSubscription<Result<List<Watchlist>>>? changes;
    late final StreamController<Result<List<Watchlist>>> controller;
    controller = StreamController(
      onListen: () async {
        // Subscribe before the first read so no commit in between is missed.
        changes = _changes.stream.listen(controller.add);
        final initial = await _readAll();
        if (controller.hasListener) controller.add(initial);
      },
      // Only the inner subscription needs cleaning up. Awaiting close() here
      // would never finish, because the listener is already gone.
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<Result<Watchlist>> create(String name) => _write((txn) async {
    final taken = await _source.namesExcept(txn);
    switch (WatchlistNameRules.validate(name, takenNames: taken)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final validName):
        final watchlist = Watchlist(
          id: _newId(),
          name: validName,
          symbols: const [],
        );
        await _source.insertWatchlist(txn, watchlist, createdAt: _clock.now());
        return Ok(watchlist);
    }
  });

  @override
  Future<Result<void>> rename(String watchlistId, String name) =>
      _write((txn) async {
        final taken = await _source.namesExcept(txn, exceptId: watchlistId);
        switch (WatchlistNameRules.validate(name, takenNames: taken)) {
          case Err(:final failure):
            return Err(failure);
          case Ok(value: final validName):
            final renamed = await _source.rename(txn, watchlistId, validName);
            return renamed == 0
                ? Err(WatchlistNotFound(watchlistId))
                : const Ok(null);
        }
      });

  @override
  Future<Result<void>> delete(String watchlistId) => _write((txn) async {
    final deleted = await _source.delete(txn, watchlistId);
    return deleted == 0 ? Err(WatchlistNotFound(watchlistId)) : const Ok(null);
  });

  @override
  Future<Result<void>> addSymbols(String watchlistId, List<String> symbols) =>
      _editSymbols(watchlistId, (current) {
        final unknown = symbols
            .where((s) => !StockCatalog.contains(s))
            .firstOrNull;
        if (unknown != null) return Err(WatchlistUnknownStock(unknown));
        return Ok([
          ...current.symbols,
          ...symbols.where((s) => !current.contains(s)).toSet(),
        ]);
      });

  @override
  Future<Result<void>> removeSymbol(String watchlistId, String symbol) =>
      _editSymbols(
        watchlistId,
        (current) => Ok(current.withoutSymbol(symbol).symbols),
      );

  @override
  Future<Result<void>> insertSymbol(
    String watchlistId,
    String symbol, {
    required int index,
  }) => _editSymbols(watchlistId, (current) {
    if (!StockCatalog.contains(symbol)) {
      return Err(WatchlistUnknownStock(symbol));
    }
    return Ok(current.withSymbolAt(symbol, index).symbols);
  });

  @override
  Future<Result<void>> reorderSymbols(
    String watchlistId,
    List<String> symbols,
  ) => _editSymbols(watchlistId, (current) {
    final proposed = symbols.toSet();
    final sameStocks =
        proposed.length == symbols.length &&
        symbols.length == current.symbols.length &&
        proposed.containsAll(current.symbols);
    return sameStocks ? Ok(symbols) : Err(WatchlistOutOfDate(watchlistId));
  });

  /// Stops publishing changes. Call when the database is closed.
  Future<void> dispose() => _changes.close();

  /// Reads the list, asks [edit] for its new symbols and stores them, all in
  /// one transaction. Nothing is written if [edit] errs or changes nothing.
  Future<Result<void>> _editSymbols(
    String watchlistId,
    Result<List<String>> Function(Watchlist current) edit,
  ) => _write((txn) async {
    final current = await _source.readOne(txn, watchlistId);
    if (current == null) return Err(WatchlistNotFound(watchlistId));
    switch (edit(current)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final symbols):
        // Comparing entities compares the symbol lists element by element.
        if (current.copyWith(symbols: symbols) != current) {
          await _source.replaceSymbols(txn, watchlistId, symbols);
        }
        return const Ok(null);
    }
  });

  /// Runs [body] in a transaction and publishes the new state after commit.
  /// [body] must validate before writing, because an `Err` it returns still
  /// commits whatever it wrote.
  Future<Result<T>> _write<T>(
    Future<Result<T>> Function(Transaction txn) body,
  ) async {
    final Result<T> result;
    try {
      result = await _db.transaction(body);
    } on DatabaseException catch (error, stackTrace) {
      AppLogger.error('Watchlist change rolled back', error, stackTrace);
      return Err(WatchlistStorageFailure(error));
    }
    if (result is Ok<T> && _changes.hasListener) {
      final committed = await _readAll();
      if (!_changes.isClosed) _changes.add(committed);
    }
    return result;
  }

  Future<Result<List<Watchlist>>> _readAll() async {
    try {
      return Ok(await _source.readAll(_db));
    } on DatabaseException catch (error, stackTrace) {
      AppLogger.error('Watchlists could not be read', error, stackTrace);
      return Err(WatchlistStorageFailure(error));
    }
  }
}
