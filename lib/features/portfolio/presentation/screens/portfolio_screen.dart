import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/widgets/coming_soon_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';

/// Portfolio tab: Holdings and Orders segments. Implemented in issues #5/#6.
class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({required this.showOrders, super.key});

  /// Opens on the Orders segment instead of Holdings.
  final bool showOrders;

  @override
  Widget build(BuildContext context) => const TitledScreen(
    title: AppStrings.portfolioTitle,
    badgeLabel: AppStrings.virtualFunds,
    body: ComingSoonView(icon: Icons.account_balance_wallet_outlined),
  );
}
