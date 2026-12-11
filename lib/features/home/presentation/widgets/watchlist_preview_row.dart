import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/market/widgets/live_price_text.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/home/presentation/widgets/live_change_percent_text.dart';

/// One stock of the active watchlist: symbol and company, live price and
/// change %. Tapping opens the order ticket.
///
/// Built only when the preview's symbols change. Prices tick inside
/// [LivePriceText] / [LiveChangePercentText], which select this symbol's quote, so a
/// tick never rebuilds the row or its neighbours. The quote wraps under the
/// name when both do not fit (narrow window, large text).
class WatchlistPreviewRow extends StatelessWidget {
  const WatchlistPreviewRow({required this.symbol, super.key});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return RepaintBoundary(
      child: InkWell(
        onTap: () => context.push(AppRoutes.tradeFor(symbol)),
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
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(symbol, style: textTheme.titleSmall),
                  Text(
                    StockCatalog.bySymbol(symbol)?.companyName ?? symbol,
                    style: textTheme.bodySmall?.copyWith(
                      color: context.tradingTheme.muted,
                    ),
                  ),
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  LivePriceText(symbol: symbol, style: textTheme.titleSmall),
                  LiveChangePercentText(
                    symbol: symbol,
                    style: textTheme.labelMedium,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
