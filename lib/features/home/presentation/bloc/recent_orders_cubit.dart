import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/home/presentation/bloc/recent_orders_state.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';

/// Follows the order history (newest first, as the ledger publishes it) and
/// keeps the latest few. Changes only when an order commits, never on a tick.
class RecentOrdersCubit extends Cubit<RecentOrdersState> {
  RecentOrdersCubit(this._repository) : super(const RecentOrdersLoading()) {
    _watchOrders();
  }

  /// How many orders Home shows before "See all".
  static const int limit = 3;

  final OrderHistoryRepository _repository;
  StreamSubscription<Result<List<OrderHistoryEntry>>>? _subscription;

  /// Subscribes to the order history again after a failure.
  void retry() {
    if (isClosed) return;
    // Cancelling stops events at once; its cleanup need not hold up the
    // new subscription.
    unawaited(_subscription?.cancel());
    emit(const RecentOrdersLoading());
    _watchOrders();
  }

  void _watchOrders() {
    _subscription = _repository.watchHistory().listen(
      _onOrders,
      onError: _onStreamError,
    );
  }

  void _onOrders(Result<List<OrderHistoryEntry>> result) =>
      emit(switch (result) {
        Ok(value: []) => const RecentOrdersEmpty(),
        Ok(:final value) => RecentOrdersReady(value.take(limit).toList()),
        Err(:final failure) => RecentOrdersFailed(failure),
      });

  // Errors are expected as Err values; this guards a broken implementation.
  void _onStreamError(Object error, StackTrace stackTrace) {
    AppLogger.error('Recent orders stream failed', error, stackTrace);
    emit(RecentOrdersFailed(StorageFailure(error)));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
