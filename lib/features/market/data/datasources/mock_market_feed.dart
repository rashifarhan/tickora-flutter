import 'dart:async';
import 'dart:math' as math;

import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/stock_info.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/market/data/datasources/quote_source.dart';
import 'package:tickora/features/market/data/models/price_tick.dart';

/// The simulated exchange: a bounded random walk per stock on the NSE
/// ₹0.05 grid.
///
/// Everything random comes from the injected [math.Random] and every timestamp
/// from the injected [Clock], so the same seed under the same (fake) time
/// produces the same tick sequence.
///
/// Each stock has its own one-shot timer, re-armed after every tick with a
/// jittered delay, so ticks do not arrive in lockstep. Changing the rate,
/// pausing and resuming re-arm those timers on this same instance; prices are
/// never reset.
final class MockMarketFeed implements QuoteSource {
  MockMarketFeed({
    required this._random,
    required this._clock,
    List<StockInfo> stocks = StockCatalog.all,
    TickRatePreset initialRate = TickRatePreset.normal,
  }) : _rate = initialRate,
       _stocks = List.unmodifiable(stocks),
       _prices = {for (final stock in stocks) stock.symbol: stock.seedPrice},
       _bands = {for (final stock in stocks) stock.symbol: _bandOf(stock)} {
    _liveInstances++;
    _armAll();
  }

  /// Largest move of one tick, in basis points of the current price (0.15%).
  static const int maxMoveBps = 15;

  /// How far a price may drift from the previous close (±20%).
  static const int bandBps = 2000;

  static const int _bpsPerUnit = 10000;

  static int _liveInstances = 0;

  /// Feeds constructed and not yet disposed in this process.
  static int get liveInstances => _liveInstances;

  final math.Random _random;
  final Clock _clock;
  final List<StockInfo> _stocks;
  final Map<String, Money> _prices;
  final Map<String, _Band> _bands;
  final Map<String, Timer> _timers = {};

  // Synchronous: the repository folds each tick in the timer callback that
  // produced it, so no extra event-loop hop is added per tick.
  final StreamController<PriceTick> _ticks =
      StreamController<PriceTick>.broadcast(sync: true);

  TickRatePreset _rate;
  bool _paused = false;
  bool _disposed = false;

  @override
  Stream<PriceTick> get ticks => _ticks.stream;

  @override
  Money? priceOf(String symbol) => _prices[symbol];

  @override
  TickRatePreset get tickRate => _rate;

  @override
  bool get isPaused => _paused;

  @override
  int get instanceCount => _liveInstances;

  /// Timers currently armed; one per stock while running, none while paused.
  int get activeTimerCount => _timers.values.where((t) => t.isActive).length;

  @override
  void setTickRate(TickRatePreset preset) {
    if (_disposed || preset == _rate) return;
    _rate = preset;
    _cancelAll();
    if (!_paused) _armAll();
  }

  @override
  void pause() {
    if (_disposed || _paused) return;
    _paused = true;
    _cancelAll();
  }

  @override
  void resume() {
    if (_disposed || !_paused) return;
    _paused = false;
    _armAll();
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _liveInstances--;
    _cancelAll();
    await _ticks.close();
  }

  void _armAll() => _stocks.forEach(_arm);

  void _arm(StockInfo stock) {
    _timers[stock.symbol] = Timer(_jittered(_rate.intervalPerStock), () {
      _tick(stock);
    });
  }

  void _cancelAll() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }

  /// A delay uniform in [0.5, 1.5) × [base]: it averages to the configured
  /// rate while keeping the stocks out of step.
  Duration _jittered(Duration base) {
    final micros = base.inMicroseconds;
    return Duration(microseconds: micros ~/ 2 + _random.nextInt(micros));
  }

  void _tick(StockInfo stock) {
    final price = _nextPrice(stock);
    _prices[stock.symbol] = price;
    // Re-arm before emitting: a listener that pauses or retunes the feed in
    // response to this tick then cancels the new timer instead of racing it.
    _arm(stock);
    _ticks.add(PriceTick(symbol: stock.symbol, price: price, at: _clock.now()));
  }

  Money _nextPrice(StockInfo stock) {
    final current = (_prices[stock.symbol] ?? stock.seedPrice).paise;
    final band = _bands[stock.symbol] ?? _bandOf(stock);
    final tick = kTickSize.paise;
    // At least one grid step, so a very cheap stock can still move.
    final maxSteps = math.max(1, current * maxMoveBps ~/ _bpsPerUnit ~/ tick);
    final steps = _random.nextInt(2 * maxSteps + 1) - maxSteps;
    final next = current + steps * tick;
    return Money(math.min(band.ceiling, math.max(band.floor, next)));
  }

  /// The ±[bandBps] corridor around the previous close, snapped inwards to
  /// the tick grid and never below one tick.
  static _Band _bandOf(StockInfo stock) {
    final close = stock.seedPrice.paise;
    final tick = kTickSize.paise;
    final lowExact = _ceilDiv(close * (_bpsPerUnit - bandBps), _bpsPerUnit);
    final highExact = close * (_bpsPerUnit + bandBps) ~/ _bpsPerUnit;
    return _Band(
      floor: math.max(tick, _ceilDiv(lowExact, tick) * tick),
      ceiling: highExact ~/ tick * tick,
    );
  }

  static int _ceilDiv(int numerator, int denominator) =>
      (numerator + denominator - 1) ~/ denominator;
}

/// Inclusive price limits in paise.
final class _Band {
  const _Band({required this.floor, required this.ceiling});

  final int floor;
  final int ceiling;
}
