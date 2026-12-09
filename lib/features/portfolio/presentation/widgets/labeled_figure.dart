import 'package:flutter/material.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// A small muted label stacked above one figure.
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
    mainAxisSize: MainAxisSize.min,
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

class _FigureText extends StatelessWidget {
  const _FigureText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );
}
