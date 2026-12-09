import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/home/domain/entities/account_summary.dart';
import 'package:tickora/features/home/presentation/bloc/account_summary_state.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/portfolio/domain/usecases/value_portfolio.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';

/// Combines the committed balance and holdings with the single market feed
/// and values the account from each snapshot in one pass.
///
/// An identical summary is not re-emitted, so a tick on a stock the user
/// does not hold rebuilds nothing.
class AccountSummaryCubit extends Cubit<AccountSummaryState> {
  AccountSummaryCubit({
    required this._walletRepository,
    required this._holdingsRepository,
    required MarketRepository marketRepository,
    required this._valuePortfolio,
    this._startingFunds = kStartingWallet,
  }) : _snapshot = marketRepository.snapshot,
       super(const AccountSummaryLoading()) {
    _marketSubscription = marketRepository.snapshots.listen(_onSnapshot);
    _watchLedger();
  }

  final WalletRepository _walletRepository;
  final HoldingsRepository _holdingsRepository;
  final ValuePortfolio _valuePortfolio;

  /// What the overall change is measured against.
  final Money _startingFunds;
  late final StreamSubscription<MarketSnapshot> _marketSubscription;
  StreamSubscription<Result<Money>>? _walletSubscription;
  StreamSubscription<Result<List<Holding>>>? _holdingsSubscription;

  MarketSnapshot _snapshot;

  /// Null until the ledger has answered, and after it failed.
  Money? _funds;
  List<Holding>? _holdings;

  /// Subscribes to the wallet and holdings again after a failure. The feed
  /// subscription is unaffected.
  void retry() {
    if (isClosed) return;
    // Cancelling stops events at once; its cleanup need not hold up the
    // new subscriptions.
    unawaited(_cancelLedger());
    emit(const AccountSummaryLoading());
    _watchLedger();
  }

  void _watchLedger() {
    _funds = null;
    _holdings = null;
    _walletSubscription = _walletRepository.watchBalance().listen(
      (result) => _onLedger(result, (funds) => _funds = funds),
      onError: _onStreamError,
    );
    _holdingsSubscription = _holdingsRepository.watchHoldings().listen(
      (result) => _onLedger(result, (holdings) => _holdings = holdings),
      onError: _onStreamError,
    );
  }

  void _onLedger<T>(Result<T> result, void Function(T value) store) {
    switch (result) {
      case Ok(:final value):
        store(value);
        _publish();
      case Err(:final failure):
        _fail(failure);
    }
  }

  // Errors are expected as Err values; this guards a broken implementation.
  void _onStreamError(Object error, StackTrace stackTrace) {
    AppLogger.error('Account summary stream failed', error, stackTrace);
    _fail(StorageFailure(error));
  }

  void _fail(Failure failure) {
    _funds = null;
    _holdings = null;
    emit(AccountSummaryFailed(failure));
  }

  void _onSnapshot(MarketSnapshot snapshot) {
    _snapshot = snapshot;
    _publish();
  }

  void _publish() {
    final funds = _funds;
    final holdings = _holdings;
    if (funds == null || holdings == null) return;
    emit(
      AccountSummaryReady(
        summary: AccountSummary.of(
          virtualFunds: funds,
          valuation: _valuePortfolio(holdings, _snapshot),
          startingFunds: _startingFunds,
        ),
        pricesPaused: !_snapshot.isLive,
      ),
    );
  }

  Future<void> _cancelLedger() async {
    await _walletSubscription?.cancel();
    await _holdingsSubscription?.cancel();
  }

  @override
  Future<void> close() async {
    await _marketSubscription.cancel();
    await _cancelLedger();
    await super.close();
  }
}
