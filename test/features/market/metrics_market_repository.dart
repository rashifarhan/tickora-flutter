import 'dart:async';

import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/market/feed_metrics.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/core/market/market_snapshot.dart';

import '../../helpers/fake_market_repository.dart';

/// [FakeMarketRepository] plus a metrics stream the test drives with
/// [emitMetrics] and [failMetrics].
final class MetricsMarketRepository implements MarketRepository {
  final FakeMarketRepository market = FakeMarketRepository();
  final StreamController<FeedMetrics> _metrics =
      StreamController<FeedMetrics>.broadcast();

  bool get hasMetricsListener => _metrics.hasListener;

  void emitMetrics(FeedMetrics metrics) => _metrics.add(metrics);

  void failMetrics() => _metrics.addError(StateError('metrics failed'));

  @override
  Stream<FeedMetrics> get metrics => _metrics.stream;

  @override
  MarketSnapshot get snapshot => market.snapshot;

  @override
  Stream<MarketSnapshot> get snapshots => market.snapshots;

  @override
  TickRatePreset get tickRate => market.tickRate;

  @override
  void setTickRate(TickRatePreset preset) => market.setTickRate(preset);

  @override
  void pause() => market.pause();

  @override
  void resume() => market.resume();

  @override
  Future<void> dispose() async {
    await _metrics.close();
    await market.dispose();
  }
}
