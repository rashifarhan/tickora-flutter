import 'package:flutter/material.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/info_button.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

/// The Buy / Sell segmented pill, labelled as a market order.
class SideToggle extends StatelessWidget {
  const SideToggle({required this.side, required this.onChanged, super.key});

  final OrderSide side;

  /// Null disables the toggle (while an order is being placed).
  final ValueChanged<OrderSide>? onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trading = context.tradingTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                TradingStrings.marketOrder,
                style: textTheme.labelLarge?.copyWith(
                  color: trading.secondaryText,
                ),
              ),
            ),
            const InfoButton(entry: Glossary.marketOrder),
          ],
        ),
        Semantics(
          container: true,
          label: TradingStrings.sideLabel,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: trading.segmentFill,
              borderRadius: AppRadii.pill,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxs),
              child: Row(
                children: [
                  for (final option in OrderSide.values)
                    Expanded(
                      child: _Segment(
                        side: option,
                        selected: option == side,
                        onChanged: onChanged,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.side,
    required this.selected,
    required this.onChanged,
  });

  final OrderSide side;
  final bool selected;
  final ValueChanged<OrderSide>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onChanged = this.onChanged;
    final label = switch (side) {
      OrderSide.buy => TradingStrings.buy,
      OrderSide.sell => TradingStrings.sell,
    };

    return Semantics(
      button: true,
      selected: selected,
      enabled: onChanged != null,
      child: Material(
        color: selected
            ? theme.colorScheme.surfaceContainerLowest
            : Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.pill),
        child: InkWell(
          customBorder: const RoundedRectangleBorder(
            borderRadius: AppRadii.pill,
          ),
          onTap: onChanged == null || selected ? null : () => onChanged(side),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected
                        ? theme.colorScheme.onSurface
                        : context.tradingTheme.secondaryText,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
