import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// A compact empty or error message inside a Home section card, with an
/// optional action. Sized to its content, so it never takes over the screen
/// the way a full-page state would.
class SectionMessage extends StatelessWidget {
  const SectionMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trading = context.tradingTheme;
    final label = actionLabel;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: trading.muted),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(title, style: textTheme.titleSmall)),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            message,
            style: textTheme.bodyMedium?.copyWith(color: trading.secondaryText),
          ),
          if (label != null) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(onPressed: onAction, child: Text(label)),
          ],
        ],
      ),
    );
  }
}
