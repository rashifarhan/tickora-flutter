import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// "● Simulated market" line under a screen title: an accent dot and a muted
/// label, so the simulation stays visible without competing with the title.
class SimulatedLabel extends StatelessWidget {
  const SimulatedLabel({required this.label, super.key});

  final String label;

  static const double _dotSize = 8;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: trading.accent,
              shape: BoxShape.circle,
            ),
            child: const SizedBox.square(dimension: _dotSize),
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              style: labelStyle(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// The label's text style, shared with layouts that measure it.
  static TextStyle? labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: context.tradingTheme.secondaryText);
}
