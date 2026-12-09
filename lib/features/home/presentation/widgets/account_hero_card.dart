import 'package:flutter/material.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/home/domain/entities/account_summary.dart';
import 'package:tickora/features/home/presentation/widgets/overall_change_pill.dart';

/// The green hero: total account value, and how far it is from the starting
/// virtual funds. Tapping opens the Portfolio tab.
class AccountHeroCard extends StatelessWidget {
  const AccountHeroCard({
    required this.summary,
    required this.onTap,
    super.key,
  });

  final AccountSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trading = context.tradingTheme;
    final onHero = trading.onHeroFill;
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
                  HomeStrings.accountValue,
                  style: textTheme.titleSmall?.copyWith(color: onHero),
                ),
                const SizedBox(height: AppSpacing.xxs),
                // A lone figure: allowed to scale down rather than clip.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    MoneyFormat.rupees(summary.accountValue),
                    style: textTheme.displaySmall?.copyWith(color: onHero),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OverallChangePill(
                      change: summary.overallChange,
                      changeBps: summary.overallChangeBps,
                    ),
                    Text(
                      HomeStrings.sinceStart(
                        MoneyFormat.rupees(summary.startingFunds),
                      ),
                      style: textTheme.bodySmall?.copyWith(color: onHero),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
