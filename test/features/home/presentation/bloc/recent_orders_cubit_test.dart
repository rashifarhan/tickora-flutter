import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/home/presentation/bloc/recent_orders_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/recent_orders_state.dart';

import '../../../portfolio/fakes/fake_order_history_repository.dart';
import '../../../portfolio/fakes/order_builder.dart';

/// Lets the fake streams deliver everything already added.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeOrderHistoryRepository history;

  setUp(() => history = FakeOrderHistoryRepository());
  tearDown(() => history.dispose());

  RecentOrdersCubit buildCubit() {
    final cubit = RecentOrdersCubit(history);
    addTearDown(cubit.close);
    return cubit;
  }

  List<String> idsOf(RecentOrdersCubit cubit) => switch (cubit.state) {
    RecentOrdersReady(:final orders) => [for (final o in orders) o.id],
    final other => fail('expected orders, got $other'),
  };

  test('no orders is the empty state', () async {
    final cubit = buildCubit();
    expect(cubit.state, const RecentOrdersLoading());

    await _settle();

    expect(cubit.state, const RecentOrdersEmpty());
  });

  test('keeps the three newest orders, newest first', () async {
    history.commit([for (var i = 5; i > 0; i--) buildOrder(id: 'o$i')]);
    final cubit = buildCubit();
    await _settle();

    expect(idsOf(cubit), ['o5', 'o4', 'o3']);
  });

  test('a committed order appears at the top', () async {
    history.commit([buildOrder(id: 'o1')]);
    final cubit = buildCubit();
    await _settle();

    history.commit([buildOrder(id: 'o2'), buildOrder(id: 'o1')]);
    await _settle();

    expect(idsOf(cubit), ['o2', 'o1']);
  });

  test('a failure shows an error, and retry recovers', () async {
    history.fail(StorageFailure(Exception('locked')));
    final cubit = buildCubit();
    await _settle();
    expect(cubit.state, isA<RecentOrdersFailed>());

    history.commit([buildOrder(id: 'o1')]);
    await cubit.retry();
    expect(cubit.state, const RecentOrdersLoading());
    await _settle();

    expect(idsOf(cubit), ['o1']);
  });
}
