import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/glossary_entry.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/term_explanation_sheet.dart';

/// A small outline ⓘ that explains one trading term in a bottom sheet.
///
/// The icon is small but the tap target is at least
/// [AppSpacing.minTouchTarget]. Presentation only: it never changes state.
class InfoButton extends StatelessWidget {
  const InfoButton({required this.entry, super.key});

  final GlossaryEntry entry;

  static const double _iconSize = 15;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppStrings.explainTerm(entry.term),
    excludeSemantics: true,
    child: IconButton(
      onPressed: () => TermExplanationSheet.show(context, entry),
      icon: const Icon(Icons.info_outline),
      iconSize: _iconSize,
      color: context.tradingTheme.secondaryText,
      constraints: const BoxConstraints(
        minWidth: AppSpacing.minTouchTarget,
        minHeight: AppSpacing.minTouchTarget,
      ),
      padding: EdgeInsets.zero,
      tooltip: AppStrings.explainTerm(entry.term),
    ),
  );
}
