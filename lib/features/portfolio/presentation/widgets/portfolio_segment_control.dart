import 'package:flutter/material.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/presentation/widgets/portfolio_segment.dart';

/// Holdings / Orders pill switch. The halves take equal width; when the
/// longer label no longer fits in half the width (very large text on a
/// narrow phone), the segments stack instead of breaking a word.
class PortfolioSegmentControl extends StatelessWidget {
  const PortfolioSegmentControl({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final PortfolioSegment selected;
  final ValueChanged<PortfolioSegment> onChanged;

  static String _labelOf(PortfolioSegment segment) => switch (segment) {
    PortfolioSegment.holdings => PortfolioStrings.holdingsSegment,
    PortfolioSegment.orders => PortfolioStrings.ordersSegment,
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final sideBySide = _labelsFitSideBySide(
        context,
        constraints.maxWidth - AppSpacing.xxs * 2,
      );
      final buttons = [
        for (final segment in PortfolioSegment.values)
          _SegmentButton(
            label: _labelOf(segment),
            selected: segment == selected,
            onTap: () => onChanged(segment),
          ),
      ];
      return DecoratedBox(
        decoration: BoxDecoration(
          color: context.tradingTheme.segmentFill,
          // A pill side by side; a card once stacked, so the corners still
          // follow the content.
          borderRadius: sideBySide ? AppRadii.pill : AppRadii.card,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxs),
          child: sideBySide
              ? Row(
                  children: [
                    for (final button in buttons) Expanded(child: button),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: buttons,
                ),
        ),
      );
    },
  );

  bool _labelsFitSideBySide(BuildContext context, double width) {
    final style = Theme.of(context).textTheme.labelLarge;
    final textScaler = MediaQuery.textScalerOf(context);
    final halfWidth = width / PortfolioSegment.values.length;
    for (final segment in PortfolioSegment.values) {
      final painter = TextPainter(
        text: TextSpan(text: _labelOf(segment), style: style),
        textDirection: Directionality.of(context),
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      final labelWidth = painter.width;
      painter.dispose();
      if (labelWidth + _SegmentButton.horizontalPadding * 2 > halfWidth) {
        return false;
      }
    }
    return true;
  }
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

  static const double horizontalPadding = AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        // Solid accent, like every selected chip and the Buy side; only the
        // bottom navigation keeps the platform's tinted indicator.
        color: selected ? context.tradingTheme.accent : Colors.transparent,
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
                  horizontal: horizontalPadding,
                  vertical: AppSpacing.xs,
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected
                        ? context.tradingTheme.onAccent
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
