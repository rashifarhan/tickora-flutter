import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/market/market_breadth.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/market/quote.dart';
import 'package:tickora/core/money/money.dart';

void main() {
  Quote quote(String symbol, {required int ltp, required int close}) => Quote(
    symbol: symbol,
    ltp: Money(ltp),
    previousClose: Money(close),
    previousTick: Money(close),
    seq: 1,
    updatedAt: DateTime.utc(2026, 12, 9),
  );

  MarketSnapshot snapshotOf(List<Quote> quotes) => MarketSnapshot(
    quotes: {for (final q in quotes) q.symbol: q},
    version: 1,
    status: FeedStatus.live,
  );

  test('counts stocks up, down and unchanged against the previous close', () {
    final breadth = MarketBreadth.of(
      snapshotOf([
        quote('A', ltp: 10005, close: 10000),
        quote('B', ltp: 9995, close: 10000),
        quote('C', ltp: 10000, close: 10000),
        quote('D', ltp: 20000, close: 10000),
      ]),
    );

    expect(
      breadth,
      const MarketBreadth(advancing: 2, declining: 1, unchanged: 1),
    );
  });

  test('a move of one paisa counts as a direction', () {
    final breadth = MarketBreadth.of(
      snapshotOf([
        quote('A', ltp: 10001, close: 10000),
        quote('B', ltp: 9999, close: 10000),
      ]),
    );

    expect(
      breadth,
      const MarketBreadth(advancing: 1, declining: 1, unchanged: 0),
    );
  });

  test('an empty snapshot has zero of everything', () {
    expect(
      MarketBreadth.of(snapshotOf(const [])),
      const MarketBreadth(advancing: 0, declining: 0, unchanged: 0),
    );
  });

  test('a tick that keeps the counts gives an equal breadth', () {
    final before = MarketBreadth.of(
      snapshotOf([quote('A', ltp: 10005, close: 10000)]),
    );
    final after = MarketBreadth.of(
      snapshotOf([quote('A', ltp: 10010, close: 10000)]),
    );

    expect(after, before);
  });
}
