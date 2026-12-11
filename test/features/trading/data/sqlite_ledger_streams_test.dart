import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';

import '../helpers/ledger_harness.dart';

/// The read side: watch streams and lookup by id.
void main() {
  late LedgerHarness h;

  setUp(() async => h = await LedgerHarness.open());
  tearDown(() => h.close());

  test('watchBalance emits on listen and again after each commit', () async {
    final balances = Recorder(h.ledger.watchBalance());
    addTearDown(balances.cancel);
    await balances.waitFor(1);

    await h.buyAt('ITC', 1, const Money(45535));
    await balances.waitFor(2);

    expect(balances.values, [
      kStartingWallet,
      Money(kStartingWallet.paise - 45535),
    ]);
  });

  test('a rejected order notifies no watcher', () async {
    final balances = Recorder(h.ledger.watchBalance());
    addTearDown(balances.cancel);
    await balances.waitFor(1);

    await h.sell('ITC', 1); // rejected: nothing held
    await h.buyAt('ITC', 1, const Money(45535));
    await balances.waitFor(2);

    // Only the committed buy produced a second value.
    expect(balances.values, [
      kStartingWallet,
      Money(kStartingWallet.paise - 45535),
    ]);
  });

  test('watchHoldings lists holdings sorted by symbol', () async {
    await h.buyAt('TCS', 1, const Money(383935));
    await h.buyAt('INFY', 2, const Money(172775));
    await h.buyAt('ITC', 3, const Money(45535));

    expect(await h.holdings(), const [
      Holding(symbol: 'INFY', quantity: 2, costBasis: Money(345550)),
      Holding(symbol: 'ITC', quantity: 3, costBasis: Money(136605)),
      Holding(symbol: 'TCS', quantity: 1, costBasis: Money(383935)),
    ]);
  });

  test(
    'watchOrders lists orders newest first, with ties by insert order',
    () async {
      final first = await h.buyAt('TCS', 1, const Money(383935));
      final sameMillisecond = await h.buyAt('INFY', 1, const Money(172775));
      h.clock.advance(const Duration(seconds: 1));
      final latest = await h.sellAt('TCS', 1, const Money(384000));

      expect(await h.orders(), [latest, sameMillisecond, first]);
      expect(latest.executedAt, DateTime.utc(2026, 12, 9, 9, 15, 1));
      expect(latest.executedAt.isUtc, isTrue);
    },
  );

  test('every watcher sees the same committed state after an order', () async {
    final balances = Recorder(h.ledger.watchBalance());
    final holdings = Recorder(h.ledger.watchHoldings());
    final orders = Recorder(h.ledger.watchOrders());
    addTearDown(balances.cancel);
    addTearDown(holdings.cancel);
    addTearDown(orders.cancel);
    await Future.wait([
      balances.waitFor(1),
      holdings.waitFor(1),
      orders.waitFor(1),
    ]);

    final order = await h.buyAt('SBIN', 2, const Money(81545));
    await Future.wait([
      balances.waitFor(2),
      holdings.waitFor(2),
      orders.waitFor(2),
    ]);

    expect(balances.values.last, Money(kStartingWallet.paise - 163090));
    expect(holdings.values.last, const [
      Holding(symbol: 'SBIN', quantity: 2, costBasis: Money(163090)),
    ]);
    expect(orders.values.last, [order]);
  });

  test('a cancelled watcher stops receiving updates', () async {
    final cancelled = Recorder(h.ledger.watchBalance());
    final active = Recorder(h.ledger.watchBalance());
    addTearDown(active.cancel);
    await Future.wait([cancelled.waitFor(1), active.waitFor(1)]);
    await cancelled.cancel();

    await h.buyAt('ITC', 1, const Money(45535));
    await active.waitFor(2);

    expect(cancelled.emitted, hasLength(1));
  });

  test('orderById returns the recorded order', () async {
    final order = await h.buyAt('TCS', 1, const Money(383935));

    expect(expectOk(await h.ledger.orderById(order.id)), order);
  });

  test('orderById errs with NotFoundFailure for an unknown id', () async {
    expect(
      expectErr(await h.ledger.orderById('missing')),
      const NotFoundFailure('missing'),
    );
  });

  test('a read error is reported as a StorageFailure, not thrown', () async {
    await h.database.close();

    final result = await h.ledger.watchBalance().first;

    expect(expectErr(result), isA<StorageFailure>());
  });
}
