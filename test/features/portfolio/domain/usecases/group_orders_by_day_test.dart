import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/portfolio/domain/entities/order_day.dart';
import 'package:tickora/features/portfolio/domain/entities/order_day_group.dart';
import 'package:tickora/features/portfolio/domain/usecases/group_orders_by_day.dart';

import '../../fakes/order_builder.dart';

/// An order executed at a local wall-clock time. Orders store UTC, so
/// converting here keeps the test independent of the machine's time zone.
OrderHistoryEntry _orderAt(String id, DateTime localTime) =>
    ExecutedEntry(buildOrder(id: id, executedAt: localTime.toUtc()));

/// Each group as `day: id, id`, so expectations compare by value.
List<String> _summary(List<OrderDayGroup> groups) => [
  for (final group in groups)
    '${group.day.name}: ${group.orders.map((order) => order.id).join(', ')}',
];

void main() {
  const groupByDay = GroupOrdersByDay();

  test('no orders gives no groups', () {
    expect(groupByDay(const [], now: DateTime(2026, 12, 9, 12)), isEmpty);
  });

  test('orders on the same local date share one group in their order', () {
    final groups = groupByDay([
      _orderAt('late', DateTime(2026, 12, 9, 18)),
      _orderAt('early', DateTime(2026, 12, 9, 9)),
    ], now: DateTime(2026, 12, 9, 20));

    expect(_summary(groups), ['today: late, early']);
    expect(groups.single.date, DateTime(2026, 12, 9));
  });

  test('one minute after midnight, an order at 23:59 is yesterday', () {
    final groups = groupByDay([
      _orderAt('after', DateTime(2026, 12, 9, 0, 0, 30)),
      _orderAt('before', DateTime(2026, 12, 8, 23, 59)),
    ], now: DateTime(2026, 12, 9, 0, 1));

    expect(_summary(groups), ['today: after', 'yesterday: before']);
  });

  test('an order at exactly midnight belongs to the new day', () {
    final groups = groupByDay([
      _orderAt('midnight', DateTime(2026, 12, 9)),
      _orderAt('last', DateTime(2026, 12, 8, 23, 59, 59, 999)),
    ], now: DateTime(2026, 12, 9));

    expect(_summary(groups), ['today: midnight', 'yesterday: last']);
  });

  test('two calendar days ago is an earlier date, not yesterday', () {
    final groups = groupByDay([
      _orderAt('old', DateTime(2026, 12, 7, 23, 59)),
    ], now: DateTime(2026, 12, 9, 0, 1));

    expect(groups.single.day, OrderDay.earlier);
    expect(groups.single.date, DateTime(2026, 12, 7));
  });

  test('yesterday rolls over a month and a year boundary', () {
    final groups = groupByDay([
      _orderAt('newYear', DateTime(2027)),
      _orderAt('newYearsEve', DateTime(2026, 12, 31, 23, 59)),
      _orderAt('dec30', DateTime(2026, 12, 30, 12)),
    ], now: DateTime(2027, 1, 1, 0, 5));

    expect(_summary(groups), [
      'today: newYear',
      'yesterday: newYearsEve',
      'earlier: dec30',
    ]);
  });

  test('a UTC clock reading is compared as a local date', () {
    final now = DateTime(2026, 12, 9, 0, 1);

    final groups = groupByDay([
      _orderAt('before', DateTime(2026, 12, 8, 23, 59)),
    ], now: now.toUtc());

    expect(groups.single.day, OrderDay.yesterday);
  });

  test('days are newest first even if the input is not', () {
    final groups = groupByDay([
      _orderAt('a', DateTime(2026, 12, 7, 10)),
      _orderAt('b', DateTime(2026, 12, 9, 10)),
      _orderAt('c', DateTime(2026, 12, 7, 9)),
    ], now: DateTime(2026, 12, 9, 12));

    expect(_summary(groups), ['today: b', 'earlier: a, c']);
  });

  test('a rejected attempt is grouped by when it was rejected', () {
    final groups = groupByDay([
      _orderAt('bought', DateTime(2026, 12, 9, 18)),
      RejectedEntry(
        buildRejected(
          id: 'refused',
          rejectedAt: DateTime(2026, 12, 8, 9).toUtc(),
        ),
      ),
    ], now: DateTime(2026, 12, 9, 20));

    expect(_summary(groups), ['today: bought', 'yesterday: refused']);
  });
}
