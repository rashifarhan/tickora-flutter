import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';

void main() {
  group('Bps.ratio', () {
    test('expresses a gain as basis points', () {
      // +₹12.50 on ₹1,000.00 = +1.25%.
      expect(Bps.ratio(const Money(1250), const Money(100000)), const Bps(125));
    });

    test('expresses a loss as negative basis points', () {
      expect(Bps.ratio(const Money(-400), const Money(100000)), const Bps(-40));
    });

    test('rounds half away from zero', () {
      // 1/3 of a percent = 33.33 bps -> 33; 2/3 = 66.67 -> 67.
      expect(Bps.ratio(const Money(1), const Money(300)).value, 33);
      expect(Bps.ratio(const Money(2), const Money(300)).value, 67);
      // Exactly 0.5 bps rounds away from zero.
      expect(Bps.ratio(const Money(1), const Money(20000)).value, 1);
      expect(Bps.ratio(const Money(-1), const Money(20000)).value, -1);
    });

    test('is zero when the base is zero', () {
      expect(Bps.ratio(const Money(500), const Money.zero()), const Bps.zero());
    });

    test('orders by value', () {
      expect(const Bps(-1).compareTo(const Bps(1)), lessThan(0));
    });
  });
}
