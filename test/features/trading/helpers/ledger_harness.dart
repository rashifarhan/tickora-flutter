import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/database/app_database.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/trading/data/repositories/sqlite_ledger.dart';
import 'package:tickora/features/trading/domain/entities/order_request.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/rejection_reason.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/fake_market_repository.dart';
import '../../../helpers/test_database.dart';

/// A real ledger over the real schema (in-memory FFI SQLite) and a fake
/// market whose prices only move when a test says so.
final class LedgerHarness {
  LedgerHarness._(this.database, this.market, this.clock, this.ledger);

  static Future<LedgerHarness> open({String? path}) async {
    final clock = FakeClock();
    final database = path == null
        ? await openTestDatabase(clock: clock)
        : await openTestDatabase(path: path, clock: clock);
    final market = FakeMarketRepository();
    var nextOrderId = 0;
    final ledger = SqliteLedger(
      database: database,
      market: market,
      clock: clock,
      newId: () => 'order-${nextOrderId++}',
    );
    return LedgerHarness._(database, market, clock, ledger);
  }

  final AppDatabase database;
  final FakeMarketRepository market;
  final FakeClock clock;
  final SqliteLedger ledger;

  var _nextClientOrderId = 0;

  Future<void> close() async {
    await ledger.dispose();
    await market.dispose();
    await database.close();
  }

  OrderRequest request(String symbol, OrderSide side, int quantity) =>
      OrderRequest(
        clientOrderId: 'client-${_nextClientOrderId++}',
        symbol: symbol,
        side: side,
        quantity: quantity,
      );

  Future<Result<TradeOrder>> buy(String symbol, int quantity) =>
      ledger.placeOrder(request(symbol, OrderSide.buy, quantity));

  Future<Result<TradeOrder>> sell(String symbol, int quantity) =>
      ledger.placeOrder(request(symbol, OrderSide.sell, quantity));

  /// Buys at exactly [price] by moving the fake market first.
  Future<TradeOrder> buyAt(String symbol, int quantity, Money price) {
    market.setPrice(symbol, price);
    return buy(symbol, quantity).then(expectOk);
  }

  Future<TradeOrder> sellAt(String symbol, int quantity, Money price) {
    market.setPrice(symbol, price);
    return sell(symbol, quantity).then(expectOk);
  }

  Future<Money> balance() => ledger.watchBalance().first.then(expectOk);

  Future<List<Holding>> holdings() =>
      ledger.watchHoldings().first.then(expectOk);

  Future<Holding?> holdingOf(String symbol) async {
    for (final holding in await holdings()) {
      if (holding.symbol == symbol) return holding;
    }
    return null;
  }

  Future<List<TradeOrder>> orders() =>
      ledger.watchOrders().first.then(expectOk);

  Future<List<OrderHistoryEntry>> history() =>
      ledger.watchHistory().first.then(expectOk);
}

/// Records what a watch stream emits and lets a test wait for a number of
/// emissions without timers.
final class Recorder<T> {
  Recorder(Stream<Result<T>> stream) {
    _subscription = stream.listen(_onData);
  }

  final List<Result<T>> emitted = [];
  final List<(int, Completer<void>)> _waiters = [];
  StreamSubscription<Result<T>>? _subscription;

  List<T> get values => [for (final result in emitted) expectOk(result)];

  /// Completes once at least [count] values have arrived.
  Future<void> waitFor(int count) {
    if (emitted.length >= count) return Future.value();
    final completer = Completer<void>();
    _waiters.add((count, completer));
    return completer.future;
  }

  Future<void> cancel() async {
    await _subscription?.cancel();
  }

  void _onData(Result<T> result) {
    emitted.add(result);
    _waiters.removeWhere((waiter) {
      final (count, completer) = waiter;
      if (emitted.length < count) return false;
      completer.complete();
      return true;
    });
  }
}

T expectOk<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => fail('Expected Ok, got $failure'),
};

Failure expectErr<T>(Result<T> result) => switch (result) {
  Ok(:final value) => fail('Expected Err, got $value'),
  Err(:final failure) => failure,
};

/// The reason of a recorded rejection; fails for any other result.
RejectionReason expectRejected<T>(Result<T> result) =>
    switch (expectErr(result)) {
      OrderRejected(:final order) => order.reason,
      final other => fail('Expected OrderRejected, got $other'),
    };
