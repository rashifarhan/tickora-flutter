import 'package:flutter/material.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/home/presentation/widgets/summary_figure.dart';

/// Virtual funds | holdings value as two columns split by a thin rule when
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
  /// a label with its ⓘ, or a lakh-scale amount.
  static const double _minColumnEms = 10;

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
            constraints.maxWidth >= 2 * _minColumnEms * em + AppSpacing.xl;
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
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: funds),
              VerticalDivider(
                width: AppSpacing.xl,
                color: context.tradingTheme.rowDivider,
              ),
              Expanded(child: value),
            ],
          ),
        );
      },
    );
  }
}
