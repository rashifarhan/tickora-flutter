import 'dart:async';

import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';

/// In-memory virtual-funds balance, committed by the test.
final class FakeWalletRepository implements WalletRepository {
  FakeWalletRepository([Money initial = const Money(10000000)])
    : _latest = Ok(initial);

  final StreamController<Result<Money>> _changes = StreamController.broadcast();
  Result<Money> _latest;

  @override
  Stream<Result<Money>> watchBalance() async* {
    yield _latest;
    yield* _changes.stream;
  }

  void commit(Money balance) => _publish(Ok(balance));

  void fail(Failure failure) => _publish(Err(failure));

  void _publish(Result<Money> result) {
    _latest = result;
    _changes.add(result);
  }

  Future<void> dispose() => _changes.close();
}
