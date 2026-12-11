import 'package:flutter/material.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

/// The full-width Buy / Sell pill.
///
/// The selected side is filled in its own colour (accent green for Buy,
/// loss red for Sell), so the side is obvious before reading the button.
/// Screen readers hear it as a group of two mutually exclusive options.
class SideToggle extends StatelessWidget {
  const SideToggle({required this.side, required this.onChanged, super.key});

  final OrderSide side;

  /// Null disables the toggle (while an order is being placed).
  final ValueChanged<OrderSide>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      label: TradingStrings.sideLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: AppRadii.pill,
          border: Border.all(color: theme.colorScheme.outline),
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
    final trading = context.tradingTheme;
    final onChanged = this.onChanged;
    final (label, fill, onFill) = switch (side) {
      OrderSide.buy => (TradingStrings.buy, trading.accent, trading.onAccent),
      OrderSide.sell => (TradingStrings.sell, trading.loss, trading.onLossFill),
    };

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: onChanged != null,
      child: Material(
        color: selected ? fill : Colors.transparent,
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
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected ? onFill : trading.secondaryText,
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
