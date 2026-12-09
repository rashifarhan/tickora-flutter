import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/market/feed_metrics.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/features/market/presentation/bloc/feed_diagnostics_state.dart';

/// Backs the diagnostics sheet. It exists only while the sheet is open, so
/// the repository measures and publishes metrics only then.
class FeedDiagnosticsCubit extends Cubit<FeedDiagnosticsState> {
  FeedDiagnosticsCubit(this._repository)
    : super(FeedDiagnosticsMeasuring(preset: _repository.tickRate)) {
    _subscription = _repository.metrics.listen(
      _onMetrics,
      onError: _onMetricsError,
    );
  }

  final MarketRepository _repository;
  late final StreamSubscription<FeedMetrics> _subscription;

  /// Reconfigures the one feed; prices carry on from where they are.
  void tickRateSelected(TickRatePreset preset) {
    _repository.setTickRate(preset);
    emit(state.withPreset(preset));
  }

  void pauseRequested() => _repository.pause();

  void resumeRequested() => _repository.resume();

  void _onMetrics(FeedMetrics metrics) =>
      emit(FeedDiagnosticsReady(preset: state.preset, metrics: metrics));

  void _onMetricsError(Object error, StackTrace stackTrace) {
    AppLogger.error('Feed metrics failed', error, stackTrace);
    emit(FeedDiagnosticsUnavailable(preset: state.preset));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
