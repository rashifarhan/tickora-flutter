import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/portfolio/presentation/bloc/virtual_funds_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/virtual_funds_state.dart';

import '../../fakes/fake_wallet_repository.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeWalletRepository wallet;

  setUp(() => wallet = FakeWalletRepository());
  tearDown(() => wallet.dispose());

  test('follows the committed balance', () async {
    final cubit = VirtualFundsCubit(wallet);
    addTearDown(cubit.close);
    expect(cubit.state, const VirtualFundsLoading());
    await _settle();
    expect(cubit.state, const VirtualFundsLoaded(Money(10000000)));

    wallet.commit(const Money(9926275));
    await _settle();

    expect(cubit.state, const VirtualFundsLoaded(Money(9926275)));
  });

  test('reports a wallet read failure', () async {
    wallet.fail(const StorageFailure('disk'));
    final cubit = VirtualFundsCubit(wallet);
    addTearDown(cubit.close);
    await _settle();

    expect(cubit.state, const VirtualFundsFailed(StorageFailure('disk')));
  });
}
