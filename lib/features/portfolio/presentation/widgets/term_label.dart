import 'package:flutter/material.dart';
import 'package:tickora/core/strings/glossary_entry.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/info_button.dart';

/// A muted label followed by an ⓘ that explains it. The label wraps rather
/// than pushing the ⓘ out of view.
class TermLabel extends StatelessWidget {
  const TermLabel({required this.label, required this.entry, super.key});

  final String label;
  final GlossaryEntry entry;

  @override
  Widget build(BuildContext context) => Row(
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
}
