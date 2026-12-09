import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_spacing.dart';

/// Lays out a few labelled figures in equal columns: all on one line when
/// they fit, then half as many columns, then one per line. Columns are sized
/// from the scaled text, so large text reflows instead of shrinking.
class FigureGrid extends StatelessWidget {
  const FigureGrid({
    required this.children,
    this.minColumnEms = defaultMinColumnEms,
    super.key,
  });

  final List<Widget> children;

  /// The narrowest a column may get, in multiples of the scaled body font
  /// size. Wide enough for a lakh-scale rupee amount.
  final double minColumnEms;

  static const double defaultMinColumnEms = 8;
  static const double _gap = AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final baseFontSize =
        Theme.of(context).textTheme.bodyMedium?.fontSize ?? AppSpacing.md;
    final minColumnWidth =
        MediaQuery.textScalerOf(context).scale(baseFontSize) * minColumnEms;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = _columnsFor(width, minColumnWidth);
        // Floor so rounding never pushes the last cell onto a new line.
        final cellWidth = ((width - _gap * (columns - 1)) / columns)
            .floorToDouble();
        return Wrap(
          spacing: _gap,
          runSpacing: AppSpacing.xs,
          children: [
            for (final child in children)
              SizedBox(width: cellWidth, child: child),
          ],
        );
      },
    );
  }

  int _columnsFor(double width, double minColumnWidth) {
    final count = children.length;
    for (final columns in [count, (count / 2).ceil()]) {
      if (columns > 0 &&
          columns * minColumnWidth + _gap * (columns - 1) <= width) {
        return columns;
      }
    }
    return 1;
  }
}
