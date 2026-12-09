import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// An executed order with consistent value; realized P&L only on sells.
TradeOrder buildOrder({
  required String id,
  String symbol = 'TCS',
  OrderSide side = OrderSide.buy,
  int quantity = 1,
  int pricePaise = 383935,
  int? realizedPnlPaise,
  DateTime? executedAt,
}) => TradeOrder(
  id: id,
  clientOrderId: 'client-$id',
  symbol: symbol,
  side: side,
  quantity: quantity,
  price: Money(pricePaise),
  value: Money(pricePaise * quantity),
  realizedPnl: side == OrderSide.sell ? Money(realizedPnlPaise ?? 0) : null,
  executedAt: executedAt ?? DateTime.utc(2026, 12, 9, 4, 30),
);
