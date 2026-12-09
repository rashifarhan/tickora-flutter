import 'package:tickora/features/portfolio/domain/entities/holding_valuation.dart';

/// Orders for the holdings list. Every order breaks ties by symbol, so equal
/// rows never swap places between ticks.
enum HoldingsSort {
  /// P&L in rupees (signed, not percent), highest first: gains above losses,
  /// so a row moves when its P&L crosses another row's, including zero.
  pnl,

  /// Symbol A to Z.
  symbol,

  /// Current value, largest first.
  currentValue;

  int compare(HoldingValuation a, HoldingValuation b) {
    final primary = switch (this) {
      HoldingsSort.pnl => b.pnl.compareTo(a.pnl),
      HoldingsSort.symbol => 0,
      HoldingsSort.currentValue => b.currentValue.compareTo(a.currentValue),
    };
    return primary != 0 ? primary : a.symbol.compareTo(b.symbol);
  }
}
