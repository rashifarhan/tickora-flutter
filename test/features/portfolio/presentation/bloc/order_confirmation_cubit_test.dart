import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/portfolio/presentation/bloc/order_confirmation_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/order_confirmation_state.dart';

import '../../fakes/fake_order_history_repository.dart';
import '../../fakes/order_builder.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeOrderHistoryRepository history;
  final order = buildOrder(id: 'order-1', quantity: 3, pricePaise: 24575);

  setUp(() => history = FakeOrderHistoryRepository([order]));
  tearDown(() => history.dispose());

  OrderConfirmationCubit buildCubit(String orderId) {
    final cubit = OrderConfirmationCubit(orderId: orderId, repository: history);
    addTearDown(cubit.close);
    return cubit;
  }

  test('reads the order by id from the ledger', () async {
    final cubit = buildCubit('order-1');
    expect(cubit.state, const OrderConfirmationLoading());
    await _settle();

    expect(cubit.state, OrderConfirmationLoaded(ExecutedEntry(order)));
  });

  test('an unknown id is reported as not found', () async {
    final cubit = buildCubit('missing');
    await _settle();

    expect(cubit.state, const OrderConfirmationNotFound());
  });

  test('a storage failure can be retried', () async {
    history.lookupFailure = const StorageFailure('disk');
    final cubit = buildCubit('order-1');
    await _settle();
    expect(cubit.state, const OrderConfirmationFailed(StorageFailure('disk')));

    history.lookupFailure = null;
    await cubit.load();

    expect(cubit.state, OrderConfirmationLoaded(ExecutedEntry(order)));
  });
}
