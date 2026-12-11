import 'dart:async';

import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/stock_info.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/market/feed_metrics.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/market/quote.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/market/data/datasources/quote_source.dart';
import 'package:tickora/features/market/data/models/price_tick.dart';

/// Folds raw ticks into [MarketSnapshot]s for the whole app.
///
/// - A quote for every stock exists from construction, before any tick.
/// - Ticks are coalesced: at most one snapshot per frame interval, always
///   with a trailing emit, so the newest price is never dropped.
/// - A symbol that did not tick keeps the identical [Quote] instance, so a
///   row selecting it does not rebuild.
final class MarketRepositoryImpl implements MarketRepository {
  factory MarketRepositoryImpl({
    required QuoteSource source,
    required Clock clock,
    List<StockInfo> stocks = StockCatalog.all,
    Duration frameInterval = defaultFrameInterval,
  }) {
    final now = clock.now();
    final quotes = <String, Quote>{
      for (final stock in stocks)
        stock.symbol: _seedQuote(stock, source.priceOf(stock.symbol), now),
    };
    return MarketRepositoryImpl._(
      source: source,
      quotes: quotes,
      frameInterval: frameInterval,
    );
  }

  MarketRepositoryImpl._({
    required QuoteSource source,
    required Map<String, Quote> quotes,
    required this._frameInterval,
  }) : _source = source,
       _quotes = quotes,
       _status = source.isPaused ? FeedStatus.paused : FeedStatus.live,
       _snapshot = MarketSnapshot(
         quotes: quotes,
         version: 0,
         status: source.isPaused ? FeedStatus.paused : FeedStatus.live,
       ) {
    _tickSubscription = source.ticks.listen(_onTick);
  }

  /// One frame at 60 Hz.
  static const Duration defaultFrameInterval = Duration(milliseconds: 16);

  /// How often diagnostics metrics are published.
  static const Duration metricsInterval = Duration(seconds: 1);

  final QuoteSource _source;
  final Duration _frameInterval;

  /// Working copy that ticks are folded into between publishes.
  final Map<String, Quote> _quotes;

  late final StreamSubscription<PriceTick> _tickSubscription;
  final StreamController<MarketSnapshot> _snapshots =
      StreamController<MarketSnapshot>.broadcast();
  late final StreamController<FeedMetrics> _metrics =
      StreamController<FeedMetrics>.broadcast(
        onListen: _startMetrics,
        onCancel: _stopMetrics,
      );

  MarketSnapshot _snapshot;
  FeedStatus _status;
  Timer? _flushTimer;
  Timer? _metricsTimer;
  int _ticksSinceLastMetrics = 0;
  int _subscribers = 0;
  bool _disposed = false;

  @override
  MarketSnapshot get snapshot => _snapshot;

  /// Each listener is counted while subscribed, so diagnostics can show
  /// whether subscriptions leak.
  @override
  Stream<MarketSnapshot> get snapshots => Stream.multi((listener) {
    _subscribers++;
    final subscription = _snapshots.stream.listen(
      listener.addSync,
      onError: listener.addErrorSync,
      onDone: listener.closeSync,
    );
    listener
      ..onPause = subscription.pause
      ..onResume = subscription.resume
      ..onCancel = () {
        _subscribers--;
        // Not returned: cancelling a broadcast subscription has nothing to
        // wait for, and a returned future would hold back this listener's
        // done event.
        unawaited(subscription.cancel());
      };
  }, isBroadcast: true);

  @override
  Stream<FeedMetrics> get metrics => _metrics.stream;

  @override
  TickRatePreset get tickRate => _source.tickRate;

  @override
  void setTickRate(TickRatePreset preset) {
    if (_disposed) return;
    _source.setTickRate(preset);
  }

  @override
  void pause() {
    if (_disposed || _status == FeedStatus.paused) return;
    _source.pause();
    // Publish now, folding in any pending ticks, so the paused status and
    // the last prices arrive together.
    _cancelFlush();
    _publish(FeedStatus.paused);
  }

  @override
  void resume() {
    if (_disposed || _status == FeedStatus.live) return;
    _source.resume();
    _publish(FeedStatus.live);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _cancelFlush();
    _stopMetrics();
    // Start every teardown step now rather than one after another, so the
    // feed stops ticking even if an earlier step completes late.
    await Future.wait([
      _tickSubscription.cancel(),
      _source.dispose(),
      _snapshots.close(),
      _metrics.close(),
    ]);
  }

  void _onTick(PriceTick tick) {
    final previous = _quotes[tick.symbol];
    if (previous == null) return;
    _quotes[tick.symbol] = Quote(
      symbol: tick.symbol,
      ltp: tick.price,
      previousClose: previous.previousClose,
      previousTick: previous.ltp,
      seq: previous.seq + 1,
      updatedAt: tick.at,
    );
    _ticksSinceLastMetrics++;
    _flushTimer ??= Timer(_frameInterval, _flush);
  }

  void _flush() {
    _flushTimer = null;
    _publish(_status);
  }

  void _cancelFlush() {
    _flushTimer?.cancel();
    _flushTimer = null;
  }

  void _publish(FeedStatus status) {
    _status = status;
    _snapshot = MarketSnapshot(
      quotes: _quotes,
      version: _snapshot.version + 1,
      status: status,
    );
    _snapshots.add(_snapshot);
  }

  void _startMetrics() {
    // The first figure covers a full second; a partial window would
    // under-report the rate.
    _ticksSinceLastMetrics = 0;
    _metricsTimer = Timer.periodic(metricsInterval, (_) => _publishMetrics());
  }

  void _stopMetrics() {
    _metricsTimer?.cancel();
    _metricsTimer = null;
  }

  void _publishMetrics() {
    final measured = _ticksSinceLastMetrics;
    _ticksSinceLastMetrics = 0;
    _metrics.add(
      FeedMetrics(
        configuredTicksPerSecond: _source.tickRate.ticksPerSecondTotal,
        measuredTicksPerSecond: measured,
        feedInstances: _source.instanceCount,
        activeSubscribers: _subscribers,
      ),
    );
  }

  static Quote _seedQuote(StockInfo stock, Money? current, DateTime now) {
    final ltp = current ?? stock.seedPrice;
    return Quote(
      symbol: stock.symbol,
      ltp: ltp,
      previousClose: stock.seedPrice,
      previousTick: ltp,
      seq: 0,
      updatedAt: now,
    );
  }
}
