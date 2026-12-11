import 'dart:async';

import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';

/// In-memory holdings that a test commits by hand, like the ledger does
/// after each order.
final class FakeHoldingsRepository implements HoldingsRepository {
  FakeHoldingsRepository([List<Holding> initial = const []])
    : _latest = Ok(List.unmodifiable(initial));

  final StreamController<Result<List<Holding>>> _changes =
      StreamController.broadcast();
  Result<List<Holding>> _latest;

  /// How many times a screen or cubit subscribed.
  int listenCount = 0;

  @override
  Stream<Result<List<Holding>>> watchHoldings() async* {
    listenCount++;
    yield _latest;
    yield* _changes.stream;
  }

  void commit(List<Holding> holdings) =>
      _publish(Ok(List.unmodifiable(holdings)));

  void fail(Failure failure) => _publish(Err(failure));

  void _publish(Result<List<Holding>> result) {
    _latest = result;
    _changes.add(result);
  }

  Future<void> dispose() => _changes.close();
}
