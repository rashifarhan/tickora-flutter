import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// One Home section: a Fraunces title (with an optional subtitle and an
/// optional "See all →" style action) above a rounded card.
///
/// The action moves under the title when both do not fit on one line, so
/// large text reflows instead of shrinking.
class HomeSection extends StatelessWidget {
  const HomeSection({
    required this.title,
    required this.child,
    this.subtitle,
    this.actionLabel,
    this.actionSemanticLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;

  /// What the action does, for screen readers, when [actionLabel] alone is
  /// ambiguous (several "See all" buttons on one screen).
  final String? actionSemanticLabel;
  final VoidCallback? onAction;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          children: [
            _Heading(title: title, subtitle: subtitle),
            if (label != null)
              TextButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.arrow_forward),
                iconAlignment: IconAlignment.end,
                label: Text(label, semanticsLabel: actionSemanticLabel),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Card(clipBehavior: Clip.antiAlias, child: child),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.title, required this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: textTheme.titleMedium),
          if (subtitle != null)
            Text(
              subtitle,
              style: textTheme.bodySmall?.copyWith(
                color: context.tradingTheme.muted,
              ),
            ),
        ],
      ),
    );
  }
}
