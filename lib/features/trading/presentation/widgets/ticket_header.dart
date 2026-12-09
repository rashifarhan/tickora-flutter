import 'package:flutter/material.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/market/price_direction.dart';
import 'package:tickora/core/market/quote.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/info_button.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_state.dart';

/// Company name, symbol, the big live price and its session change.
///
/// The quote is the bloc's, which it reads from the one market feed; the
/// same quote drives every estimate below, so they always agree.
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
        const SizedBox(height: AppSpacing.xxs),
        Text(state.symbol, style: textTheme.labelLarge?.copyWith(color: muted)),
        const SizedBox(height: AppSpacing.sm),
        // A lone number may scale down rather than clip at large text.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            MoneyFormat.rupees(state.quote.ltp),
            style: textTheme.displaySmall,
          ),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          children: [
            _ChangeText(quote: state.quote),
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

/// `▲ +₹12.50 (+0.87%)`: direction by arrow and sign as well as colour.
class _ChangeText extends StatelessWidget {
  const _ChangeText({required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    final (arrow, color) = switch (quote.direction) {
      PriceDirection.up => (AppStrings.arrowUp, trading.gain),
      PriceDirection.down => (AppStrings.arrowDown, trading.loss),
      PriceDirection.unchanged => (AppStrings.arrowFlat, trading.secondaryText),
    };
    return Text(
      TradingStrings.sessionChange(
        arrow: arrow,
        amount: MoneyFormat.rupees(quote.change, signed: true),
        percent: MoneyFormat.percent(quote.changeBps),
      ),
      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color),
    );
  }
}
