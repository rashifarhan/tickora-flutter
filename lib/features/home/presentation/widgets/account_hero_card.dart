import 'package:flutter/material.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/home/domain/entities/account_summary.dart';
import 'package:tickora/features/home/presentation/widgets/funds_and_holdings.dart';
import 'package:tickora/features/home/presentation/widgets/prices_paused_note.dart';

/// The one green card at the top of Home: total account value, how far it is
/// from the starting virtual funds, and what it is made of (virtual funds and
/// holdings value). Tapping opens the Portfolio tab.
///
/// The change line stays in the hero's own colour: gain/loss colours would
/// not read on green, so the arrow and the sign carry the direction.
class AccountHeroCard extends StatelessWidget {
  const AccountHeroCard({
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
    final textTheme = Theme.of(context).textTheme;
    final trading = context.tradingTheme;
    return Semantics(
      hint: HomeStrings.openPortfolio,
      child: Material(
        color: trading.heroFill,
        borderRadius: AppRadii.card,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  HomeStrings.accountValueLabel,
                  semanticsLabel: HomeStrings.accountValue,
                  style: textTheme.labelLarge?.copyWith(
                    color: trading.onHeroMuted,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                // A lone figure: allowed to scale down rather than clip.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    MoneyFormat.rupees(summary.accountValue),
                    style: textTheme.displaySmall?.copyWith(
                      color: trading.onHeroFill,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _OverallChange(summary: summary),
                Divider(height: AppSpacing.xl, color: trading.heroDivider),
                FundsAndHoldings(
                  virtualFunds: summary.virtualFunds,
                  holdingsValue: summary.holdings.currentValue,
                ),
                if (pricesPaused) ...[
                  const SizedBox(height: AppSpacing.md),
                  PricesPausedNote(color: trading.onHeroMuted),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// `▲ +₹7.85 (+0.01%) overall`; screen readers also hear the starting
/// funds it is measured from.
class _OverallChange extends StatelessWidget {
  const _OverallChange({required this.summary});

  final AccountSummary summary;

  @override
  Widget build(BuildContext context) {
    final amount = MoneyFormat.rupees(summary.overallChange, signed: true);
    final percent = MoneyFormat.percent(summary.overallChangeBps);
    final arrow = switch (summary.overallChange) {
      Money(isPositive: true) => AppStrings.arrowUp,
      Money(isNegative: true) => AppStrings.arrowDown,
      _ => AppStrings.arrowFlat,
    };
    return Text(
      HomeStrings.overallLine(arrow, amount, percent),
      semanticsLabel: HomeStrings.overallSemantics(
        amount,
        percent,
        MoneyFormat.rupees(summary.startingFunds),
      ),
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: context.tradingTheme.onHeroMuted,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
