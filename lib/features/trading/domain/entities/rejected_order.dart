import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/rejection_reason.dart';

/// An order the ledger refused. Recording it changed no balance, holding or
/// executed order.
final class RejectedOrder extends Equatable {
  const RejectedOrder({
    required this.id,
    required this.clientOrderId,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.reason,
    required this.rejectedAt,
  });

  final String id;
  final String clientOrderId;
  final String symbol;
  final OrderSide side;
  final int quantity;

  /// The price it would have executed at; null when the market was paused.
  final Money? price;

  final RejectionReason reason;

  /// UTC.
  final DateTime rejectedAt;

  @override
  List<Object?> get props => [
    id,
    clientOrderId,
    symbol,
    side,
    quantity,
    price,
    reason,
    rejectedAt,
  ];
}
