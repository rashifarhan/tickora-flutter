import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/home/domain/entities/home_audience.dart';
import 'package:tickora/features/home/domain/repositories/home_guidance_store.dart';
import 'package:tickora/features/home/presentation/bloc/home_guidance_state.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';

/// Decides whether Home greets a first-time user and whether the welcome
/// card is still shown.
///
/// Guidance has no error screen of its own. If the dismissal flag cannot be
/// read, the card shows (it only explains the simulation). If the ledger
/// cannot be read, Home treats the user as returning so the summary leads
/// and shows its own error with a retry.
class HomeGuidanceCubit extends Cubit<HomeGuidanceState> {
  HomeGuidanceCubit({
    required this._store,
    required HoldingsRepository holdingsRepository,
    required OrderHistoryRepository orderHistoryRepository,
  }) : super(const HomeGuidanceLoading()) {
    _holdingsSubscription = holdingsRepository.watchHoldings().listen((result) {
      _hasHoldings = _hasActivity(result);
      _publish();
    }, onError: _onStreamError);
    _ordersSubscription = orderHistoryRepository.watchOrders().listen((result) {
      _hasOrders = _hasActivity(result);
      _publish();
    }, onError: _onStreamError);
    unawaited(_readDismissed());
  }

  final HomeGuidanceStore _store;
  late final StreamSubscription<Result<List<Object>>> _holdingsSubscription;
  late final StreamSubscription<Result<List<Object>>> _ordersSubscription;

  /// Null until each source has answered.
  bool? _welcomeDismissed;
  bool? _hasHoldings;
  bool? _hasOrders;

  /// Hides the welcome card now and remembers it. If saving fails the card
  /// stays hidden for this session and may return after a restart.
  Future<void> welcomeDismissed() async {
    _welcomeDismissed = true;
    _publish();
    final saved = await _store.dismissWelcome();
    if (saved case Err(:final failure)) {
      AppLogger.info('Welcome dismissal not saved: $failure');
    }
  }

  Future<void> _readDismissed() async {
    final result = await _store.readWelcomeDismissed();
    if (isClosed) return;
    // A dismissal made while reading wins over the stored value.
    _welcomeDismissed ??= switch (result) {
      Ok(:final value) => value,
      Err() => false,
    };
    _publish();
  }

  static bool _hasActivity(Result<List<Object>> result) => switch (result) {
    Ok(:final value) => value.isNotEmpty,
    // Unknown history: lead with the summary, which reports the error.
    Err() => true,
  };

  // Errors are expected as Err values; this guards a broken implementation.
  void _onStreamError(Object error, StackTrace stackTrace) {
    AppLogger.error('Home guidance stream failed', error, stackTrace);
    _hasHoldings ??= true;
    _hasOrders ??= true;
    _publish();
  }

  void _publish() {
    final dismissed = _welcomeDismissed;
    final hasHoldings = _hasHoldings;
    final hasOrders = _hasOrders;
    if (dismissed == null || hasHoldings == null || hasOrders == null) return;
    emit(
      HomeGuidanceReady(
        audience: HomeAudience.of(
          hasHoldings: hasHoldings,
          hasOrders: hasOrders,
        ),
        showWelcome: !dismissed,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _holdingsSubscription.cancel();
    await _ordersSubscription.cancel();
    await super.close();
  }
}
