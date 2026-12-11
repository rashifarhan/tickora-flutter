import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/database/db_schema.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/rejection_reason.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';

import '../helpers/ledger_harness.dart';

/// Rejected attempts are recorded for the history and change nothing else.
void main() {
  late LedgerHarness h;

  setUp(() async => h = await LedgerHarness.open());
  tearDown(() => h.close());

  test('a buy the funds cannot cover is recorded as rejected and changes '
      'nothing else', () async {
    h.market.setPrice('LT', const Money(6000000));

    final failure = expectErr(await h.buy('LT', 2));

    final rejected = (failure as OrderRejected).order;
    expect(rejected.symbol, 'LT');
    expect(rejected.side, OrderSide.buy);
    expect(rejected.quantity, 2);
    expect(rejected.price, const Money(6000000));
    expect(
      rejected.reason,
      const NotEnoughFunds(
        required: Money(12000000),
        available: kStartingWallet,
      ),
    );
    expect(await h.balance(), kStartingWallet);
    expect(await h.holdings(), isEmpty);
    expect(await h.orders(), isEmpty);
    expect(await h.history(), [RejectedEntry(rejected)]);
  });

  test('a paused market records a rejection without a price', () async {
    h.market.pause();

    final failure = expectErr(await h.sell('TCS', 1));

    final rejected = (failure as OrderRejected).order;
    expect(rejected.price, isNull);
    expect(rejected.reason, const MarketWasPaused());
    expect(await h.history(), [RejectedEntry(rejected)]);
  });

  test('retrying a rejected order with the same client id records a second '
      'rejection', () async {
    h.market.setPrice('LT', const Money(6000000));
    final request = h.request('LT', OrderSide.buy, 2);

    expectRejected(await h.ledger.placeOrder(request));
    expectRejected(await h.ledger.placeOrder(request));

    expect(await h.history(), hasLength(2));
  });

  test('a guard failure such as an invalid quantity is not recorded', () async {
    expect(expectErr(await h.buy('TCS', 0)), isA<InvalidQuantity>());
    expect(await h.history(), isEmpty);
  });

  test('history lists executed and rejected entries newest first', () async {
    final bought = await h.buyAt('ITC', 1, const Money(45000));
    h.clock.advance(const Duration(minutes: 1));
    final rejected = expectRejected(await h.sell('ITC', 5));
    h.clock.advance(const Duration(minutes: 1));
    final sold = await h.sellAt('ITC', 1, const Money(46000));

    final history = await h.history();

    expect(history, hasLength(3));
    expect(history[0], ExecutedEntry(sold));
    expect((history[1] as RejectedEntry).order.reason, rejected);
    expect(history[2], ExecutedEntry(bought));
  });

  test('entryById finds executed and rejected entries', () async {
    final bought = await h.buyAt('ITC', 1, const Money(45000));
    final failure = expectErr(await h.sell('ITC', 5)) as OrderRejected;

    expect(
      expectOk(await h.ledger.entryById(bought.id)),
      ExecutedEntry(bought),
    );
    expect(
      expectOk(await h.ledger.entryById(failure.order.id)),
      RejectedEntry(failure.order),
    );
  });

  test('history watchers hear about a recorded rejection', () async {
    final recorder = Recorder(h.ledger.watchHistory());
    await recorder.waitFor(1);

    h.market.setPrice('LT', const Money(6000000));
    expectRejected(await h.buy('LT', 2));
    await recorder.waitFor(2);

    expect(recorder.values.last, hasLength(1));
    await recorder.cancel();
  });

  test('the schema refuses a funds rejection without its amounts', () async {
    await expectLater(
      h.database.db.insert(DbSchema.rejectedOrderTable, {
        DbSchema.colId: 'r1',
        DbSchema.colClientOrderId: 'c1',
        DbSchema.colSymbol: 'TCS',
        DbSchema.colSide: 'BUY',
        DbSchema.colQuantity: 1,
        DbSchema.colReason: DbSchema.reasonNotEnoughFunds,
        DbSchema.colRejectedAt: 0,
      }),
      throwsA(anything),
    );
  });
}
