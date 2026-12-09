import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_typography.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// A small muted label stacked above one figure. Inside a `FigureGrid` line
/// the figure keeps to the bottom, so values line up even when a label wraps.
class LabeledFigure extends StatelessWidget {
  const LabeledFigure({required this.label, required this.value, super.key});

  /// A plain figure as text.
  LabeledFigure.text({required String label, required String value, Key? key})
    : this(label: label, value: _FigureText(value), key: key);

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: context.tradingTheme.muted),
      ),
      value,
    ],
  );
}

/// One figure on one line. A rupee amount must never lose digits to an
/// ellipsis, so a figure wider than its column is scaled down instead (the
/// one case where the design rules allow shrinking text).
class _FigureText extends StatelessWidget {
  const _FigureText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        style: style == null
            ? null
            : AppTypography.withWeight(style, FontWeight.w500),
        maxLines: 1,
        softWrap: false,
      ),
    );
  }
}
