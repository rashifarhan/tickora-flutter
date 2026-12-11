import 'dart:async';

import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';
import 'package:tickora/features/trading/domain/entities/rejected_order.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// In-memory order history, newest first, committed by the test.
final class FakeOrderHistoryRepository implements OrderHistoryRepository {
  FakeOrderHistoryRepository([List<TradeOrder> initial = const []])
    : _latest = Ok(List.unmodifiable(initial));

  final StreamController<Result<List<TradeOrder>>> _changes =
      StreamController.broadcast();
  Result<List<TradeOrder>> _latest;

  /// When set, [orderById] errs with this instead of looking the id up.
  Failure? lookupFailure;

  @override
  Stream<Result<List<TradeOrder>>> watchOrders() async* {
    yield _latest;
    yield* _changes.stream;
  }

  @override
  Future<Result<TradeOrder>> orderById(String id) async {
    final failure = lookupFailure;
    if (failure != null) return Err(failure);
    final orders = switch (_latest) {
      Ok(:final value) => value,
      Err() => const <TradeOrder>[],
    };
    for (final order in orders) {
      if (order.id == id) return Ok(order);
    }
    return Err(NotFoundFailure(id));
  }

  /// Rejected attempts, newest first; merged into [watchHistory].
  List<RejectedOrder> rejected = const [];

  @override
  Stream<Result<List<OrderHistoryEntry>>> watchHistory() async* {
    yield _history(_latest);
    yield* _changes.stream.map(_history);
  }

  @override
  Future<Result<OrderHistoryEntry>> entryById(String id) async {
    final failure = lookupFailure;
    if (failure != null) return Err(failure);
    final history = _history(_latest);
    if (history case Ok(:final value)) {
      for (final entry in value) {
        if (entry.id == id) return Ok(entry);
      }
    }
    return Err(NotFoundFailure(id));
  }

  Result<List<OrderHistoryEntry>> _history(Result<List<TradeOrder>> orders) =>
      switch (orders) {
        Ok(:final value) => Ok(
          List.unmodifiable(
            <OrderHistoryEntry>[
              ...value.map(ExecutedEntry.new),
              ...rejected.map(RejectedEntry.new),
            ]..sort((a, b) => b.at.compareTo(a.at)),
          ),
        ),
        Err(:final failure) => Err(failure),
      };

  /// [orders] must be newest first, as the ledger publishes them.
  void commit(List<TradeOrder> orders) =>
      _publish(Ok(List.unmodifiable(orders)));

  void fail(Failure failure) => _publish(Err(failure));

  void _publish(Result<List<TradeOrder>> result) {
    _latest = result;
    _changes.add(result);
  }

  Future<void> dispose() => _changes.close();
}
