import 'dart:async';

import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/market/feed_metrics.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/market/quote.dart';
import 'package:tickora/core/money/money.dart';

/// A deterministic market for tests: every catalog stock at its seed price,
/// and prices change only when a test calls [setPrice].
final class FakeMarketRepository implements MarketRepository {
  FakeMarketRepository({DateTime? now})
    : _now = now ?? DateTime.utc(2026, 12, 9, 10),
      _snapshot = MarketSnapshot(
        quotes: {
          for (final stock in StockCatalog.all)
            stock.symbol: Quote(
              symbol: stock.symbol,
              ltp: stock.seedPrice,
              previousClose: stock.seedPrice,
              previousTick: stock.seedPrice,
              seq: 0,
              updatedAt: now ?? DateTime.utc(2026, 12, 9, 10),
            ),
        },
        version: 0,
        status: FeedStatus.live,
      );

  final DateTime _now;
  final StreamController<MarketSnapshot> _snapshots =
      StreamController<MarketSnapshot>.broadcast();
  MarketSnapshot _snapshot;
  TickRatePreset _tickRate = TickRatePreset.normal;

  @override
  MarketSnapshot get snapshot => _snapshot;

  @override
  Stream<MarketSnapshot> get snapshots => _snapshots.stream;

  @override
  TickRatePreset get tickRate => _tickRate;

  @override
  Stream<FeedMetrics> get metrics => const Stream.empty();

  /// Publishes a tick for [symbol] at [ltp], keeping every other quote.
  void setPrice(String symbol, Money ltp) {
    final previous = _snapshot.quoteOf(symbol);
    if (previous == null) throw ArgumentError.value(symbol, 'symbol');
    _publish(
      quotes: {
        ..._snapshot.quotes,
        symbol: Quote(
          symbol: symbol,
          ltp: ltp,
          previousClose: previous.previousClose,
          previousTick: previous.ltp,
          seq: previous.seq + 1,
          updatedAt: _now,
        ),
      },
      status: _snapshot.status,
    );
  }

  @override
  void setTickRate(TickRatePreset preset) => _tickRate = preset;

  @override
  void pause() => _publish(quotes: _snapshot.quotes, status: FeedStatus.paused);

  @override
  void resume() => _publish(quotes: _snapshot.quotes, status: FeedStatus.live);

  void _publish({
    required Map<String, Quote> quotes,
    required FeedStatus status,
  }) {
    _snapshot = MarketSnapshot(
      quotes: quotes,
      version: _snapshot.version + 1,
      status: status,
    );
    _snapshots.add(_snapshot);
  }

  @override
  Future<void> dispose() => _snapshots.close();
}
