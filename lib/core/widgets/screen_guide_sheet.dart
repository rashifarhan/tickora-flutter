import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/screen_guide.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/max_content_width.dart';

/// Help sheet behind the header's ? button: what this screen is for, what
/// you can do on it, and the words it uses, in plain language.
/// Presentation only; it never changes trading behaviour.
class ScreenGuideSheet extends StatelessWidget {
  const ScreenGuideSheet({required this.guide, super.key});

  final ScreenGuide guide;

  static Future<void> show(BuildContext context, ScreenGuide guide) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        builder: (_) => ScreenGuideSheet(guide: guide),
      );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondary = textTheme.bodyMedium?.copyWith(
      color: context.tradingTheme.secondaryText,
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
          Text(guide.title, style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(guide.summary, style: textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.xl),
          Text(AppStrings.helpWhatYouCanDo, style: textTheme.titleSmall),
          for (final action in guide.actions) _GuideAction(text: action),
          if (guide.terms.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            Text(AppStrings.helpWords, style: textTheme.titleSmall),
            for (final entry in guide.terms) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(entry.term, style: textTheme.bodyLarge),
              const SizedBox(height: AppSpacing.xxs),
              Text(entry.explanation, style: secondary),
            ],
          ],
          const SizedBox(height: AppSpacing.xl),
          Text(AppStrings.helpSimulated, style: secondary),
          const SizedBox(height: AppSpacing.xs),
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

/// One thing the user can do, with an accent tick as its bullet.
class _GuideAction extends StatelessWidget {
  const _GuideAction({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xxs / 2),
          child: Icon(
            Icons.check_circle_outline,
            size: AppSpacing.lg,
            color: context.tradingTheme.accent,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    ),
  );
}
