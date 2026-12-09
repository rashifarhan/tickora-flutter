import 'package:flutter/material.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// A profit or loss as `▲ +₹1,234.50 (+1.25%)`. The arrow and sign carry
/// the direction as well as the colour, so it never depends on colour alone.
class SignedPnlText extends StatelessWidget {
  const SignedPnlText({
    required this.pnl,
    required this.pnlBps,
    this.style,
    super.key,
  });

  final Money pnl;
  final Bps pnlBps;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    final (arrow, color) = switch (pnl) {
      Money(isPositive: true) => (AppStrings.arrowUp, trading.gain),
      Money(isNegative: true) => (AppStrings.arrowDown, trading.loss),
      _ => (AppStrings.arrowFlat, trading.secondaryText),
    };
    return Text(
      '$arrow ${MoneyFormat.rupees(pnl, signed: true)} '
      '(${MoneyFormat.percent(pnlBps)})',
      style: (style ?? Theme.of(context).textTheme.bodyMedium)?.copyWith(
        color: color,
      ),
    );
  }
}
