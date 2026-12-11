import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/rejection_reason.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';

import '../helpers/ledger_harness.dart';

/// Buy and sell math against the real schema.
void main() {
  late LedgerHarness h;

  setUp(() async => h = await LedgerHarness.open());
  tearDown(() => h.close());

  group('buy', () {
    test('buy new creates the holding, debits the wallet and records the '
        'order', () async {
      final order = await h.buyAt('TCS', 2, const Money(383935));

      expect(order.side, OrderSide.buy);
      expect(order.price, const Money(383935));
      expect(order.value, const Money(767870));
      expect(order.realizedPnl, isNull);
      expect(await h.balance(), Money(kStartingWallet.paise - 767870));
      expect(
        await h.holdingOf('TCS'),
        const Holding(symbol: 'TCS', quantity: 2, costBasis: Money(767870)),
      );
      expect(await h.orders(), [order]);
    });

    test('buy existing adds to the cost basis (weighted average)', () async {
      await h.buyAt('INFY', 2, const Money(100000));
      await h.buyAt('INFY', 1, const Money(130000));

      final holding = await h.holdingOf('INFY');
      expect(holding?.quantity, 3);
      expect(holding?.costBasis, const Money(330000));
      expect(holding?.averageCost, const Money(110000));
      expect(await h.balance(), Money(kStartingWallet.paise - 330000));
    });

    test('precision: buy 3 at ₹245.75 records exactly 73725 paise', () async {
      final order = await h.buyAt('ITC', 3, const Money(24575));

      expect(order.value.paise, 73725);
      expect((await h.balance()).paise, kStartingWallet.paise - 73725);
      expect((await h.holdingOf('ITC'))?.costBasis.paise, 73725);
    });

    test('a buy costing exactly the whole balance is allowed', () async {
      // ₹1,00,000 = 4 × ₹25,000.
      final order = await h.buyAt('LT', 4, const Money(2500000));

      expect(order.value, kStartingWallet);
      expect(await h.balance(), const Money.zero());
    });

    test('blocks a buy whose value exceeds the balance by 1 paisa', () async {
      h.market.setPrice('LT', const Money(2500000));
      await h.buyAt('ITC', 1, const Money(1)); // balance now 1 paisa short

      final reason = expectRejected(await h.buy('LT', 4));

      expect(
        reason,
        NotEnoughFunds(
          required: kStartingWallet,
          available: Money(kStartingWallet.paise - 1),
        ),
      );
      expect((reason as NotEnoughFunds).shortfall, const Money(1));
      expect(await h.holdingOf('LT'), isNull);
      expect(await h.orders(), hasLength(1));
    });

    test('rejects zero, negative and above-max quantities', () async {
      for (final quantity in [0, -1, kMaxOrderQuantity + 1]) {
        expect(
          expectErr(await h.buy('SBIN', quantity)),
          const InvalidQuantity(max: kMaxOrderQuantity),
        );
      }
      expect(await h.orders(), isEmpty);
      expect(await h.balance(), kStartingWallet);
    });
  });

  group('sell', () {
    test('sell partial removes cost in proportion, rounded half up', () async {
      // 3 shares costing 30001 paise: a third of a paisa per sell must be
      // rounded, and the rounding must never lose or invent a paisa.
      await h.buyAt('SBIN', 1, const Money(10001));
      await h.buyAt('SBIN', 2, const Money(10000));

      final first = await h.sellAt('SBIN', 1, const Money(12000));

      // removed = round(30001 / 3) = 10000; realised = 12000 − 10000.
      expect(first.realizedPnl, const Money(2000));
      expect(
        await h.holdingOf('SBIN'),
        const Holding(symbol: 'SBIN', quantity: 2, costBasis: Money(20001)),
      );

      final second = await h.sellAt('SBIN', 1, const Money(9000));

      // removed = round(20001 / 2) = round(10000.5) = 10001.
      expect(second.realizedPnl, const Money(-1001));
      expect(
        await h.holdingOf('SBIN'),
        const Holding(symbol: 'SBIN', quantity: 1, costBasis: Money(10000)),
      );
    });

    test('sell all deletes the holding row and credits the proceeds', () async {
      await h.buyAt('ITC', 5, const Money(45535));
      final balanceBefore = await h.balance();

      final order = await h.sellAt('ITC', 5, const Money(46000));

      expect(order.value, const Money(230000));
      expect(order.realizedPnl, const Money(230000 - 227675));
      expect(await h.holdingOf('ITC'), isNull);
      expect(await h.holdings(), isEmpty);
      expect(await h.balance(), balanceBefore + const Money(230000));
    });

    test('sell more than held is rejected and changes nothing', () async {
      await h.buyAt('ITC', 2, const Money(45535));
      final balanceBefore = await h.balance();

      expect(
        expectRejected(await h.sell('ITC', 3)),
        const NotEnoughShares(held: 2),
      );
      expect((await h.holdingOf('ITC'))?.quantity, 2);
      expect(await h.balance(), balanceBefore);
      expect(await h.orders(), hasLength(1));
    });

    test('sell with no holding is rejected with held 0', () async {
      expect(
        expectRejected(await h.sell('HDFCBANK', 1)),
        const NotEnoughShares(held: 0),
      );
      expect(await h.orders(), isEmpty);
      expect(await h.balance(), kStartingWallet);
    });

    test('several buys, partial sells and a final close leave cost basis '
        'exact and delete the row', () async {
      const symbol = 'AXISBANK';
      final paid = [
        await h.buyAt(symbol, 3, const Money(112685)),
        await h.buyAt(symbol, 4, const Money(112690)),
        await h.buyAt(symbol, 2, const Money(112705)),
      ].fold(const Money.zero(), (sum, order) => sum + order.value);

      var removed = const Money.zero();
      for (final (quantity, price) in [
        (2, const Money(112800)),
        (3, const Money(112555)),
        (1, const Money(112900)),
        (3, const Money(113005)),
      ]) {
        final order = await h.sellAt(symbol, quantity, price);
        final realized = order.realizedPnl;
        expect(realized, isNotNull);
        if (realized != null) removed += order.value - realized;
      }

      expect(removed, paid);
      expect(await h.holdingOf(symbol), isNull);
    });
  });
}
