import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/market/price_direction.dart';
import 'package:tickora/core/market/quote.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';

void main() {
  Quote quote({
    required int ltp,
    int close = 10000,
    int previousTick = 10000,
  }) => Quote(
    symbol: 'TCS',
    ltp: Money(ltp),
    previousClose: Money(close),
    previousTick: Money(previousTick),
    seq: 1,
    updatedAt: DateTime.utc(2026),
  );

  test('change and change bps are exact integer math', () {
    final q = quote(ltp: 10125);
    expect(q.change, const Money(125));
    expect(q.changeBps, const Bps(125));
    expect(q.direction, PriceDirection.up);
  });

  test('a fall is negative and down', () {
    final q = quote(ltp: 9950);
    expect(q.change, const Money(-50));
    expect(q.changeBps, const Bps(-50));
    expect(q.direction, PriceDirection.down);
  });

  test('tick direction compares with the previous tick, not the close', () {
    final q = quote(ltp: 10100, previousTick: 10200);
    expect(q.direction, PriceDirection.up);
    expect(q.tickDirection, PriceDirection.down);
    expect(quote(ltp: 10000).tickDirection, PriceDirection.unchanged);
  });

  test('a zero previous close gives a zero ratio instead of throwing', () {
    expect(quote(ltp: 100, close: 0).changeBps, const Bps(0));
  });
}
