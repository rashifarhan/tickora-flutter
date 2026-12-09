import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/usecases/quantity_limits.dart';

void main() {
  int maxFor({
    OrderSide side = OrderSide.buy,
    Money price = const Money(10000),
    Money balance = const Money(100000),
    int heldQuantity = 0,
    int maxQuantity = 100,
  }) => QuantityLimits.maxFor(
    side: side,
    price: price,
    balance: balance,
    heldQuantity: heldQuantity,
    maxQuantity: maxQuantity,
  );

  group('maxFor buy', () {
    test('zero funds can buy nothing', () {
      expect(maxFor(balance: const Money.zero()), 0);
    });

    test('a price above the funds can buy nothing', () {
      expect(maxFor(price: const Money(100001)), 0);
    });

    test('funds that are an exact multiple buy every share they cover', () {
      expect(maxFor(price: const Money(25000)), 4);
    });

    test('a remainder below one share is left over', () {
      expect(maxFor(price: const Money(30000)), 3);
    });

    test('is capped at the per-order maximum', () {
      expect(maxFor(price: const Money(1), maxQuantity: 50), 50);
    });

    test('ignores the holding', () {
      expect(maxFor(heldQuantity: 999), 10);
    });
  });

  group('maxFor sell', () {
    test('with no holding there is nothing to sell', () {
      expect(maxFor(side: OrderSide.sell), 0);
    });

    test('is the shares held, whatever the funds', () {
      expect(
        maxFor(
          side: OrderSide.sell,
          heldQuantity: 7,
          balance: const Money.zero(),
        ),
        7,
      );
    });

    test('is capped at the per-order maximum', () {
      expect(
        maxFor(side: OrderSide.sell, heldQuantity: 500, maxQuantity: 100),
        100,
      );
    });
  });

  group('stepUp', () {
    test('adds one share', () {
      expect(QuantityLimits.stepUp(3, limit: 10), 4);
    });

    test('stops at the limit', () {
      expect(QuantityLimits.stepUp(10, limit: 10), isNull);
      expect(QuantityLimits.stepUp(12, limit: 10), isNull);
    });

    test('starts at 1 from empty, unreadable or zero input', () {
      expect(QuantityLimits.stepUp(null, limit: 10), 1);
      expect(QuantityLimits.stepUp(0, limit: 10), 1);
    });

    test('offers nothing when not even one share is possible', () {
      expect(QuantityLimits.stepUp(null, limit: 0), isNull);
      expect(QuantityLimits.stepUp(2, limit: 0), isNull);
    });
  });

  group('stepDown', () {
    test('removes one share', () {
      expect(QuantityLimits.stepDown(4, limit: 10), 3);
    });

    test('never goes below 1', () {
      expect(QuantityLimits.stepDown(1, limit: 10), isNull);
      expect(QuantityLimits.stepDown(0, limit: 10), isNull);
      expect(QuantityLimits.stepDown(null, limit: 10), isNull);
    });

    test('brings a quantity above the limit back to the limit', () {
      expect(QuantityLimits.stepDown(30, limit: 26), 26);
    });

    test('still counts down when nothing can be traded', () {
      expect(QuantityLimits.stepDown(5, limit: 0), 4);
    });
  });
}
