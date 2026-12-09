import 'package:tickora/features/portfolio/domain/entities/order_day.dart';
import 'package:tickora/features/portfolio/domain/entities/order_day_group.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// Splits an order history into local calendar days, newest day first, and
/// labels each day as today, yesterday or earlier relative to `now`.
///
/// Days are compared as local calendar dates, not as 24-hour spans, so an
/// order at 23:59 is "yesterday" one minute after midnight. Within a day the
/// incoming order is kept (the ledger publishes newest first).
final class GroupOrdersByDay {
  const GroupOrdersByDay();

  List<OrderDayGroup> call(
    Iterable<TradeOrder> orders, {
    required DateTime now,
  }) {
    final today = _localDateOf(now);
    // Built from date parts, so month and year boundaries roll over.
    final yesterday = DateTime(today.year, today.month, today.day - 1);

    final ordersByDate = <DateTime, List<TradeOrder>>{};
    for (final order in orders) {
      ordersByDate
          .putIfAbsent(_localDateOf(order.executedAt), () => [])
          .add(order);
    }

    return [
      for (final MapEntry(key: date, value: dayOrders) in ordersByDate.entries)
        OrderDayGroup(
          date: date,
          day: date == today
              ? OrderDay.today
              : date == yesterday
              ? OrderDay.yesterday
              : OrderDay.earlier,
          orders: dayOrders,
        ),
    ]..sort((a, b) => b.date.compareTo(a.date));
  }

  static DateTime _localDateOf(DateTime instant) {
    final local = instant.toLocal();
    return DateTime(local.year, local.month, local.day);
  }
}
