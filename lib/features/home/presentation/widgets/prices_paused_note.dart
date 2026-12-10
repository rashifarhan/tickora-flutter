import 'package:flutter/material.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// Says plainly that prices are frozen at their last valid value. The
/// figures around it stay visible.
class PricesPausedNote extends StatelessWidget {
  const PricesPausedNote({this.color, super.key});

  /// Icon and text colour on a coloured surface such as the hero card;
  /// defaults to the accent icon and secondary text.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    return Semantics(
      container: true,
      child: Row(
        children: [
          Icon(Icons.pause_circle_outline, color: color ?? trading.accent),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              HomeStrings.pricesPaused,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: color ?? trading.secondaryText),
            ),
          ),
        ],
      ),
    );
  }
}
