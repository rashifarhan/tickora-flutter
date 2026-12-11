import 'dart:async';

import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/market/data/datasources/quote_source.dart';
import 'package:tickora/features/market/data/models/price_tick.dart';

/// A [QuoteSource] that ticks only when a test calls [emit], so tests play
/// exact price sequences through the real repository.
final class ScriptedQuoteSource implements QuoteSource {
  ScriptedQuoteSource({DateTime? at})
    : _at = at ?? DateTime.utc(2026, 12, 9, 10);

  final DateTime _at;
  final Map<String, Money> _prices = {
    for (final stock in StockCatalog.all) stock.symbol: stock.seedPrice,
  };
  final StreamController<PriceTick> _ticks =
      StreamController<PriceTick>.broadcast(sync: true);

  TickRatePreset _rate = TickRatePreset.normal;
  bool _paused = false;
  bool disposed = false;

  @override
  Stream<PriceTick> get ticks => _ticks.stream;

  /// Emits one tick unless paused, like a real feed.
  void emit(String symbol, Money price) {
    if (_paused) return;
    _prices[symbol] = price;
    _ticks.add(PriceTick(symbol: symbol, price: price, at: _at));
  }

  @override
  Money? priceOf(String symbol) => _prices[symbol];

  @override
  TickRatePreset get tickRate => _rate;

  @override
  void setTickRate(TickRatePreset preset) => _rate = preset;

  @override
  bool get isPaused => _paused;

  @override
  void pause() => _paused = true;

  @override
  void resume() => _paused = false;

  @override
  int get instanceCount => 1;

  @override
  Future<void> dispose() async {
    disposed = true;
    await _ticks.close();
  }
}
