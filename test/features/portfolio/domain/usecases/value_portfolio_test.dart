import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/market/quote.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/entities/holding_valuation.dart';
import 'package:tickora/features/portfolio/domain/entities/holdings_sort.dart';
import 'package:tickora/features/portfolio/domain/entities/portfolio_valuation.dart';
import 'package:tickora/features/portfolio/domain/usecases/value_portfolio.dart';

MarketSnapshot _snapshot(Map<String, int> ltpPaise) => MarketSnapshot(
  quotes: {
    for (final MapEntry(key: symbol, value: paise) in ltpPaise.entries)
      symbol: Quote(
        symbol: symbol,
        ltp: Money(paise),
        previousClose: Money(paise),
        previousTick: Money(paise),
        seq: 0,
        updatedAt: DateTime.utc(2026, 12, 9),
      ),
  },
  version: 1,
  status: FeedStatus.live,
);

Holding _holding(String symbol, int quantity, int costPaise) =>
    Holding(symbol: symbol, quantity: quantity, costBasis: Money(costPaise));

void _expectTotalsEqualSumOfRows(PortfolioValuation valuation) {
  int sum(Money Function(HoldingValuation) pick) =>
      valuation.rows.fold(0, (total, row) => total + pick(row).paise);

  expect(valuation.totals.invested.paise, sum((row) => row.invested));
  expect(valuation.totals.currentValue.paise, sum((row) => row.currentValue));
  expect(valuation.totals.pnl.paise, sum((row) => row.pnl));
}

void main() {
  const valuePortfolio = ValuePortfolio();

  group('rows', () {
    test('values a holding at the snapshot price', () {
      final valuation = valuePortfolio([
        _holding('TCS', 3, 73725),
      ], _snapshot({'TCS': 25000}));

      final row = valuation.rows.single;
      expect(row.symbol, 'TCS');
      expect(row.quantity, 3);
      expect(row.averageCost, const Money(24575));
      expect(row.ltp, const Money(25000));
      expect(row.invested, const Money(73725));
      expect(row.currentValue, const Money(75000));
      expect(row.pnl, const Money(1275));
      // 1275 / 73725 = 1.7294…% -> 173 bps.
      expect(row.pnlBps, const Bps(173));
    });

    test('rounds a negative P&L percentage half away from zero', () {
      // −1 / 800 = −0.125% = −12.5 bps -> −13 bps (half away from zero).
      final valuation = valuePortfolio([
        _holding('ITC', 1, 800),
      ], _snapshot({'ITC': 799}));

      expect(valuation.rows.single.pnl, const Money(-1));
      expect(valuation.rows.single.pnlBps, const Bps(-13));
    });

    test('a zero cost basis gives 0 bps instead of failing', () {
      final valuation = valuePortfolio([
        _holding('SBIN', 2, 0),
      ], _snapshot({'SBIN': 100}));

      expect(valuation.rows.single.pnl, const Money(200));
      expect(valuation.rows.single.pnlBps, const Bps.zero());
      expect(valuation.totals.pnlBps, const Bps.zero());
    });

    test('a holding without a quote is valued at cost with no P&L', () {
      final valuation = valuePortfolio([
        _holding('UNKNOWN', 2, 1000),
      ], _snapshot({'TCS': 100}));

      final row = valuation.rows.single;
      expect(row.ltp, isNull);
      expect(row.currentValue, const Money(1000));
      expect(row.pnl, const Money.zero());
    });

    test('no holdings gives an empty valuation with zero totals', () {
      final valuation = valuePortfolio(const [], _snapshot({'TCS': 100}));

      expect(valuation.isEmpty, isTrue);
      expect(valuation.totals.invested, const Money.zero());
      expect(valuation.totals.pnlBps, const Bps.zero());
    });
  });

  group('totals', () {
    test('totals equal the sum of the rows, gains and losses mixed', () {
      final valuation = valuePortfolio([
        _holding('TCS', 3, 73725),
        _holding('INFY', 7, 1209433),
        _holding('ITC', 11, 500885),
      ], _snapshot({'TCS': 25005, 'INFY': 172000, 'ITC': 45000}));

      _expectTotalsEqualSumOfRows(valuation);
      expect(valuation.totals.invested, const Money(73725 + 1209433 + 500885));
      expect(
        valuation.totals.currentValue,
        const Money(3 * 25005 + 7 * 172000 + 11 * 45000),
      );
    });

    test('total percent is total P&L over total invested', () {
      final valuation = valuePortfolio(
        [_holding('TCS', 1, 10000), _holding('INFY', 1, 30000)],
        // +10% on TCS (1000), −10% on INFY (−3000): total −2000 / 40000.
        _snapshot({'TCS': 11000, 'INFY': 27000}),
      );

      expect(valuation.totals.pnl, const Money(-2000));
      expect(valuation.totals.pnlBps, const Bps(-500));
    });
  });

  group('sorting', () {
    final holdings = [
      _holding('AXISBANK', 1, 1000),
      _holding('TCS', 1, 1000),
      _holding('INFY', 1, 1000),
      _holding('SBIN', 10, 1000),
    ];
    final snapshot = _snapshot({
      'AXISBANK': 1100, // +100, value 1100
      'TCS': 900, // −100, value 900
      'INFY': 1100, // +100, value 1100
      'SBIN': 150, // +500, value 1500
    });

    List<String> order(HoldingsSort sort) => valuePortfolio(
      holdings,
      snapshot,
      sort: sort,
    ).rows.map((row) => row.symbol).toList();

    test('defaults to P&L in rupees, highest first, symbol tie-break', () {
      expect(valuePortfolio(holdings, snapshot).rows.map((row) => row.symbol), [
        'SBIN',
        'AXISBANK',
        'INFY',
        'TCS',
      ]);
    });

    test('sorts by symbol A to Z', () {
      expect(order(HoldingsSort.symbol), ['AXISBANK', 'INFY', 'SBIN', 'TCS']);
    });

    test('sorts by current value, largest first, symbol tie-break', () {
      expect(order(HoldingsSort.currentValue), [
        'SBIN',
        'AXISBANK',
        'INFY',
        'TCS',
      ]);
    });

    test('a row that crosses zero moves past the rows it crossed', () {
      final pair = [_holding('INFY', 1, 1000), _holding('TCS', 1, 1000)];

      final before = valuePortfolio(
        pair,
        _snapshot({'INFY': 1010, 'TCS': 990}),
      );
      final after = valuePortfolio(
        pair,
        _snapshot({'INFY': 1010, 'TCS': 1020}),
      );

      expect(before.rows.map((row) => row.symbol), ['INFY', 'TCS']);
      expect(after.rows.map((row) => row.symbol), ['TCS', 'INFY']);
      _expectTotalsEqualSumOfRows(before);
      _expectTotalsEqualSumOfRows(after);
    });
  });
}
