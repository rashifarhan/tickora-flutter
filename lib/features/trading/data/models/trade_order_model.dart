import 'package:tickora/core/database/db_schema.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/trading/data/models/order_side_code.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// Maps `trade_order` rows to [TradeOrder] and back. Maps never leave the
/// data layer.
abstract final class TradeOrderModel {
  static Map<String, Object?> toRow(TradeOrder order) => {
    DbSchema.colId: order.id,
    DbSchema.colClientOrderId: order.clientOrderId,
    DbSchema.colSymbol: order.symbol,
    DbSchema.colSide: OrderSideCode.of(order.side),
    DbSchema.colQuantity: order.quantity,
    DbSchema.colPricePaise: order.price.paise,
    DbSchema.colValuePaise: order.value.paise,
    DbSchema.colRealizedPnlPaise: order.realizedPnl?.paise,
    DbSchema.colExecutedAt: order.executedAt.toUtc().millisecondsSinceEpoch,
  };

  /// Throws [FormatException] for a row the schema should never allow; the
  /// repository turns that into a storage failure.
  static TradeOrder fromRow(Map<String, Object?> row) {
    if (row case {
      DbSchema.colId: final String id,
      DbSchema.colClientOrderId: final String clientOrderId,
      DbSchema.colSymbol: final String symbol,
      DbSchema.colSide: final String sideCode,
      DbSchema.colQuantity: final int quantity,
      DbSchema.colPricePaise: final int pricePaise,
      DbSchema.colValuePaise: final int valuePaise,
      DbSchema.colRealizedPnlPaise: final int? realizedPnlPaise,
      DbSchema.colExecutedAt: final int executedAtMs,
    }) {
      final side = OrderSideCode.parse(sideCode);
      if (side != null) {
        return TradeOrder(
          id: id,
          clientOrderId: clientOrderId,
          symbol: symbol,
          side: side,
          quantity: quantity,
          price: Money(pricePaise),
          value: Money(valuePaise),
          realizedPnl: realizedPnlPaise == null
              ? null
              : Money(realizedPnlPaise),
          executedAt: DateTime.fromMillisecondsSinceEpoch(
            executedAtMs,
            isUtc: true,
          ),
        );
      }
    }
    throw const FormatException('Malformed trade_order row');
  }
}
