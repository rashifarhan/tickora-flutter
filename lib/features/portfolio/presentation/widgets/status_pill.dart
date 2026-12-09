import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';

/// A short word in a small rounded pill, such as "Buy" or "Executed".
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    required this.fill,
    required this.ink,
    super.key,
  });

  final String label;
  final Color fill;
  final Color ink;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: fill, borderRadius: AppRadii.pill),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: ink),
      ),
    ),
  );
}
