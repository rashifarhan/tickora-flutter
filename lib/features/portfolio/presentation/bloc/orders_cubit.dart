import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';
import 'package:tickora/features/portfolio/domain/entities/order_filter.dart';
import 'package:tickora/features/portfolio/domain/usecases/group_orders_by_day.dart';
import 'package:tickora/features/portfolio/presentation/bloc/orders_state.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// Follows the order history (newest first, as the ledger publishes it),
/// applies the side filter and splits the result by day.
///
/// "Today" and "Yesterday" are decided from [Clock] when the history or the
/// filter changes; nothing ticks here.
class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(
    this._repository, {
    required Clock clock,
    GroupOrdersByDay groupByDay = const GroupOrdersByDay(),
  }) : _clock = clock,
       _groupByDay = groupByDay,
       super(const OrdersLoading()) {
    _watchOrders();
  }

  final OrderHistoryRepository _repository;
  final Clock _clock;
  final GroupOrdersByDay _groupByDay;
  StreamSubscription<Result<List<TradeOrder>>>? _subscription;

  OrderFilter _filter = OrderFilter.all;

  /// Null until the ledger has answered, and after it failed.
  List<TradeOrder>? _orders;

  void filterChanged(OrderFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    _publish();
  }

  /// Subscribes to the ledger again after a failure.
  Future<void> retry() async {
    await _subscription?.cancel();
    if (isClosed) return;
    emit(const OrdersLoading());
    _watchOrders();
  }

  void _watchOrders() {
    _subscription = _repository.watchOrders().listen(
      _onOrders,
      onError: _onStreamError,
    );
  }

  void _onOrders(Result<List<TradeOrder>> result) {
    switch (result) {
      case Ok(:final value):
        _orders = value;
        _publish();
      case Err(:final failure):
        _fail(failure);
    }
  }

  // Errors are expected as Err values; this guards a broken implementation.
  void _onStreamError(Object error, StackTrace stackTrace) {
    AppLogger.error('Order history stream failed', error, stackTrace);
    _fail(StorageFailure(error));
  }

  void _fail(Failure failure) {
    _orders = null;
    emit(OrdersFailed(failure));
  }

  void _publish() {
    final orders = _orders;
    if (orders == null) return;
    if (orders.isEmpty) {
      emit(const OrdersEmpty());
      return;
    }
    final matching = orders.where(_filter.matches).toList();
    emit(
      OrdersLoaded(
        filter: _filter,
        orders: matching,
        days: _groupByDay(matching, now: _clock.now()),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
