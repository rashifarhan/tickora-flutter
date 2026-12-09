import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/max_content_width.dart';

/// Help sheet behind the header's ? button: every glossary term in plain
/// language. Presentation only; it never changes trading behaviour.
class GlossarySheet extends StatelessWidget {
  const GlossarySheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => const GlossarySheet(),
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondary = context.tradingTheme.secondaryText;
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
          Text(AppStrings.helpTitle, style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppStrings.helpIntro,
            style: textTheme.bodyMedium?.copyWith(color: secondary),
          ),
          for (final entry in Glossary.all) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(entry.term, style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              entry.explanation,
              style: textTheme.bodyMedium?.copyWith(color: secondary),
            ),
          ],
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
    );
  }
}
