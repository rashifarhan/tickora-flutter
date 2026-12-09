import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/widgets/coming_soon_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';

/// Holdings with live P&L. Implemented in issue #5.
class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context) => const TitledScreen(
    title: AppStrings.holdingsTitle,
    badgeLabel: AppStrings.virtualFunds,
    body: ComingSoonView(icon: Icons.account_balance_wallet_outlined),
  );
}
