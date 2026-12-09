import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// A quiet ⓘ note in a soft rounded box, for facts about how the screen
/// works (not advice). The icon is decorative; the text carries the meaning.
class InfoNote extends StatelessWidget {
  const InfoNote({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: trading.muted);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: trading.segmentFill,
        borderRadius: AppRadii.card,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              color: trading.muted,
              // Follows the text size, so it scales with it.
              size: MediaQuery.textScalerOf(context)
                  .scale(style?.fontSize ?? AppSpacing.sm),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: Text(text, style: style)),
          ],
        ),
      ),
    );
  }
}
