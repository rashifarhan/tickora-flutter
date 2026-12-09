import 'dart:async';

import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/trading/domain/entities/order_request.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';
import 'package:tickora/features/trading/domain/repositories/trading_repository.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';

/// An in-memory stand-in for the ledger, for bloc and widget tests that
/// need full control over balances, holdings and order outcomes.
final class FakeLedger
    implements TradingRepository, WalletRepository, HoldingsRepository {
  FakeLedger({
    Money balance = kStartingWallet,
    List<Holding> holdings = const [],
  }) : _balance = Ok(balance),
       _holdings = Ok(holdings);

  Result<Money> _balance;
  Result<List<Holding>> _holdings;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  /// Every request passed to [placeOrder], in order.
  final List<OrderRequest> requests = [];

  /// Decides each order's outcome. Defaults to a successful fill.
  Future<Result<TradeOrder>> Function(OrderRequest request) onPlaceOrder = (
    request,
  ) async => Ok(filled(request));

  static TradeOrder filled(OrderRequest request, {String id = 'order-1'}) =>
      TradeOrder(
        id: id,
        clientOrderId: request.clientOrderId,
        symbol: request.symbol,
        side: request.side,
        quantity: request.quantity,
        price: const Money(10000),
        value: Money(10000 * request.quantity),
        realizedPnl: request.side == OrderSide.sell ? const Money.zero() : null,
        executedAt: DateTime.utc(2026, 12, 9, 10),
      );

  void setBalance(Result<Money> balance) {
    _balance = balance;
    _changes.add(null);
  }

  void setHoldings(Result<List<Holding>> holdings) {
    _holdings = holdings;
    _changes.add(null);
  }

  @override
  Future<Result<TradeOrder>> placeOrder(OrderRequest request) {
    requests.add(request);
    return onPlaceOrder(request);
  }

  @override
  Stream<Result<Money>> watchBalance() => _watch(() => _balance);

  @override
  Stream<Result<List<Holding>>> watchHoldings() => _watch(() => _holdings);

  Stream<Result<T>> _watch<T>(Result<T> Function() current) =>
      Stream<Result<T>>.multi((controller) {
        controller.add(current());
        final subscription = _changes.stream.listen(
          (_) => controller.add(current()),
        );
        controller.onCancel = subscription.cancel;
      });

  Future<void> dispose() => _changes.close();
}
