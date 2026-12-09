import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/portfolio/domain/entities/order_filter.dart';
import 'package:tickora/features/portfolio/presentation/bloc/orders_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/orders_state.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

import '../../fakes/fake_order_history_repository.dart';
import '../../fakes/order_builder.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeOrderHistoryRepository history;

  final sellNewest = buildOrder(
    id: 'o3',
    side: OrderSide.sell,
    executedAt: DateTime.utc(2026, 12, 9, 6),
  );
  final buyMiddle = buildOrder(
    id: 'o2',
    symbol: 'INFY',
    executedAt: DateTime.utc(2026, 12, 9, 5),
  );
  final buyOldest = buildOrder(id: 'o1', executedAt: DateTime.utc(2026, 12, 9));

  setUp(() => history = FakeOrderHistoryRepository());
  tearDown(() => history.dispose());

  OrdersCubit buildCubit() {
    final cubit = OrdersCubit(history);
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
      OrdersLoaded(filter: OrderFilter.sell, orders: const []),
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
