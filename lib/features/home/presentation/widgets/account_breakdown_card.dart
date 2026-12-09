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
import 'package:tickora/features/home/presentation/widgets/funds_and_holdings.dart';
import 'package:tickora/features/home/presentation/widgets/prices_paused_note.dart';
import 'package:tickora/features/home/presentation/widgets/signed_pnl_text.dart';
import 'package:tickora/features/home/presentation/widgets/summary_figure.dart';

/// The white card under the hero: virtual funds and holdings value, then
/// unrealised P&L (or why there is none) and the paused-prices note.
class AccountBreakdownCard extends StatelessWidget {
  const AccountBreakdownCard({
    required this.summary,
    required this.pricesPaused,
    required this.onTap,
    super.key,
  });

  final AccountSummary summary;
  final bool pricesPaused;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final holdings = summary.holdings;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FundsAndHoldings(
                virtualFunds: summary.virtualFunds,
                holdingsValue: holdings.currentValue,
              ),
              Divider(
                height: AppSpacing.lg,
                color: context.tradingTheme.rowDivider,
              ),
              if (summary.hasHoldings)
                SummaryFigure.inline(
                  label: HomeStrings.unrealisedPnl,
                  entry: Glossary.unrealisedPnl,
                  value: SignedPnlText(
                    pnl: holdings.pnl,
                    pnlBps: holdings.pnlBps,
                    style: Theme.of(context).textTheme.titleSmall,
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
        ),
      ),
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
        builder: (context, audience) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
          child: Text(
            switch (audience) {
              HomeAudience.firstTime => HomeStrings.firstTimeFundsNote(
                MoneyFormat.rupees(startingFunds),
              ),
              HomeAudience.returning || null => HomeStrings.noHoldingsNote,
            },
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.tradingTheme.secondaryText),
          ),
        ),
      );
}
