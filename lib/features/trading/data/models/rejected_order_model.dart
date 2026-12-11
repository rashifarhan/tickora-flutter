import 'package:tickora/core/database/db_schema.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/trading/data/models/order_side_code.dart';
import 'package:tickora/features/trading/domain/entities/rejected_order.dart';
import 'package:tickora/features/trading/domain/entities/rejection_reason.dart';

/// Maps `rejected_order` rows to [RejectedOrder] and back.
abstract final class RejectedOrderModel {
  static Map<String, Object?> toRow(RejectedOrder order) => {
    DbSchema.colId: order.id,
    DbSchema.colClientOrderId: order.clientOrderId,
    DbSchema.colSymbol: order.symbol,
    DbSchema.colSide: OrderSideCode.of(order.side),
    DbSchema.colQuantity: order.quantity,
    DbSchema.colPricePaise: order.price?.paise,
    ..._reasonColumns(order.reason),
    DbSchema.colRejectedAt: order.rejectedAt.toUtc().millisecondsSinceEpoch,
  };

  static Map<String, Object?> _reasonColumns(RejectionReason reason) =>
      switch (reason) {
        NotEnoughFunds(:final required, :final available) => {
          DbSchema.colReason: DbSchema.reasonNotEnoughFunds,
          DbSchema.colRequiredPaise: required.paise,
          DbSchema.colAvailablePaise: available.paise,
        },
        NotEnoughShares(:final held) => {
          DbSchema.colReason: DbSchema.reasonNotEnoughShares,
          DbSchema.colHeldQuantity: held,
        },
        MarketWasPaused() => {DbSchema.colReason: DbSchema.reasonMarketPaused},
      };

  /// Throws [FormatException] for a row the schema should never allow; the
  /// repository turns that into a storage failure.
  static RejectedOrder fromRow(Map<String, Object?> row) {
    if (row case {
      DbSchema.colId: final String id,
      DbSchema.colClientOrderId: final String clientOrderId,
      DbSchema.colSymbol: final String symbol,
      DbSchema.colSide: final String sideCode,
      DbSchema.colQuantity: final int quantity,
      DbSchema.colPricePaise: final int? pricePaise,
      DbSchema.colRejectedAt: final int rejectedAtMs,
    }) {
      final side = OrderSideCode.parse(sideCode);
      final reason = _reasonOf(row);
      if (side != null && reason != null) {
        return RejectedOrder(
          id: id,
          clientOrderId: clientOrderId,
          symbol: symbol,
          side: side,
          quantity: quantity,
          price: pricePaise == null ? null : Money(pricePaise),
          reason: reason,
          rejectedAt: DateTime.fromMillisecondsSinceEpoch(
            rejectedAtMs,
            isUtc: true,
          ),
        );
      }
    }
    throw const FormatException('Malformed rejected_order row');
  }

  static RejectionReason? _reasonOf(Map<String, Object?> row) => switch (row) {
    {
      DbSchema.colReason: DbSchema.reasonNotEnoughFunds,
      DbSchema.colRequiredPaise: final int required,
      DbSchema.colAvailablePaise: final int available,
    } =>
      NotEnoughFunds(required: Money(required), available: Money(available)),
    {
      DbSchema.colReason: DbSchema.reasonNotEnoughShares,
      DbSchema.colHeldQuantity: final int held,
    } =>
      NotEnoughShares(held: held),
    {DbSchema.colReason: DbSchema.reasonMarketPaused} =>
      const MarketWasPaused(),
    _ => null,
  };
}
