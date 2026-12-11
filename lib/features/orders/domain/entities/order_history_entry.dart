import 'package:equatable/equatable.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/rejected_order.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// One line of the order history: an executed order or a rejected attempt.
sealed class OrderHistoryEntry extends Equatable {
  const OrderHistoryEntry();

  String get id;
  String get symbol;
  OrderSide get side;
  int get quantity;

  /// When it executed or was rejected, UTC.
  DateTime get at;
}

final class ExecutedEntry extends OrderHistoryEntry {
  const ExecutedEntry(this.order);

  final TradeOrder order;

  @override
  String get id => order.id;
  @override
  String get symbol => order.symbol;
  @override
  OrderSide get side => order.side;
  @override
  int get quantity => order.quantity;
  @override
  DateTime get at => order.executedAt;

  @override
  List<Object> get props => [order];
}

final class RejectedEntry extends OrderHistoryEntry {
  const RejectedEntry(this.order);

  final RejectedOrder order;

  @override
  String get id => order.id;
  @override
  String get symbol => order.symbol;
  @override
  OrderSide get side => order.side;
  @override
  int get quantity => order.quantity;
  @override
  DateTime get at => order.rejectedAt;

  @override
  List<Object> get props => [order];
}
