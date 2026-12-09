import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/features/home/domain/entities/home_audience.dart';

void main() {
  test('no holdings and no orders is a first-time user', () {
    expect(
      HomeAudience.of(hasHoldings: false, hasOrders: false),
      HomeAudience.firstTime,
    );
  });

  test('holding shares makes a returning user', () {
    expect(
      HomeAudience.of(hasHoldings: true, hasOrders: true),
      HomeAudience.returning,
    );
  });

  test('having sold everything still counts as returning', () {
    expect(
      HomeAudience.of(hasHoldings: false, hasOrders: true),
      HomeAudience.returning,
    );
  });

  test('holdings without visible orders count as returning', () {
    expect(
      HomeAudience.of(hasHoldings: true, hasOrders: false),
      HomeAudience.returning,
    );
  });
}
