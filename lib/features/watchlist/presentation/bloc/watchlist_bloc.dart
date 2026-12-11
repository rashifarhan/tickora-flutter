import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/domain/repositories/active_watchlist_store.dart';
import 'package:tickora/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:tickora/features/watchlist/domain/watchlist_failure.dart';
import 'package:tickora/features/watchlist/presentation/bloc/stock_removal.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_notice.dart';

part 'watchlist_event.dart';
part 'watchlist_state.dart';

/// The Watchlist tab: every list, the active one, and edits to them.
///
/// Lists come from the repository stream (committed state). Remove, Undo and
/// reorder update the screen at once and roll back if the write fails, so a
/// dragged row never snaps back. Holds symbols only; rows read prices
/// themselves, so ticks never reach this bloc.
class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  WatchlistBloc({required this._repository, required this._activeStore})
    : super(const WatchlistLoading()) {
    on<WatchlistStarted>(_onStarted, transformer: restartable());
    on<_WatchlistsUpdated>(_onUpdated);
    on<WatchlistSelected>(_onSelected);
    on<WatchlistEditModeToggled>(_onEditModeToggled);
    on<WatchlistCommand>(_onCommand, transformer: sequential());
  }

  final WatchlistRepository _repository;
  final ActiveWatchlistStore _activeStore;
  StreamSubscription<Result<List<Watchlist>>>? _subscription;

  /// The active list saved in the previous session, used for the first load.
  String? _restoredActiveId;

  Future<void> _onStarted(
    WatchlistStarted event,
    Emitter<WatchlistState> emit,
  ) async {
    // Cancelling stops events at once; its cleanup need not hold up loading.
    if (_subscription case final previous?) unawaited(previous.cancel());
    if (state is! WatchlistLoading) emit(const WatchlistLoading());
    _restoredActiveId = switch (await _activeStore.readActiveId()) {
      Ok(:final value) => value,
      // Not knowing the last list is harmless: the first one opens.
      Err() => null,
    };
    _subscription = _repository.watchWatchlists().listen(
      (result) => add(_WatchlistsUpdated(result)),
    );
  }

  void _onUpdated(_WatchlistsUpdated event, Emitter<WatchlistState> emit) {
    final current = state;
    switch (event.result) {
      case Ok(value: final lists):
        final wanted = current is WatchlistReady
            ? current.activeId
            : _restoredActiveId;
        final activeId = _resolveActive(lists, wanted);
        emit(
          current is WatchlistReady
              ? current.withLists(lists, activeId: activeId)
              : WatchlistReady(lists: lists, activeId: activeId),
        );
      case Err(:final failure):
        final watchlistFailure = _asWatchlistFailure(failure);
        emit(
          current is WatchlistReady
              ? current.withNotice(WatchlistActionFailed(watchlistFailure))
              : WatchlistLoadFailed(watchlistFailure),
        );
    }
  }

  Future<void> _onSelected(
    WatchlistSelected event,
    Emitter<WatchlistState> emit,
  ) async {
    final current = state;
    if (current is! WatchlistReady || current.activeId == event.watchlistId) {
      return;
    }
    if (!current.lists.any((l) => l.id == event.watchlistId)) return;
    emit(current.withLists(current.lists, activeId: event.watchlistId));
    await _saveActive(event.watchlistId);
  }

  void _onEditModeToggled(
    WatchlistEditModeToggled event,
    Emitter<WatchlistState> emit,
  ) {
    // With no list there is nothing to edit.
    if (state case final WatchlistReady ready when ready.active != null) {
      emit(ready.withEditing(isEditing: !ready.isEditing));
    }
  }

  Future<void> _onCommand(
    WatchlistCommand event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is! WatchlistReady) return;
    switch (event) {
      case WatchlistCreated(:final name):
        final result = await _repository.create(name);
        if (result case Ok(value: final created)) {
          _update(emit, (ready) {
            // The stream may not have delivered the new list yet.
            final lists = ready.lists.any((l) => l.id == created.id)
                ? ready.lists
                : [...ready.lists, created];
            return ready.withLists(lists, activeId: created.id);
          });
          await _saveActive(created.id);
        }
        _reportFailure(result, emit);
      case WatchlistRenamed(:final watchlistId, :final name):
        _reportFailure(await _repository.rename(watchlistId, name), emit);
      case WatchlistDeleted(:final watchlistId):
        await _delete(watchlistId, emit);
      case WatchlistStocksAdded(:final watchlistId, :final symbols):
        final result = await _repository.addSymbols(watchlistId, symbols);
        _reportFailure(result, emit);
      case WatchlistStockRemoved(:final watchlistId, :final symbol):
        await _remove(watchlistId, symbol, emit);
      case WatchlistStockRestored(:final removal):
        await _optimistic(
          removal.watchlistId,
          emit,
          change: (list) => list.withSymbolAt(removal.symbol, removal.index),
          write: (_) => _repository.insertSymbol(
            removal.watchlistId,
            removal.symbol,
            index: removal.index,
          ),
        );
      case WatchlistReordered(:final watchlistId, :final from, :final to):
        await _optimistic(
          watchlistId,
          emit,
          change: (list) => list.withSymbolMoved(from: from, to: to),
          write: (moved) =>
              _repository.reorderSymbols(watchlistId, moved.symbols),
        );
    }
  }

  Future<void> _delete(String id, Emitter<WatchlistState> emit) async {
    final before = switch (state) {
      WatchlistReady(:final lists) => lists,
      _ => const <Watchlist>[],
    };
    final index = before.indexWhere((l) => l.id == id);
    // Deleting the active list opens its neighbour: the next, else previous.
    final neighbour = index + 1 < before.length
        ? before[index + 1]
        : (index > 0 ? before[index - 1] : null);
    final result = await _repository.delete(id);
    if (result is Ok<void>) {
      String? activeId;
      _update(emit, (ready) {
        final lists = [...ready.lists.where((l) => l.id != id)];
        final wanted = ready.activeId == id ? neighbour?.id : ready.activeId;
        activeId = _resolveActive(lists, wanted);
        return ready.withLists(lists, activeId: activeId);
      });
      if (activeId case final String id) await _saveActive(id);
    }
    _reportFailure(result, emit);
  }

  Future<void> _remove(
    String watchlistId,
    String symbol,
    Emitter<WatchlistState> emit,
  ) async {
    final list = _listById(watchlistId);
    final index = list?.symbols.indexOf(symbol) ?? -1;
    if (list == null || index < 0) return;
    await _optimistic(
      watchlistId,
      emit,
      change: (list) => list.withoutSymbol(symbol),
      notice: StockRemovedNotice(
        StockRemoval(
          watchlistId: watchlistId,
          watchlistName: list.name,
          symbol: symbol,
          index: index,
        ),
      ),
      write: (_) => _repository.removeSymbol(watchlistId, symbol),
    );
  }

  /// Shows [change] applied to the list at once, then saves it with [write].
  /// If saving fails, the list goes back to how it was and the failure is
  /// reported.
  Future<void> _optimistic(
    String watchlistId,
    Emitter<WatchlistState> emit, {
    required Watchlist Function(Watchlist list) change,
    required Future<Result<void>> Function(Watchlist changed) write,
    WatchlistNotice? notice,
  }) async {
    final original = _listById(watchlistId);
    if (original == null) return;
    final changed = change(original);
    if (changed == original) return;
    _update(emit, (ready) {
      final shown = ready.withLists(
        _replace(ready.lists, changed),
        activeId: ready.activeId,
      );
      return notice == null ? shown : shown.withNotice(notice);
    });

    final result = await write(changed);
    if (result is Err<void>) {
      _update(
        emit,
        (ready) => ready.withLists(
          _replace(ready.lists, original),
          activeId: ready.activeId,
        ),
      );
    }
    _reportFailure(result, emit);
  }

  void _reportFailure(Result<Object?> result, Emitter<WatchlistState> emit) {
    if (result case Err(:final failure)) {
      final notice = WatchlistActionFailed(_asWatchlistFailure(failure));
      _update(emit, (ready) => ready.withNotice(notice));
    }
  }

  Future<void> _saveActive(String watchlistId) async {
    final saved = await _activeStore.writeActiveId(watchlistId);
    if (saved case Err(:final failure)) {
      // The choice still applies now; only the next launch may differ.
      AppLogger.info('Active watchlist not saved: $failure');
    }
  }

  /// Emits [next] of the current lists. A no-op unless lists are shown,
  /// e.g. if a retry started loading again while a write was running.
  void _update(
    Emitter<WatchlistState> emit,
    WatchlistReady Function(WatchlistReady ready) next,
  ) {
    if (state case final WatchlistReady ready) emit(next(ready));
  }

  Watchlist? _listById(String id) => switch (state) {
    WatchlistReady(:final lists) => lists.where((l) => l.id == id).firstOrNull,
    _ => null,
  };

  static List<Watchlist> _replace(List<Watchlist> lists, Watchlist updated) => [
    for (final list in lists)
      if (list.id == updated.id) updated else list,
  ];

  static String? _resolveActive(List<Watchlist> lists, String? wanted) =>
      lists.any((l) => l.id == wanted) ? wanted : lists.firstOrNull?.id;

  static WatchlistFailure _asWatchlistFailure(Failure failure) =>
      failure is WatchlistFailure ? failure : WatchlistStorageFailure(failure);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
