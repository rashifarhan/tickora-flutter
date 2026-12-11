import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/constants/trading_constants.dart';

void main() {
  group('StockCatalog', () {
    test('lists the ten assignment stocks', () {
      expect(StockCatalog.all.map((s) => s.symbol), [
        'RELIANCE',
        'TCS',
        'INFY',
        'HDFCBANK',
        'ICICIBANK',
        'SBIN',
        'ITC',
        'LT',
        'BHARTIARTL',
        'AXISBANK',
      ]);
    });

    test('every seed price is positive and on the ₹0.05 tick grid', () {
      for (final stock in StockCatalog.all) {
        expect(stock.seedPrice.isPositive, isTrue, reason: stock.symbol);
        expect(
          stock.seedPrice.paise % kTickSize.paise,
          0,
          reason: stock.symbol,
        );
      }
    });

    test('default watchlist symbols all exist in the catalog', () {
      expect(
        StockCatalog.defaultWatchlistSymbols.every(StockCatalog.contains),
        isTrue,
      );
    });

    test('looks up by symbol and returns null for unknown symbols', () {
      expect(
        StockCatalog.bySymbol('TCS')?.companyName,
        'Tata Consultancy Services',
      );
      expect(StockCatalog.bySymbol('NOPE'), isNull);
    });
  });

  group('TickRatePreset', () {
    test('totals 10 / 50 / 100 ticks per second across ten stocks', () {
      expect(TickRatePreset.normal.ticksPerSecondTotal, 10);
      expect(TickRatePreset.stress.ticksPerSecondTotal, 50);
      expect(TickRatePreset.extreme.ticksPerSecondTotal, 100);
    });

    test('converts the per-stock rate to an interval', () {
      expect(
        TickRatePreset.stress.intervalPerStock,
        const Duration(milliseconds: 200),
      );
    });
  });

  test('starting wallet is ₹1,00,000 in paise', () {
    expect(kStartingWallet.paise, 10000000);
  });
}
