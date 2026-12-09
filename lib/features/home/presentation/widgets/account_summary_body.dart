import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/home/domain/entities/account_summary.dart';
import 'package:tickora/features/home/domain/entities/home_audience.dart';
import 'package:tickora/features/home/presentation/bloc/home_guidance_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/home_guidance_state.dart';
import 'package:tickora/features/home/presentation/widgets/prices_paused_note.dart';
import 'package:tickora/features/home/presentation/widgets/signed_pnl_text.dart';
import 'package:tickora/features/home/presentation/widgets/summary_figure.dart';

/// The figures of a loaded account summary. Renders only; every number
/// comes from [summary].
class AccountSummaryBody extends StatelessWidget {
  const AccountSummaryBody({
    required this.summary,
    required this.pricesPaused,
    super.key,
  });

  final AccountSummary summary;
  final bool pricesPaused;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = context.tradingTheme.muted;
    final holdings = summary.holdings;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            HomeStrings.accountValue,
            style: textTheme.labelMedium?.copyWith(color: muted),
          ),
          // A lone figure: allowed to scale down rather than clip.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              MoneyFormat.rupees(summary.accountValue),
              style: textTheme.displaySmall,
            ),
          ),
          Text(
            HomeStrings.accountValueNote,
            style: textTheme.bodySmall?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.sm),
          _FundsAndHoldings(
            virtualFunds: summary.virtualFunds,
            holdingsValue: holdings.currentValue,
          ),
          const SizedBox(height: AppSpacing.xs),
          if (summary.hasHoldings)
            SummaryFigure(
              label: HomeStrings.unrealisedPnl,
              entry: Glossary.unrealisedPnl,
              value: SignedPnlText(
                pnl: holdings.pnl,
                pnlBps: holdings.pnlBps,
                style: textTheme.titleSmall,
              ),
            )
          else
            _NoHoldingsNote(startingFunds: summary.virtualFunds),
          if (pricesPaused) ...[
            const SizedBox(height: AppSpacing.sm),
            const PricesPausedNote(),
          ],
        ],
      ),
    );
  }
}

/// Funds and holdings value side by side when both fit at the current text
/// size, stacked otherwise.
class _FundsAndHoldings extends StatelessWidget {
  const _FundsAndHoldings({
    required this.virtualFunds,
    required this.holdingsValue,
  });

  final Money virtualFunds;
  final Money holdingsValue;

  /// Narrowest a column may get, in multiples of the scaled body font size:
  /// a label with its ⓘ, or a lakh-scale amount.
  static const double _minColumnEms = 11;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final em = MediaQuery.textScalerOf(context)
        .scale(textTheme.bodyMedium?.fontSize ?? AppSpacing.md);
    final funds = SummaryFigure(
      label: HomeStrings.virtualFunds,
      entry: Glossary.availableFunds,
      value: Text(
        MoneyFormat.rupees(virtualFunds),
        style: textTheme.titleSmall,
      ),
    );
    final value = SummaryFigure(
      label: HomeStrings.holdingsValue,
      entry: Glossary.currentValue,
      value: Text(
        MoneyFormat.rupees(holdingsValue),
        style: textTheme.titleSmall,
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= 2 * _minColumnEms * em + AppSpacing.sm;
        if (!sideBySide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              funds,
              const SizedBox(height: AppSpacing.xs),
              value,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: funds),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: value),
          ],
        );
      },
    );
  }
}

/// Instead of a P&L line when no shares are held: why there is none.
/// First-time users see their starting funds explained.
class _NoHoldingsNote extends StatelessWidget {
  const _NoHoldingsNote({required this.startingFunds});

  final Money startingFunds;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<HomeGuidanceCubit, HomeGuidanceState, HomeAudience?>(
        selector: (state) => switch (state) {
          HomeGuidanceLoading() => null,
          HomeGuidanceReady(:final audience) => audience,
        },
        builder: (context, audience) => Text(
          switch (audience) {
            HomeAudience.firstTime => HomeStrings.firstTimeFundsNote(
              MoneyFormat.rupees(startingFunds),
            ),
            HomeAudience.returning || null => HomeStrings.noHoldingsNote,
          },
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.tradingTheme.secondaryText),
        ),
      );
}
