import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// "● Simulated market" pill under a screen title: accent dot and text on the
/// accent tint, so the simulation stays visible on every screen without
/// competing with the title.
class SimulatedLabel extends StatelessWidget {
  const SimulatedLabel({required this.label, super.key});

  final String label;

  static const double _dotSize = 8;

  /// Vertical padding inside the pill, for layouts that measure it.
  static const double verticalPadding = AppSpacing.xxs;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: trading.accentTint,
          borderRadius: AppRadii.pill,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: verticalPadding,
          ),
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
        ),
      ),
    );
  }

  /// The label's text style, shared with layouts that measure it.
  static TextStyle? labelStyle(BuildContext context) => Theme.of(context)
      .textTheme
      .bodyMedium
      ?.copyWith(
        color: context.tradingTheme.accent,
        fontWeight: FontWeight.w500,
      );
}
