import 'package:flutter/material.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// Virtual funds and holdings value inside the hero card: two columns when
/// both fit at the current text size, stacked otherwise.
class FundsAndHoldings extends StatelessWidget {
  const FundsAndHoldings({
    required this.virtualFunds,
    required this.holdingsValue,
    super.key,
  });

  final Money virtualFunds;
  final Money holdingsValue;

  /// Narrowest a column may get, in multiples of the scaled body font size:
  /// a lakh-scale amount in the figure style.
  static const double _minColumnEms = 9;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final em = MediaQuery.textScalerOf(context)
        .scale(textTheme.bodyMedium?.fontSize ?? AppSpacing.md);
    final funds = _HeroFigure(
      label: HomeStrings.virtualFunds,
      amount: virtualFunds,
    );
    final value = _HeroFigure(
      label: HomeStrings.holdingsValue,
      amount: holdingsValue,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= 2 * _minColumnEms * em + AppSpacing.lg;
        if (!sideBySide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              funds,
              const SizedBox(height: AppSpacing.sm),
              value,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: funds),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: value),
          ],
        );
      },
    );
  }
}

/// A muted label above an amount, in the hero's colours.
class _HeroFigure extends StatelessWidget {
  const _HeroFigure({required this.label, required this.amount});

  final String label;
  final Money amount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trading = context.tradingTheme;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(color: trading.onHeroMuted),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            MoneyFormat.rupees(amount),
            style: textTheme.titleLarge?.copyWith(color: trading.onHeroFill),
          ),
        ],
      ),
    );
  }
}
