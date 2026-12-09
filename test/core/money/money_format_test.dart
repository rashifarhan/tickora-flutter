import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';

void main() {
  group('MoneyFormat.rupees', () {
    test('uses Indian digit grouping', () {
      expect(MoneyFormat.rupees(const Money(10000000)), '₹1,00,000.00');
      expect(MoneyFormat.rupees(const Money(1234567890)), '₹1,23,45,678.90');
    });

    test('pads paise to two digits', () {
      expect(MoneyFormat.rupees(const Money(73725)), '₹737.25');
      expect(MoneyFormat.rupees(const Money(105)), '₹1.05');
      expect(MoneyFormat.rupees(const Money(5)), '₹0.05');
    });

    test('formats zero without a sign', () {
      expect(MoneyFormat.rupees(const Money.zero()), '₹0.00');
      expect(MoneyFormat.rupees(const Money.zero(), signed: true), '₹0.00');
    });

    test('uses a true minus sign for negatives', () {
      expect(MoneyFormat.rupees(const Money(-1205)), '−₹12.05');
    });

    test('adds a plus sign only when signed', () {
      expect(MoneyFormat.rupees(const Money(145250)), '₹1,452.50');
      expect(
        MoneyFormat.rupees(const Money(145250), signed: true),
        '+₹1,452.50',
      );
    });
  });

  group('MoneyFormat.plain', () {
    test('omits the currency symbol', () {
      expect(MoneyFormat.plain(const Money(383935)), '3,839.35');
      expect(MoneyFormat.plain(const Money(-50)), '−0.50');
    });
  });

  group('MoneyFormat.percent', () {
    test('is signed by default', () {
      expect(MoneyFormat.percent(const Bps(125)), '+1.25%');
      expect(MoneyFormat.percent(const Bps(-40)), '−0.40%');
    });

    test('shows zero without a sign', () {
      expect(MoneyFormat.percent(const Bps.zero()), '0.00%');
    });

    test('pads small values', () {
      expect(MoneyFormat.percent(const Bps(5)), '+0.05%');
      expect(MoneyFormat.percent(const Bps(-1)), '−0.01%');
    });

    test('can be unsigned', () {
      expect(MoneyFormat.percent(const Bps(2000), signed: false), '20.00%');
    });
  });
}
