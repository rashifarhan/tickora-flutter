import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/trading/domain/entities/order_request.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// Executes simulated market orders against the local ledger.
abstract interface class TradingRepository {
  /// Executes [request] at the feed price captured at the moment of the
  /// call. Wallet, holding and order row change in one transaction, or not
  /// at all. Orders run one at a time.
  ///
  /// Errs with an `OrderFailure`; never throws.
  Future<Result<TradeOrder>> placeOrder(OrderRequest request);
}
