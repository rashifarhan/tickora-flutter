import 'package:flutter/material.dart';
import 'package:tickora/core/strings/glossary_entry.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/info_button.dart';

/// A muted label with its ⓘ, stacked above one figure. The ⓘ sits next to
/// the label, a sibling of the value, so opening help never rebuilds it.
class SummaryFigure extends StatelessWidget {
  const SummaryFigure({
    required this.label,
    required this.entry,
    required this.value,
    super.key,
  });

  final String label;
  final GlossaryEntry entry;
  final Widget value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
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
      ),
      value,
    ],
  );
}
