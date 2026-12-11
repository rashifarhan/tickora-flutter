import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// A quiet pill that keeps "simulated / virtual" visible wherever money or
/// prices appear.
class SimulatedBadge extends StatelessWidget {
  const SimulatedBadge({required this.label, super.key});

  final String label;

  static const double _dotSize = 6;
  static const double _dotGap = AppSpacing.xs - 2;
  static const double _paddingH = AppSpacing.sm;
  static const double _paddingV = AppSpacing.xxs + 2;

  /// Width the pill adds around its label (padding, dot and gap), so layouts
  /// can measure the badge without building it.
  static const double chromeWidth = 2 * _paddingH + _dotSize + _dotGap;

  /// Height the pill adds around its label.
  static const double chromeHeight = 2 * _paddingV;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    final style = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: trading.secondaryText);

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: trading.segmentFill,
          borderRadius: AppRadii.pill,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _paddingH,
            vertical: _paddingV,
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
              const SizedBox(width: _dotGap),
              Flexible(
                child: Text(
                  label,
                  style: style,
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
}
