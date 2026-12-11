import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/glossary_entry.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/max_content_width.dart';

/// Bottom sheet with one glossary entry: the term and a plain-language
/// sentence. Scrolls at large text sizes.
class TermExplanationSheet extends StatelessWidget {
  const TermExplanationSheet({required this.entry, super.key});

  final GlossaryEntry entry;

  static Future<void> show(BuildContext context, GlossaryEntry entry) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        builder: (_) => TermExplanationSheet(entry: entry),
      );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MaxContentWidth(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(entry.term, style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              entry.explanation,
              style: textTheme.bodyLarge?.copyWith(
                color: context.tradingTheme.secondaryText,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(AppStrings.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
