import 'package:flutter/material.dart';
import 'package:tickora/core/constants/stock_info.dart';
import 'package:tickora/core/market/widgets/live_change_text.dart';
import 'package:tickora/core/market/widgets/live_price_text.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// One stock in the Markets list: symbol and company on the left, live price
/// and change on the right.
///
/// The row itself never rebuilds on a tick; only its price and change cells
/// do, each selecting this symbol's quote. When the two halves do not fit
/// side by side (narrow window, large text) the price block wraps under the
/// name instead of shrinking.
class MarketRow extends StatelessWidget {
  const MarketRow({required this.stock, required this.onTap, super.key});

  final StockInfo stock;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xxs,
          children: [
            _Identity(stock: stock),
            _LiveQuote(symbol: stock.symbol),
          ],
        ),
      ),
    ),
  );
}

class _Identity extends StatelessWidget {
  const _Identity({required this.stock});

  final StockInfo stock;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          stock.symbol,
          style: textTheme.titleSmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          stock.companyName,
          style: textTheme.bodySmall?.copyWith(
            color: context.tradingTheme.muted,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _LiveQuote extends StatelessWidget {
  const _LiveQuote({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        LivePriceText(symbol: symbol, style: textTheme.titleSmall),
        LiveChangeText(symbol: symbol, style: textTheme.bodySmall),
      ],
    );
  }
}
