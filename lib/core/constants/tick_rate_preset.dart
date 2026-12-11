import 'package:tickora/core/constants/stock_catalog.dart';

/// Feed speed presets, named after the assignment's load levels.
enum TickRatePreset {
  normal(ticksPerSecondPerStock: 1),
  stress(ticksPerSecondPerStock: 5),
  extreme(ticksPerSecondPerStock: 10);

  TickRatePreset({required this.ticksPerSecondPerStock});

  final int ticksPerSecondPerStock;

  /// Total ticks per second across all stocks (10 / 50 / 100).
  int get ticksPerSecondTotal =>
      ticksPerSecondPerStock * StockCatalog.all.length;

  /// Average gap between two ticks of the same stock.
  Duration get intervalPerStock =>
      Duration(microseconds: 1000000 ~/ ticksPerSecondPerStock);
}
