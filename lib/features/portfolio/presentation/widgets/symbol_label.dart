import 'package:flutter/material.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// The stock symbol with its company name underneath, and an optional small
/// [trailing] widget (such as a Buy/Sell pill) beside the symbol.
class SymbolLabel extends StatelessWidget {
  const SymbolLabel({required this.symbol, this.trailing, super.key});

  final String symbol;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final companyName = StockCatalog.bySymbol(symbol)?.companyName;
    final trailing = this.trailing;
    final symbolText = Text(symbol, style: textTheme.titleSmall);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (trailing == null)
          symbolText
        else
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [symbolText, trailing],
          ),
        if (companyName != null)
          Text(
            companyName,
            style: textTheme.bodySmall?.copyWith(
              color: context.tradingTheme.muted,
            ),
          ),
      ],
    );
  }
}
