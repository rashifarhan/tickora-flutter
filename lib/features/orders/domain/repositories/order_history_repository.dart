import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// Read side of the ledger's orders.
abstract interface class OrderHistoryRepository {
  /// Emits the executed orders, newest first, on listen and after every
  /// committed order. Errs with a `StorageFailure` if they cannot be read.
  Stream<Result<List<TradeOrder>>> watchOrders();

  /// Errs with `NotFoundFailure` for an unknown id.
  Future<Result<TradeOrder>> orderById(String id);

  /// Executed orders and rejected attempts together, newest first, on
  /// listen and after every commit or recorded rejection.
  Stream<Result<List<OrderHistoryEntry>>> watchHistory();

  /// Either kind of entry; errs with `NotFoundFailure` for an unknown id.
  Future<Result<OrderHistoryEntry>> entryById(String id);
}
