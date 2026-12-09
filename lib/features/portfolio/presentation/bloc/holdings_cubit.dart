import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/entities/holdings_sort.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/portfolio/domain/usecases/value_portfolio.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_state.dart';

/// Combines committed holdings with the single market feed and revalues the
/// whole portfolio from each snapshot, so rows and totals always agree.
///
/// Identical valuations are not re-emitted, and rows select their own entry,
/// so a tick rebuilds only the rows whose figures changed.
class HoldingsCubit extends Cubit<HoldingsState> {
  HoldingsCubit({
    required this._holdingsRepository,
    required MarketRepository marketRepository,
    required this._valuePortfolio,
  }) : _snapshot = marketRepository.snapshot,
       super(const HoldingsLoading()) {
    _marketSubscription = marketRepository.snapshots.listen(_onSnapshot);
    _watchHoldings();
  }

  final HoldingsRepository _holdingsRepository;
  final ValuePortfolio _valuePortfolio;
  late final StreamSubscription<MarketSnapshot> _marketSubscription;
  StreamSubscription<Result<List<Holding>>>? _holdingsSubscription;

  MarketSnapshot _snapshot;
  HoldingsSort _sort = HoldingsSort.pnl;

  /// Null until the ledger has answered, and after it failed.
  List<Holding>? _holdings;

  void sortChanged(HoldingsSort sort) {
    if (sort == _sort) return;
    _sort = sort;
    _revalue();
  }

  /// Subscribes to the ledger again after a failure.
  Future<void> retry() async {
    await _holdingsSubscription?.cancel();
    if (isClosed) return;
    emit(const HoldingsLoading());
    _watchHoldings();
  }

  void _watchHoldings() {
    _holdingsSubscription = _holdingsRepository.watchHoldings().listen(
      _onHoldings,
      onError: _onStreamError,
    );
  }

  void _onHoldings(Result<List<Holding>> result) {
    switch (result) {
      case Ok(:final value):
        _holdings = value;
        _revalue();
      case Err(:final failure):
        _fail(failure);
    }
  }

  // The repository contract says errors arrive as Err values; this only
  // guards against a broken implementation taking the screen down.
  void _onStreamError(Object error, StackTrace stackTrace) {
    AppLogger.error('Holdings stream failed', error, stackTrace);
    _fail(StorageFailure(error));
  }

  void _fail(Failure failure) {
    _holdings = null;
    emit(HoldingsFailed(failure));
  }

  void _onSnapshot(MarketSnapshot snapshot) {
    _snapshot = snapshot;
    _revalue();
  }

  void _revalue() {
    final holdings = _holdings;
    if (holdings == null) return;
    if (holdings.isEmpty) {
      emit(const HoldingsEmpty());
      return;
    }
    emit(
      HoldingsLoaded(
        sort: _sort,
        valuation: _valuePortfolio(holdings, _snapshot, sort: _sort),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _marketSubscription.cancel();
    await _holdingsSubscription?.cancel();
    await super.close();
  }
}
