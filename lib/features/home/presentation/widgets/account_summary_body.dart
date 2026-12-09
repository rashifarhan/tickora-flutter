import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/features/home/domain/entities/account_summary.dart';
import 'package:tickora/features/home/presentation/widgets/account_breakdown_card.dart';
import 'package:tickora/features/home/presentation/widgets/account_hero_card.dart';

/// A loaded account summary: the green hero with the total and its overall
/// change, and the breakdown card attached under it. Renders only; every
/// number comes from [summary].
class AccountSummaryBody extends StatelessWidget {
  const AccountSummaryBody({
    required this.summary,
    required this.pricesPaused,
    required this.onOpenPortfolio,
    super.key,
  });

  final AccountSummary summary;
  final bool pricesPaused;
  final VoidCallback onOpenPortfolio;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AccountHeroCard(summary: summary, onTap: onOpenPortfolio),
      const SizedBox(height: AppSpacing.xs),
      AccountBreakdownCard(
        summary: summary,
        pricesPaused: pricesPaused,
        onTap: onOpenPortfolio,
      ),
    ],
  );
}
