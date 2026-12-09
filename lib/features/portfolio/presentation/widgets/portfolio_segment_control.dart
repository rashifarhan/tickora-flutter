import 'package:flutter/material.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/presentation/widgets/portfolio_segment.dart';

/// Holdings / Orders pill switch. Each half takes equal width and its label
/// wraps rather than shrinks at large text sizes.
class PortfolioSegmentControl extends StatelessWidget {
  const PortfolioSegmentControl({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final PortfolioSegment selected;
  final ValueChanged<PortfolioSegment> onChanged;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.tradingTheme.segmentFill,
      borderRadius: AppRadii.pill,
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      child: Row(
        children: [
          for (final segment in PortfolioSegment.values)
            Expanded(
              child: _SegmentButton(
                label: switch (segment) {
                  PortfolioSegment.holdings => PortfolioStrings.holdingsSegment,
                  PortfolioSegment.orders => PortfolioStrings.ordersSegment,
                },
                selected: segment == selected,
                onTap: () => onChanged(segment),
              ),
            ),
        ],
      ),
    ),
  );
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? theme.colorScheme.surfaceContainerLowest
            : Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.pill),
        child: InkWell(
          customBorder: const RoundedRectangleBorder(
            borderRadius: AppRadii.pill,
          ),
          onTap: selected ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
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
