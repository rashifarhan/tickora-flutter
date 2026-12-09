import 'package:flutter/material.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// A profit or loss as `▲ +₹1,234.50 (+1.25%)`. Direction is carried by the
/// arrow and sign as well as the colour, so it never depends on colour alone.
/// The percentage wraps onto its own line when space is short.
class PnlText extends StatelessWidget {
  const PnlText({required this.pnl, this.pnlBps, this.style, super.key});

  final Money pnl;

  /// Omitted for figures without a meaningful base, such as realised P&L.
  final Bps? pnlBps;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    final (arrow, color) = switch (pnl) {
      Money(isPositive: true) => (AppStrings.arrowUp, trading.gain),
      Money(isNegative: true) => (AppStrings.arrowDown, trading.loss),
      _ => (AppStrings.arrowFlat, trading.secondaryText),
    };
    final bps = pnlBps;
    final amount = '$arrow ${MoneyFormat.rupees(pnl, signed: true)}';
    return Text(
      bps == null ? amount : '$amount (${MoneyFormat.percent(bps)})',
      style: (style ?? Theme.of(context).textTheme.bodyMedium)?.copyWith(
        color: color,
      ),
    );
  }
}
