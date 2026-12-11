import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/rounding.dart';

void main() {
  group('divideRounded', () {
    test('returns exact quotient when there is no remainder', () {
      expect(divideRounded(100, 4), 25);
    });

    test('rounds down below half', () {
      expect(divideRounded(9, 4), 2); // 2.25
    });

    test('rounds half away from zero for positives', () {
      expect(divideRounded(5, 2), 3);
      expect(divideRounded(15, 10), 2);
    });

    test('rounds half away from zero for negatives', () {
      expect(divideRounded(-5, 2), -3);
      expect(divideRounded(5, -2), -3);
      expect(divideRounded(-15, 10), -2);
    });

    test('two negatives give a positive result', () {
      expect(divideRounded(-5, -2), 3);
    });

    test('rounds just under half towards zero', () {
      expect(divideRounded(149, 100), 1);
      expect(divideRounded(-149, 100), -1);
    });

    test('returns 0 for a zero denominator instead of throwing', () {
      expect(divideRounded(12345, 0), 0);
      expect(divideRounded(0, 0), 0);
    });

    test('returns 0 for a zero numerator', () {
      expect(divideRounded(0, 7), 0);
    });

    test('stays exact for large values', () {
      // Largest order (1 lakh shares at ₹3,633.50) scaled to basis points,
      // split three ways: 363,350,000,000,000 / 3 = 121,116,666,666,666.67.
      expect(divideRounded(363350 * 100000 * 10000, 3), 121116666666667);
    });
  });
}
