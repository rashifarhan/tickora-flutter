import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// Read side of the ledger's executed orders.
abstract interface class OrderHistoryRepository {
  /// Emits all orders, newest first, on listen and after every committed
  /// order. Errs with a `StorageFailure` if they cannot be read.
  Stream<Result<List<TradeOrder>>> watchOrders();

  /// Errs with `NotFoundFailure` for an unknown id.
  Future<Result<TradeOrder>> orderById(String id);
}
