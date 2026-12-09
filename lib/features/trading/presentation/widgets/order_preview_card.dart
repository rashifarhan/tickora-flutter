import 'package:flutter/material.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/glossary_entry.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/info_button.dart';
import 'package:tickora/core/widgets/simulated_badge.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_state.dart';

/// "What this order does": the wallet impact at the current price, always
/// visible and live. Every figure comes from the bloc's one evaluation.
class OrderPreviewCard extends StatelessWidget {
  const OrderPreviewCard({required this.state, super.key});

  final TicketReady state;

  static String _money(Money? amount) => amount == null
      ? TradingStrings.previewNotAvailable
      : MoneyFormat.rupees(amount);

  static String _count(int? value) => value == null
      ? TradingStrings.previewNotAvailable
      : TradingStrings.count(value);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final evaluation = state.evaluation;
    final change = evaluation.change;
    final quantity = evaluation.quantity;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                Text(TradingStrings.previewTitle, style: textTheme.titleMedium),
                const SimulatedBadge(label: TradingStrings.simulatedOrder),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            _PreviewRow(
              label: TradingStrings.pricePerShare,
              value: _money(state.quote.ltp),
            ),
            _PreviewRow(
              label: TradingStrings.previewQuantity,
              value: quantity == null
                  ? TradingStrings.previewNotAvailable
                  : TradingStrings.shares(quantity),
            ),
            _PreviewRow(
              label: TradingStrings.previewTotal,
              value: _money(evaluation.estimatedTotal),
            ),
            ...switch (state.side) {
              OrderSide.buy => [
                _PreviewRow(
                  label: TradingStrings.previewFunds,
                  info: Glossary.availableFunds,
                  value: TradingStrings.nowToAfter(
                    _money(state.balance),
                    _money(change?.balanceAfter),
                  ),
                ),
              ],
              OrderSide.sell => [
                _PreviewRow(
                  label: TradingStrings.previewHeld,
                  value: TradingStrings.nowToAfter(
                    _count(state.heldQuantity),
                    _count(change?.quantityAfter),
                  ),
                ),
                _PreviewRow(
                  label: TradingStrings.previewProceeds,
                  value: _money(change?.value),
                ),
              ],
            },
            const SizedBox(height: AppSpacing.xs),
            Text(
              TradingStrings.previewNote,
              style: textTheme.bodySmall?.copyWith(
                color: context.tradingTheme.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label on the left, value on the right; the value drops under the label
/// when both do not fit (narrow window or large text).
class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label, required this.value, this.info});

  final String label;
  final String value;
  final GlossaryEntry? info;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final info = this.info;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Align(
        alignment: Alignment.centerLeft,
        // Full width, so spaceBetween pushes the value to the right edge.
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: textTheme.bodyMedium?.copyWith(
                        color: context.tradingTheme.secondaryText,
                      ),
                    ),
                  ),
                  if (info != null) InfoButton(entry: info),
                ],
              ),
              Text(value, style: textTheme.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}
