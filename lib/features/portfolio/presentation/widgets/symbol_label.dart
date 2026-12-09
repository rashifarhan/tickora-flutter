import 'package:flutter/material.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// The stock symbol with its company name underneath.
class SymbolLabel extends StatelessWidget {
  const SymbolLabel({required this.symbol, super.key});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final companyName = StockCatalog.bySymbol(symbol)?.companyName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(symbol, style: textTheme.titleSmall),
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
