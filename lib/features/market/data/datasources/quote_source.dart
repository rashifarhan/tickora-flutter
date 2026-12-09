import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/market/data/models/price_tick.dart';

/// Something that produces price ticks: the random-walk `MockMarketFeed` in
/// the app, or a scripted source that plays an exact sequence in tests.
abstract interface class QuoteSource {
  /// Broadcast stream of ticks, in the order they happen.
  Stream<PriceTick> get ticks;

  /// The latest price of [symbol], or null for a symbol this source does not
  /// quote. Available from construction, before any tick.
  Money? priceOf(String symbol);

  TickRatePreset get tickRate;

  /// Changes the speed of this same source. Prices are kept.
  void setTickRate(TickRatePreset preset);

  bool get isPaused;

  /// Stops ticking and keeps every price.
  void pause();

  /// Starts ticking again from the kept prices.
  void resume();

  /// Live instances of this source's implementation in the process.
  /// Diagnostics shows it; anything other than 1 is a bug.
  int get instanceCount;

  /// Cancels every timer and closes [ticks]. Safe to call twice.
  Future<void> dispose();
}
