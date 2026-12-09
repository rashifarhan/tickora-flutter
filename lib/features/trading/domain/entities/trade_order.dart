import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

/// An executed simulated order, as recorded in the ledger.
final class TradeOrder extends Equatable {
  const TradeOrder({
    required this.id,
    required this.clientOrderId,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.value,
    required this.realizedPnl,
    required this.executedAt,
  });

  final String id;
  final String clientOrderId;
  final String symbol;
  final OrderSide side;
  final int quantity;

  /// Execution price per share, captured from the feed at submission.
  final Money price;

  /// `price × quantity`.
  final Money value;

  /// Sells only: proceeds minus the cost basis removed. Null for buys.
  final Money? realizedPnl;

  /// UTC.
  final DateTime executedAt;

  @override
  List<Object?> get props => [
    id,
    clientOrderId,
    symbol,
    side,
    quantity,
    price,
    value,
    realizedPnl,
    executedAt,
  ];
}
