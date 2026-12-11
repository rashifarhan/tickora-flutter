import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/database/db_schema.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/trading/domain/entities/order_request.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/rejection_reason.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';

import '../helpers/ledger_harness.dart';

/// Atomicity, idempotency, serialization and price capture.
void main() {
  late LedgerHarness h;

  setUp(() async => h = await LedgerHarness.open());
  tearDown(() => h.close());

  /// Makes every trade_order insert fail. It runs after the wallet and
  /// holding writes in the same transaction, so it proves they roll back.
  Future<void> injectOrderInsertFault() => h.database.db.execute('''
CREATE TRIGGER inject_fault BEFORE INSERT ON ${DbSchema.tradeOrderTable}
BEGIN SELECT RAISE(ABORT, 'injected fault'); END''');

  test(
    'a failure mid-transaction on a buy rolls back all three tables',
    () async {
      await injectOrderInsertFault();

      final failure = expectErr(await h.buy('TCS', 1));

      expect(failure, isA<OrderNotSaved>());
      expect(await h.balance(), kStartingWallet);
      expect(await h.holdings(), isEmpty);
      expect(await h.orders(), isEmpty);
    },
  );

  test(
    'a failure mid-transaction on a sell rolls back all three tables',
    () async {
      await h.buyAt('TCS', 4, const Money(383935));
      final balanceBefore = await h.balance();
      await injectOrderInsertFault();

      expect(expectErr(await h.sell('TCS', 4)), isA<OrderNotSaved>());

      expect(await h.balance(), balanceBefore);
      expect(
        await h.holdingOf('TCS'),
        const Holding(symbol: 'TCS', quantity: 4, costBasis: Money(1535740)),
      );
      expect(await h.orders(), hasLength(1));
    },
  );

  test('a rolled-back order notifies no watcher', () async {
    final balances = Recorder(h.ledger.watchBalance());
    addTearDown(balances.cancel);
    await balances.waitFor(1);
    await injectOrderInsertFault();

    await h.buy('TCS', 1);
    await h.database.db.execute('DROP TRIGGER inject_fault');
    await h.buyAt('ITC', 1, const Money(45535));
    await balances.waitFor(2);

    // Only the committed buy produced a second value.
    expect(balances.values, [
      kStartingWallet,
      Money(kStartingWallet.paise - 45535),
    ]);
  });

  test('duplicate clientOrderId executes once and then is rejected', () async {
    final request = h.request('INFY', OrderSide.buy, 1);

    expectOk(await h.ledger.placeOrder(request));
    final failure = expectErr(await h.ledger.placeOrder(request));

    expect(failure, DuplicateOrder(request.clientOrderId));
    expect(await h.orders(), hasLength(1));
    expect(await h.balance(), Money(kStartingWallet.paise - 172775));
  });

  test(
    'rapid repeated submits of one ticket commit exactly one order',
    () async {
      final request = h.request('INFY', OrderSide.buy, 1);

      final results = await Future.wait([
        for (var i = 0; i < 10; i++) h.ledger.placeOrder(request),
      ]);

      expect(results.whereType<Ok<TradeOrder>>(), hasLength(1));
      expect(
        results.whereType<Err<TradeOrder>>().map((err) => err.failure),
        everyElement(DuplicateOrder(request.clientOrderId)),
      );
      expect(await h.orders(), hasLength(1));
    },
  );

  test('two orders competing for the same funds are serialized and the '
      'balance never goes negative', () async {
    // Each order costs ₹60,000; only one fits in ₹1,00,000.
    h.market.setPrice('LT', const Money(6000000));

    final results = await Future.wait([h.buy('LT', 1), h.buy('LT', 1)]);

    expect(results[0], isA<Ok<TradeOrder>>());
    expect(
      expectRejected(results[1]),
      const NotEnoughFunds(required: Money(6000000), available: Money(4000000)),
    );
    expect(await h.balance(), const Money(4000000));
    expect((await h.holdingOf('LT'))?.quantity, 1);
  });

  test(
    'the price captured before the first await is the one recorded',
    () async {
      h.market.setPrice('RELIANCE', const Money(143460));

      final pending = h.buy('RELIANCE', 2);
      h.market.setPrice('RELIANCE', const Money(150000));
      final order = expectOk(await pending);

      expect(order.price, const Money(143460));
      expect(order.value, const Money(286920));
      expect(await h.balance(), Money(kStartingWallet.paise - 286920));
    },
  );

  test('an order queued behind another keeps its own captured price', () async {
    h.market.setPrice('ITC', const Money(40000));
    final first = h.buy('ITC', 1);
    h.market.setPrice('ITC', const Money(41000));
    final second = h.buy('ITC', 1);
    h.market.setPrice('ITC', const Money(99999));

    expect(expectOk(await first).price, const Money(40000));
    expect(expectOk(await second).price, const Money(41000));
  });

  test('a paused market rejects the order and changes nothing', () async {
    h.market.pause();

    expect(expectRejected(await h.buy('TCS', 1)), const MarketWasPaused());
    expect(await h.orders(), isEmpty);
    expect(await h.balance(), kStartingWallet);
  });

  test('an unknown symbol is rejected', () async {
    const request = OrderRequest(
      clientOrderId: 'client-x',
      symbol: 'NOPE',
      side: OrderSide.buy,
      quantity: 1,
    );

    expect(
      expectErr(await h.ledger.placeOrder(request)),
      const UnknownSymbol('NOPE'),
    );
  });

  test('reopening the database file after commit restores order, wallet '
      'and holding together', () async {
    final directory = await Directory.systemTemp.createTemp('tickora_ledger');
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}/${DbSchema.fileName}';

    final first = await LedgerHarness.open(path: path);
    final order = await first.buyAt('TCS', 3, const Money(383935));
    await first.close();

    final reopened = await LedgerHarness.open(path: path);
    addTearDown(reopened.close);

    expect(await reopened.orders(), [order]);
    expect(await reopened.balance(), Money(kStartingWallet.paise - 1151805));
    expect(
      await reopened.holdingOf('TCS'),
      const Holding(symbol: 'TCS', quantity: 3, costBasis: Money(1151805)),
    );
  });
}
