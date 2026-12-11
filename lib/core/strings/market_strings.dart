import 'package:tickora/core/constants/tick_rate_preset.dart';

/// Copy for the market and diagnostics feature.
///
/// Shared copy stays in `AppStrings`.
abstract final class MarketStrings {
  // Markets list
  static const String columnStock = 'Stock';
  static const String columnPrice = 'Price';
  static const String columnChange = 'Change';

  /// Breadth labels; the arrow keeps direction readable without colour.
  /// Non-breaking spaces keep each label whole when the line wraps.
  static String rising(int count) => '▲\u00A0$count\u00A0rising';
  static String falling(int count) => '$count\u00A0falling\u00A0▼';
  static String unchanged(int count) => '$count\u00A0unchanged';

  /// Market breadth, e.g. `▲ 6 up · ▼ 3 down · 1 unchanged`.
  static String breadth({
    required int advancing,
    required int declining,
    required int unchanged,
  }) => '▲ $advancing up · ▼ $declining down · $unchanged unchanged';

  static const String openDiagnostics = 'Feed diagnostics';

  // Paused feed
  static const String feedPausedTitle = 'Prices are paused';
  static const String feedPausedMessage =
      'The simulated feed is not moving. Prices show their last value.';
  static const String resumeFeed = 'Resume prices';
  static const String pauseFeed = 'Pause prices';

  // States
  static const String emptyTitle = 'No stocks to show';
  static const String emptyMessage =
      'The simulated market has no listed stocks right now.';
  static const String errorTitle = 'Prices could not be loaded';
  static const String errorMessage =
      'Some stocks have no simulated price yet. Try again to reload the list.';

  // Diagnostics
  static const String diagnosticsTitle = 'Feed diagnostics';
  static const String diagnosticsIntro =
      'How the simulated price feed is running. Figures refresh once a '
      'second while this sheet is open.';
  static const String tickRateTitle = 'Tick rate';
  static const String metricsTitle = 'Live figures';
  static const String feedStatus = 'Feed';
  static const String statusLive = 'Live';
  static const String statusPaused = 'Paused';
  static const String configuredRate = 'Configured rate';
  static const String measuredRate = 'Measured rate (last second)';
  static const String feedInstances = 'Feed instances';
  static const String subscribers = 'Price stream subscribers';
  static const String measuring = 'Measuring…';
  static const String metricsUnavailable =
      'Live figures are unavailable. Close and reopen this sheet to retry.';

  static String ticksPerSecond(int ticks) => '$ticks ticks/s';

  static String count(int value) => '$value';

  /// `Stress · 50 ticks/s`.
  static String presetLabel(TickRatePreset preset) {
    final name = switch (preset) {
      TickRatePreset.normal => 'Normal',
      TickRatePreset.stress => 'Stress',
      TickRatePreset.extreme => 'Extreme',
    };
    return '$name · ${ticksPerSecond(preset.ticksPerSecondTotal)}';
  }
}
