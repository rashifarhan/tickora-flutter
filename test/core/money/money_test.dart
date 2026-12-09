import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/money.dart';

void main() {
  group('Money', () {
    test('3 shares at ₹245.75 cost exactly 73725 paise', () {
      expect(const Money(24575).times(3).paise, 73725);
    });

    test('0.1 + 0.2 rupees is exactly 30 paise', () {
      expect((const Money(10) + const Money(20)).paise, 30);
    });

    test('fromRupees combines rupees and paise', () {
      expect(const Money.fromRupees(1452, 50).paise, 145250);
      expect(const Money.fromRupees(7).paise, 700);
    });

    test('adds, subtracts and negates', () {
      expect((const Money(500) - const Money(750)).paise, -250);
      expect((-const Money(250)).paise, -250);
    });

    test('compares by paise', () {
      expect(const Money(100) < const Money(101), isTrue);
      expect(const Money(100) >= const Money(100), isTrue);
      expect(const Money(-1) > const Money.zero(), isFalse);
      expect(const Money(5).compareTo(const Money(3)), greaterThan(0));
    });

    test('has value equality', () {
      expect(const Money(73725), const Money(73725));
      expect(const Money(1), isNot(const Money(2)));
    });

    test('reports sign', () {
      expect(const Money.zero().isZero, isTrue);
      expect(const Money(-1).isNegative, isTrue);
      expect(const Money(1).isPositive, isTrue);
    });

    group('proportion', () {
      test('allocates cost basis for a partial sell', () {
        // 3 shares cost 1000 paise; selling 1 removes 333.33 -> 333.
        expect(const Money(1000).proportion(1, 3), const Money(333));
        // Selling 2 of 3 removes 666.67 -> 667.
        expect(const Money(1000).proportion(2, 3), const Money(667));
      });

      test('returns the full amount for the whole quantity', () {
        expect(const Money(73725).proportion(3, 3), const Money(73725));
      });

      test('is null when there are no units to allocate from', () {
        expect(const Money(500).proportion(1, 0), isNull);
        expect(const Money(500).proportion(0, 0), isNull);
      });

      test('is null when the part exceeds the whole', () {
        // Selling 4 shares out of a 3-share holding must not compute a cost.
        expect(const Money(1000).proportion(4, 3), isNull);
      });

      test('is null for a negative part or whole', () {
        expect(const Money(1000).proportion(-1, 3), isNull);
        expect(const Money(1000).proportion(1, -3), isNull);
      });

      test('is zero for a zero part', () {
        expect(const Money(1000).proportion(0, 3), const Money.zero());
      });
    });

    group('wholeUnitsAt', () {
      test('counts whole shares affordable at a price', () {
        expect(const Money(10000000).wholeUnitsAt(const Money(143460)), 69);
      });

      test('is 0 when the balance is 1 paisa short of one share', () {
        expect(const Money(24574).wholeUnitsAt(const Money(24575)), 0);
      });

      test('is 0 for a non-positive price or balance', () {
        expect(const Money(1000).wholeUnitsAt(const Money.zero()), 0);
        expect(const Money(-1000).wholeUnitsAt(const Money(5)), 0);
      });
    });
  });
}
