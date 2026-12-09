import 'package:flutter/material.dart';
import 'package:tickora/core/strings/glossary_entry.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/info_button.dart';

/// A muted label with its ⓘ and one figure: stacked, or on one line with the
/// figure at the end ([SummaryFigure.inline]) that wraps under the label when
/// both do not fit. The ⓘ sits next to the label, a sibling of the value, so
/// opening help never rebuilds it.
class SummaryFigure extends StatelessWidget {
  const SummaryFigure({
    required this.label,
    required this.entry,
    required this.value,
    super.key,
  }) : _inline = false;

  const SummaryFigure.inline({
    required this.label,
    required this.entry,
    required this.value,
    super.key,
  }) : _inline = true;

  final String label;
  final GlossaryEntry entry;
  final Widget value;
  final bool _inline;

  @override
  Widget build(BuildContext context) {
    final labelRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: context.tradingTheme.muted),
          ),
        ),
        InfoButton(entry: entry),
      ],
    );
    if (_inline) {
      return Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        children: [labelRow, value],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [labelRow, value],
    );
  }
}
