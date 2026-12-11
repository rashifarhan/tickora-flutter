import 'package:equatable/equatable.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/market/feed_metrics.dart';

/// What the diagnostics sheet shows. [preset] is known at once; live figures
/// arrive after the first full second of measurement.
sealed class FeedDiagnosticsState extends Equatable {
  const FeedDiagnosticsState({required this.preset});

  final TickRatePreset preset;

  /// The same state with another rate selected.
  FeedDiagnosticsState withPreset(TickRatePreset preset) => switch (this) {
    FeedDiagnosticsMeasuring() => FeedDiagnosticsMeasuring(preset: preset),
    FeedDiagnosticsReady(:final metrics) => FeedDiagnosticsReady(
      preset: preset,
      metrics: metrics,
    ),
    FeedDiagnosticsUnavailable() => FeedDiagnosticsUnavailable(preset: preset),
  };

  @override
  List<Object> get props => [preset];
}

/// Waiting for the first one-second window to close.
final class FeedDiagnosticsMeasuring extends FeedDiagnosticsState {
  const FeedDiagnosticsMeasuring({required super.preset});
}

final class FeedDiagnosticsReady extends FeedDiagnosticsState {
  const FeedDiagnosticsReady({required super.preset, required this.metrics});

  final FeedMetrics metrics;

  @override
  List<Object> get props => [preset, metrics];
}

/// The metrics stream failed; the controls still work.
final class FeedDiagnosticsUnavailable extends FeedDiagnosticsState {
  const FeedDiagnosticsUnavailable({required super.preset});
}
