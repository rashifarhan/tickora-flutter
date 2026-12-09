import 'package:flutter/material.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// `Overall ▲ +₹7.85 (+0.01%)` on a translucent pill. On the green hero the
/// arrow and sign carry the direction; gain/loss colours would not read on
/// green, so the text stays in the hero's own colour.
///
/// The word, the amount and the percentage wrap as whole pieces at large text
/// sizes, so a sign is never split from its amount.
class OverallChangePill extends StatelessWidget {
  const OverallChangePill({
    required this.change,
    required this.changeBps,
    super.key,
  });

  final Money change;
  final Bps changeBps;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    final style = Theme.of(context).textTheme.labelLarge
        ?.copyWith(color: trading.onHeroFill);
    final arrow = switch (change) {
      Money(isPositive: true) => AppStrings.arrowUp,
      Money(isNegative: true) => AppStrings.arrowDown,
      _ => AppStrings.arrowFlat,
    };
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: trading.heroPillFill,
          // A pill on one line; a rounded block, not a blob, when it wraps.
          borderRadius: AppRadii.input,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xxs,
          ),
          child: Wrap(
            spacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(HomeStrings.overall, style: style),
              _Figure(
                text: HomeStrings.overallAmount(
                  arrow,
                  MoneyFormat.rupees(change, signed: true),
                ),
                style: style,
              ),
              _Figure(
                text: HomeStrings.overallPercent(
                  MoneyFormat.percent(changeBps),
                ),
                style: style,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One figure kept on a single line; it scales down only if it alone is
/// wider than the pill.
class _Figure extends StatelessWidget {
  const _Figure({required this.text, required this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, style: style, softWrap: false),
  );
}
