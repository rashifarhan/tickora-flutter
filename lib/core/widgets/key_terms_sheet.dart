import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/glossary_entry.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/max_content_width.dart';

/// Sheet behind the header's ? button: the terms the current screen shows,
/// each with a one-line meaning. Presentation only; it never changes trading
/// behaviour.
class KeyTermsSheet extends StatelessWidget {
  const KeyTermsSheet({required this.terms, super.key});

  final List<GlossaryEntry> terms;

  static Future<void> show(BuildContext context, List<GlossaryEntry> terms) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        builder: (_) => KeyTermsSheet(terms: terms),
      );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trading = context.tradingTheme;
    final secondary = textTheme.bodyMedium?.copyWith(
      color: trading.secondaryText,
    );
    return MaxContentWidth(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        children: [
          Text(AppStrings.keyTermsTitle, style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          for (final (index, entry) in terms.indexed) ...[
            if (index > 0) Divider(height: 1, color: trading.rowDivider),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.term, style: textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(entry.explanation, style: secondary),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.keyTermsSimulated,
            style: textTheme.bodySmall?.copyWith(color: trading.muted),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppStrings.close),
            ),
          ),
        ],
      ),
    );
  }
}
