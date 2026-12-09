import 'package:flutter/material.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/info_button.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_state.dart';

/// Company name and the live price per share.
class TicketHeader extends StatelessWidget {
  const TicketHeader({required this.state, super.key});

  final TicketReady state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = context.tradingTheme.muted;
    final companyName =
        StockCatalog.bySymbol(state.symbol)?.companyName ?? state.symbol;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(companyName, style: textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          children: [
            Text(
              MoneyFormat.rupees(state.quote.ltp),
              style: textTheme.titleLarge,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    state.isLive
                        ? TradingStrings.pricePerShare
                        : TradingStrings.feedPausedPrice,
                    style: textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ),
                const InfoButton(entry: Glossary.ltp),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
