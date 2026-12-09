import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/market/feed_metrics.dart';
import 'package:tickora/core/market/market_snapshot.dart';

/// The single source of prices for the whole app.
///
/// Exactly one implementation instance exists per process. Nothing else may
/// create, cache or derive its own prices.
abstract interface class MarketRepository {
  /// The current snapshot. Available synchronously from construction and
  /// always contains every catalog symbol.
  MarketSnapshot get snapshot;

  /// Broadcast stream of snapshots, at most one per frame interval, with a
  /// trailing emit so the latest price always arrives.
  Stream<MarketSnapshot> get snapshots;

  TickRatePreset get tickRate;

  /// Reconfigures the same feed instance; prices are kept.
  void setTickRate(TickRatePreset preset);

  void pause();

  void resume();

  /// Diagnostics only, at most once per second.
  Stream<FeedMetrics> get metrics;

  Future<void> dispose();
}
