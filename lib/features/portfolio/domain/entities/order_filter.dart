import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// Which orders the history shows.
enum OrderFilter {
  all,
  buy,
  sell;

  bool matches(TradeOrder order) => switch (this) {
    OrderFilter.all => true,
    OrderFilter.buy => order.side == OrderSide.buy,
    OrderFilter.sell => order.side == OrderSide.sell,
  };
}
