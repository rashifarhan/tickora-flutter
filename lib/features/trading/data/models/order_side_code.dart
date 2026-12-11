import 'package:tickora/features/trading/domain/entities/order_side.dart';

/// The `side` column values. They match the schema's CHECK constraint.
abstract final class OrderSideCode {
  static const String buy = 'BUY';
  static const String sell = 'SELL';

  static String of(OrderSide side) => switch (side) {
    OrderSide.buy => buy,
    OrderSide.sell => sell,
  };

  /// Null for a value the schema would never store.
  static OrderSide? parse(String code) => switch (code) {
    buy => OrderSide.buy,
    sell => OrderSide.sell,
    _ => null,
  };
}
