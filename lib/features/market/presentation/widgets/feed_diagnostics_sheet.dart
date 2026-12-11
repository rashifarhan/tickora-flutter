import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/strings/market_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/max_content_width.dart';
import 'package:tickora/features/market/presentation/bloc/feed_diagnostics_cubit.dart';
import 'package:tickora/features/market/presentation/bloc/feed_diagnostics_state.dart';
import 'package:tickora/features/market/presentation/widgets/diagnostics_metric_row.dart';

/// Reviewer-facing view of the one simulated feed: tick-rate presets,
/// configured vs measured rate, feed instances, subscribers and pause.
///
/// Its cubit lives only while the sheet is open, so metrics are measured and
/// rebuilt (at most once a second) only here.
class FeedDiagnosticsSheet extends StatelessWidget {
  const FeedDiagnosticsSheet({super.key});

  /// Opens the sheet. Needs a [MarketRepository] provided above [context].
  static Future<void> show(BuildContext context) {
    final repository = context.read<MarketRepository>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => BlocProvider(
        create: (_) => FeedDiagnosticsCubit(repository),
        child: const FeedDiagnosticsSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MaxContentWidth(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              MarketStrings.diagnosticsTitle,
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              MarketStrings.diagnosticsIntro,
              style: textTheme.bodyMedium?.copyWith(
                color: context.tradingTheme.muted,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(MarketStrings.tickRateTitle, style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            const _PresetChips(),
            const SizedBox(height: AppSpacing.lg),
            Text(MarketStrings.metricsTitle, style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            const _FeedStatusRow(),
            const _Metrics(),
            const SizedBox(height: AppSpacing.md),
            const _PauseToggle(),
          ],
        ),
      ),
    );
  }
}

class _PresetChips extends StatelessWidget {
  const _PresetChips();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<FeedDiagnosticsCubit, FeedDiagnosticsState, TickRatePreset>(
        selector: (state) => state.preset,
        builder: (context, selected) => Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final preset in TickRatePreset.values)
              ChoiceChip(
                label: Text(MarketStrings.presetLabel(preset)),
                selected: preset == selected,
                onSelected: (_) => context
                    .read<FeedDiagnosticsCubit>()
                    .tickRateSelected(preset),
              ),
          ],
        ),
      );
}

class _FeedStatusRow extends StatelessWidget {
  const _FeedStatusRow();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<MarketCubit, MarketSnapshot, FeedStatus>(
        selector: (snapshot) => snapshot.status,
        builder: (context, status) => DiagnosticsMetricRow(
          label: MarketStrings.feedStatus,
          value: switch (status) {
            FeedStatus.live => MarketStrings.statusLive,
            FeedStatus.paused => MarketStrings.statusPaused,
          },
        ),
      );
}

class _Metrics extends StatelessWidget {
  const _Metrics();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<FeedDiagnosticsCubit, FeedDiagnosticsState>(
        builder: (context, state) {
          final configured = DiagnosticsMetricRow(
            label: MarketStrings.configuredRate,
            value: MarketStrings.ticksPerSecond(
              state.preset.ticksPerSecondTotal,
            ),
          );
          final (measured, instances, subscribers) = switch (state) {
            FeedDiagnosticsReady(:final metrics) => (
              MarketStrings.ticksPerSecond(metrics.measuredTicksPerSecond),
              MarketStrings.count(metrics.feedInstances),
              MarketStrings.count(metrics.activeSubscribers),
            ),
            FeedDiagnosticsMeasuring() || FeedDiagnosticsUnavailable() => (
              MarketStrings.measuring,
              MarketStrings.measuring,
              MarketStrings.measuring,
            ),
          };
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              configured,
              if (state is FeedDiagnosticsUnavailable)
                Text(
                  MarketStrings.metricsUnavailable,
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else ...[
                DiagnosticsMetricRow(
                  label: MarketStrings.measuredRate,
                  value: measured,
                ),
                DiagnosticsMetricRow(
                  label: MarketStrings.feedInstances,
                  value: instances,
                ),
                DiagnosticsMetricRow(
                  label: MarketStrings.subscribers,
                  value: subscribers,
                ),
              ],
            ],
          );
        },
      );
}

class _PauseToggle extends StatelessWidget {
  const _PauseToggle();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<MarketCubit, MarketSnapshot, FeedStatus>(
        selector: (snapshot) => snapshot.status,
        builder: (context, status) {
          final cubit = context.read<FeedDiagnosticsCubit>();
          return switch (status) {
            FeedStatus.live => OutlinedButton.icon(
              onPressed: cubit.pauseRequested,
              icon: const Icon(Icons.pause),
              label: const Text(MarketStrings.pauseFeed),
            ),
            FeedStatus.paused => OutlinedButton.icon(
              onPressed: cubit.resumeRequested,
              icon: const Icon(Icons.play_arrow),
              label: const Text(MarketStrings.resumeFeed),
            ),
          };
        },
      );
}
