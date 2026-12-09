import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/market/feed_metrics.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/features/market/presentation/bloc/feed_diagnostics_cubit.dart';
import 'package:tickora/features/market/presentation/bloc/feed_diagnostics_state.dart';

import '../../metrics_market_repository.dart';

void main() {
  late MetricsMarketRepository repository;
  const metrics = FeedMetrics(
    configuredTicksPerSecond: 10,
    measuredTicksPerSecond: 9,
    feedInstances: 1,
    activeSubscribers: 2,
  );

  setUp(() => repository = MetricsMarketRepository());
  tearDown(() => repository.dispose());

  test('starts measuring at the current preset', () async {
    final cubit = FeedDiagnosticsCubit(repository);
    addTearDown(cubit.close);

    expect(
      cubit.state,
      const FeedDiagnosticsMeasuring(preset: TickRatePreset.normal),
    );
  });

  blocTest<FeedDiagnosticsCubit, FeedDiagnosticsState>(
    'shows each published set of metrics',
    build: () => FeedDiagnosticsCubit(repository),
    act: (_) => repository.emitMetrics(metrics),
    expect: () => [
      const FeedDiagnosticsReady(
        preset: TickRatePreset.normal,
        metrics: metrics,
      ),
    ],
  );

  blocTest<FeedDiagnosticsCubit, FeedDiagnosticsState>(
    'selecting a preset reconfigures the feed and keeps the metrics',
    build: () => FeedDiagnosticsCubit(repository),
    act: (cubit) async {
      repository.emitMetrics(metrics);
      await Future<void>.delayed(Duration.zero);
      cubit.tickRateSelected(TickRatePreset.stress);
    },
    expect: () => [
      const FeedDiagnosticsReady(
        preset: TickRatePreset.normal,
        metrics: metrics,
      ),
      const FeedDiagnosticsReady(
        preset: TickRatePreset.stress,
        metrics: metrics,
      ),
    ],
    verify: (_) => expect(repository.tickRate, TickRatePreset.stress),
  );

  blocTest<FeedDiagnosticsCubit, FeedDiagnosticsState>(
    'a metrics failure is shown as unavailable, not thrown',
    build: () => FeedDiagnosticsCubit(repository),
    act: (_) => repository.failMetrics(),
    expect: () => [
      const FeedDiagnosticsUnavailable(preset: TickRatePreset.normal),
    ],
  );

  test('pause and resume drive the feed', () async {
    final cubit = FeedDiagnosticsCubit(repository);
    addTearDown(cubit.close);

    cubit.pauseRequested();
    expect(repository.snapshot.status, FeedStatus.paused);
    cubit.resumeRequested();
    expect(repository.snapshot.status, FeedStatus.live);
  });

  test('closing stops listening to metrics', () async {
    final cubit = FeedDiagnosticsCubit(repository);
    expect(repository.hasMetricsListener, isTrue);

    await cubit.close();

    expect(repository.hasMetricsListener, isFalse);
  });
}
