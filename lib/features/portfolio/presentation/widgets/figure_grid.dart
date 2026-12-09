import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_spacing.dart';

/// Lays out a few labelled figures in equal columns: all on one line when
/// they fit, then half as many columns (4 → 2×2), then one per line.
///
/// Columns are sized from the scaled text, so large text reflows instead of
/// shrinking, and the column count never changes with a price tick. With
/// [dividers], thin vertical rules separate the columns of each line.
class FigureGrid extends StatelessWidget {
  const FigureGrid({
    required this.children,
    this.minColumnEms = defaultMinColumnEms,
    this.dividers = false,
    this.flex,
    super.key,
  }) : assert(
         flex == null || flex.length == children.length,
         'one flex per child',
       );

  final List<Widget> children;

  /// The narrowest a column may get, in multiples of the scaled body font
  /// size.
  final double minColumnEms;

  /// Whether to draw a vertical rule between neighbouring columns.
  final bool dividers;

  /// Relative column widths when every figure fits on one line, so a short
  /// figure (a share count) can give room to the wider rupee amounts. Equal
  /// widths are used once the grid wraps.
  final List<int>? flex;

  static const double defaultMinColumnEms = 8;

  double get _gap => dividers ? AppSpacing.md : AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final baseFontSize =
        Theme.of(context).textTheme.bodyMedium?.fontSize ?? AppSpacing.md;
    final minColumnWidth =
        MediaQuery.textScalerOf(context).scale(baseFontSize) * minColumnEms;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnsFor(constraints.maxWidth, minColumnWidth);
        final lines = <Widget>[];
        for (var start = 0; start < children.length; start += columns) {
          if (lines.isNotEmpty) {
            lines.add(const SizedBox(height: AppSpacing.xs));
          }
          lines.add(
            _GridLine(
              cells: children.sublist(
                start,
                math.min(start + columns, children.length),
              ),
              columns: columns,
              gap: _gap,
              dividers: dividers,
              flex: columns == children.length ? flex : null,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: lines,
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

/// One line of the grid. Cells share the line's height, so a value sits on
/// the same baseline as its neighbours even when one label wraps.
class _GridLine extends StatelessWidget {
  const _GridLine({
    required this.cells,
    required this.columns,
    required this.gap,
    required this.dividers,
    required this.flex,
  });

  final List<Widget> cells;
  final int columns;
  final double gap;
  final bool dividers;
  final List<int>? flex;

  @override
  Widget build(BuildContext context) {
    if (columns == 1) return cells.single;
    final items = <Widget>[];
    for (var column = 0; column < columns; column++) {
      final hasCell = column < cells.length;
      if (column > 0) {
        items.add(
          dividers && hasCell
              ? VerticalDivider(width: gap)
              : SizedBox(width: gap),
        );
      }
      items.add(
        Expanded(
          flex: flex?[column] ?? 1,
          child: hasCell ? cells[column] : const SizedBox(),
        ),
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: items,
      ),
    );
  }
}
