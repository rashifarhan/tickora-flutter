import 'dart:async';

import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:tickora/features/watchlist/domain/watchlist_failure.dart';
import 'package:tickora/features/watchlist/domain/watchlist_name_rules.dart';

/// An in-memory [WatchlistRepository] with the same rules as the SQLite one,
/// for bloc and widget tests. Set [failNextWrite] to make the next command
/// fail without changing anything.
final class FakeWatchlistRepository implements WatchlistRepository {
  FakeWatchlistRepository([List<Watchlist> initial = const []])
    : _lists = [...initial];

  List<Watchlist> _lists;
  var _nextId = 0;
  final StreamController<Result<List<Watchlist>>> _changes =
      StreamController.broadcast();

  /// The next command errs with this and changes nothing.
  WatchlistFailure? failNextWrite;

  /// When set, reading the lists errs with this.
  WatchlistFailure? readFailure;

  List<Watchlist> get lists => List.unmodifiable(_lists);

  @override
  Stream<Result<List<Watchlist>>> watchWatchlists() {
    StreamSubscription<Result<List<Watchlist>>>? changes;
    late final StreamController<Result<List<Watchlist>>> controller;
    controller = StreamController(
      onListen: () {
        changes = _changes.stream.listen(controller.add);
        controller.add(_read());
      },
      // Only the inner subscription needs cleaning up. Awaiting close() here
      // would never finish, because the listener is already gone.
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<Result<Watchlist>> create(String name) async {
    if (_takeFailure() case final failure?) return Err(failure);
    final taken = _lists.map((l) => l.name);
    switch (WatchlistNameRules.validate(name, takenNames: taken)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final valid):
        final created = Watchlist(
          id: 'new-${_nextId++}',
          name: valid,
          symbols: const [],
        );
        _commit([..._lists, created]);
        return Ok(created);
    }
  }

  @override
  Future<Result<void>> rename(String watchlistId, String name) async {
    if (_takeFailure() case final failure?) return Err(failure);
    final list = _find(watchlistId);
    if (list == null) return Err(WatchlistNotFound(watchlistId));
    final taken = _lists.where((l) => l.id != watchlistId).map((l) => l.name);
    switch (WatchlistNameRules.validate(name, takenNames: taken)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final valid):
        _commitList(list.copyWith(name: valid));
        return const Ok(null);
    }
  }

  @override
  Future<Result<void>> delete(String watchlistId) async {
    if (_takeFailure() case final failure?) return Err(failure);
    if (_find(watchlistId) == null) return Err(WatchlistNotFound(watchlistId));
    _commit([..._lists.where((l) => l.id != watchlistId)]);
    return const Ok(null);
  }

  @override
  Future<Result<void>> addSymbols(String watchlistId, List<String> symbols) =>
      _edit(watchlistId, (list) {
        final unknown = symbols.where((s) => !StockCatalog.contains(s));
        if (unknown.isNotEmpty) {
          return Err(WatchlistUnknownStock(unknown.first));
        }
        return Ok(
          symbols.fold(list, (l, s) => l.withSymbolAt(s, l.symbols.length)),
        );
      });

  @override
  Future<Result<void>> removeSymbol(String watchlistId, String symbol) =>
      _edit(watchlistId, (list) => Ok(list.withoutSymbol(symbol)));

  @override
  Future<Result<void>> insertSymbol(
    String watchlistId,
    String symbol, {
    required int index,
  }) => _edit(watchlistId, (list) => Ok(list.withSymbolAt(symbol, index)));

  @override
  Future<Result<void>> reorderSymbols(
    String watchlistId,
    List<String> symbols,
  ) => _edit(watchlistId, (list) {
    final same =
        symbols.length == list.symbols.length &&
        symbols.toSet().containsAll(list.symbols);
    return same
        ? Ok(list.copyWith(symbols: symbols))
        : Err(WatchlistOutOfDate(watchlistId));
  });

  Future<void> dispose() => _changes.close();

  Future<Result<void>> _edit(
    String watchlistId,
    Result<Watchlist> Function(Watchlist list) change,
  ) async {
    if (_takeFailure() case final failure?) return Err(failure);
    final list = _find(watchlistId);
    if (list == null) return Err(WatchlistNotFound(watchlistId));
    switch (change(list)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        _commitList(value);
        return const Ok(null);
    }
  }

  WatchlistFailure? _takeFailure() {
    final failure = failNextWrite;
    failNextWrite = null;
    return failure;
  }

  Watchlist? _find(String id) => _lists.where((l) => l.id == id).firstOrNull;

  void _commitList(Watchlist updated) => _commit([
    for (final l in _lists)
      if (l.id == updated.id) updated else l,
  ]);

  void _commit(List<Watchlist> lists) {
    _lists = lists;
    _changes.add(_read());
  }

  Result<List<Watchlist>> _read() => switch (readFailure) {
    final failure? => Err(failure),
    null => Ok(List.unmodifiable(_lists)),
  };
}
