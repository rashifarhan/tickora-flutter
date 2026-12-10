import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';

/// A short word in a small rounded pill, such as "Buy" or "Executed", with
/// an optional leading [icon] so meaning never rests on colour alone.
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    required this.fill,
    required this.ink,
    this.icon,
    super.key,
  });

  final String label;
  final Color fill;
  final Color ink;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(color: ink);
    final icon = this.icon;
    return DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: AppRadii.pill),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: AppSpacing.sm + AppSpacing.xxs, color: ink),
              const SizedBox(width: AppSpacing.xxs),
            ],
            Flexible(child: Text(label, style: style)),
          ],
        ),
      ),
    );
  }
}
