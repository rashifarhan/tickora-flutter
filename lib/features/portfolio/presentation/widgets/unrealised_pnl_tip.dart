import 'package:flutter/material.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// A soft card below the holdings that explains unrealised P&L in plain
/// words, using the glossary entry so the wording matches the ⓘ sheet.
///
/// Static presentation: it reads no prices and never rebuilds on a tick.
class UnrealisedPnlTip extends StatelessWidget {
  const UnrealisedPnlTip({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trading = context.tradingTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: trading.accentTint,
        borderRadius: AppRadii.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: trading.accent),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    PortfolioStrings.unrealisedPnlTipTitle,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    Glossary.unrealisedPnl.explanation,
                    style: textTheme.bodyMedium?.copyWith(
                      color: trading.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
