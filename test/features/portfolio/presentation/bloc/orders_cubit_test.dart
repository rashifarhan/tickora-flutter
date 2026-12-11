import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/portfolio/domain/entities/order_day.dart';
import 'package:tickora/features/portfolio/domain/entities/order_filter.dart';
import 'package:tickora/features/portfolio/presentation/bloc/orders_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/orders_state.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

import '../../../../helpers/fake_clock.dart';
import '../../fakes/fake_order_history_repository.dart';
import '../../fakes/order_builder.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

// Local times converted to UTC, so day grouping does not depend on the
// machine's time zone.
final DateTime _now = DateTime(2026, 12, 9, 12).toUtc();
DateTime _localUtc(int day, int hour) => DateTime(2026, 12, day, hour).toUtc();

void main() {
  late FakeOrderHistoryRepository history;

  final sellNewest = buildOrder(
    id: 'o3',
    side: OrderSide.sell,
    executedAt: _localUtc(9, 11),
  );
  final buyMiddle = buildOrder(
    id: 'o2',
    symbol: 'INFY',
    executedAt: _localUtc(9, 10),
  );
  final buyOldest = buildOrder(id: 'o1', executedAt: _localUtc(8, 15));

  setUp(() => history = FakeOrderHistoryRepository());
  tearDown(() => history.dispose());

  OrdersCubit buildCubit() {
    final cubit = OrdersCubit(history, clock: FakeClock(_now));
    addTearDown(cubit.close);
    return cubit;
  }

  List<String> ids(OrdersState state) =>
      (state as OrdersLoaded).orders.map((order) => order.id).toList();

  test('no orders gives the empty state', () async {
    final cubit = buildCubit();
    expect(cubit.state, const OrdersLoading());
    await _settle();

    expect(cubit.state, const OrdersEmpty());
  });

  test('shows every order newest first', () async {
    history.commit([sellNewest, buyMiddle, buyOldest]);
    final cubit = buildCubit();
    await _settle();

    expect(ids(cubit.state), ['o3', 'o2', 'o1']);
    expect((cubit.state as OrdersLoaded).filter, OrderFilter.all);
  });

  test('splits the history into today and yesterday', () async {
    history.commit([sellNewest, buyMiddle, buyOldest]);
    final cubit = buildCubit();
    await _settle();

    final days = (cubit.state as OrdersLoaded).days;
    expect(days.map((group) => group.day), [
      OrderDay.today,
      OrderDay.yesterday,
    ]);
    expect(days.first.orders.map((order) => order.id), ['o3', 'o2']);
    expect(days.last.orders.map((order) => order.id), ['o1']);
  });

  test('day groups follow the filter', () async {
    history.commit([sellNewest, buyMiddle, buyOldest]);
    final cubit = buildCubit()..filterChanged(OrderFilter.sell);
    await _settle();

    final days = (cubit.state as OrdersLoaded).days;
    expect(days.single.day, OrderDay.today);
    expect(days.single.orders.map((order) => order.id), ['o3']);
  });

  test('the buy and sell filters keep newest first', () async {
    history.commit([sellNewest, buyMiddle, buyOldest]);
    final cubit = buildCubit()..filterChanged(OrderFilter.buy);
    await _settle();
    expect(ids(cubit.state), ['o2', 'o1']);

    cubit.filterChanged(OrderFilter.sell);
    expect(ids(cubit.state), ['o3']);

    cubit.filterChanged(OrderFilter.all);
    expect(ids(cubit.state), ['o3', 'o2', 'o1']);
  });

  test('a filter with no match is loaded with no rows, not empty', () async {
    history.commit([buyOldest]);
    final cubit = buildCubit();
    await _settle();

    cubit.filterChanged(OrderFilter.sell);

    expect(
      cubit.state,
      OrdersLoaded(filter: OrderFilter.sell, orders: const [], days: const []),
    );
  });

  test('a new order appears and the filter is kept', () async {
    history.commit([buyOldest]);
    final cubit = buildCubit()..filterChanged(OrderFilter.sell);
    await _settle();

    history.commit([sellNewest, buyOldest]);
    await _settle();

    expect(ids(cubit.state), ['o3']);
  });

  test('a ledger failure shows the error, and retry recovers', () async {
    history.fail(const StorageFailure('disk'));
    final cubit = buildCubit();
    await _settle();
    expect(cubit.state, const OrdersFailed(StorageFailure('disk')));

    history.commit([buyOldest]);
    await cubit.retry();
    await _settle();

    expect(ids(cubit.state), ['o1']);
  });
}
