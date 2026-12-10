import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

/// Which orders the history shows. Executed and rejected entries are
/// filtered alike, by side.
enum OrderFilter {
  all,
  buy,
  sell;

  bool matches(OrderHistoryEntry entry) => switch (this) {
    OrderFilter.all => true,
    OrderFilter.buy => entry.side == OrderSide.buy,
    OrderFilter.sell => entry.side == OrderSide.sell,
  };
}
