import 'package:flutter/material.dart';
import 'package:tickora/features/home/domain/entities/account_summary.dart';
import 'package:tickora/features/home/presentation/widgets/account_hero_card.dart';

/// A loaded account summary: one green hero card with the total, its overall
/// change, virtual funds and holdings value. Renders only; every number comes
/// from [summary].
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
  Widget build(BuildContext context) => AccountHeroCard(
    summary: summary,
    pricesPaused: pricesPaused,
    onTap: onOpenPortfolio,
  );
}
