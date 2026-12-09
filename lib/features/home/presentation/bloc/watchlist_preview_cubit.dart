import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/home/presentation/bloc/watchlist_preview_state.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/domain/repositories/active_watchlist_store.dart';
import 'package:tickora/features/watchlist/domain/repositories/watchlist_repository.dart';

/// Follows the committed watchlists and previews the active one.
///
/// The active list is the stored id if that list still exists, otherwise the
/// first list, the same rule the Watchlist tab applies.
class WatchlistPreviewCubit extends Cubit<WatchlistPreviewState> {
  WatchlistPreviewCubit({required this._repository, required this._activeStore})
    : super(const WatchlistPreviewLoading()) {
    _start();
  }

  /// How many stocks Home shows before "See all".
  static const int previewLimit = 5;

  final WatchlistRepository _repository;
  final ActiveWatchlistStore _activeStore;
  StreamSubscription<Result<List<Watchlist>>>? _subscription;

  /// Null until the repository has answered, and after it failed.
  List<Watchlist>? _lists;
  String? _storedActiveId;
  bool _activeIdRead = false;

  /// Reads the stored active list again, e.g. when Home comes back into view
  /// after the user switched lists on the Watchlist tab.
  Future<void> refreshActiveList() async {
    final result = await _activeStore.readActiveId();
    if (isClosed) return;
    _storedActiveId = switch (result) {
      Ok(:final value) => value,
      // Not knowing the last list is harmless: the first one is shown.
      Err() => null,
    };
    _activeIdRead = true;
    _publish();
  }

  /// Subscribes to the watchlists again after a failure.
  void retry() {
    if (isClosed) return;
    // Cancelling stops events at once; its cleanup need not hold up the
    // new subscription.
    unawaited(_subscription?.cancel());
    emit(const WatchlistPreviewLoading());
    _start();
  }

  void _start() {
    _lists = null;
    _subscription = _repository.watchWatchlists().listen(
      _onLists,
      onError: _onStreamError,
    );
    unawaited(refreshActiveList());
  }

  void _onLists(Result<List<Watchlist>> result) {
    switch (result) {
      case Ok(:final value):
        _lists = value;
        _publish();
      case Err(:final failure):
        _fail(failure);
    }
  }

  // Errors are expected as Err values; this guards a broken implementation.
  void _onStreamError(Object error, StackTrace stackTrace) {
    AppLogger.error('Watchlist preview stream failed', error, stackTrace);
    _fail(StorageFailure(error));
  }

  void _fail(Failure failure) {
    _lists = null;
    emit(WatchlistPreviewFailed(failure));
  }

  void _publish() {
    final lists = _lists;
    if (lists == null || !_activeIdRead) return;
    emit(_previewOf(_activeOf(lists)));
  }

  Watchlist? _activeOf(List<Watchlist> lists) {
    for (final list in lists) {
      if (list.id == _storedActiveId) return list;
    }
    return lists.firstOrNull;
  }

  static WatchlistPreviewState _previewOf(Watchlist? active) =>
      switch (active) {
        null => const WatchlistPreviewNoLists(),
        Watchlist(:final name, symbols: []) => WatchlistPreviewEmptyList(
          name: name,
        ),
        Watchlist(:final name, :final symbols) => WatchlistPreviewReady(
          name: name,
          symbols: symbols.take(previewLimit).toList(),
          totalCount: symbols.length,
        ),
      };

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
