import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/widgets/coming_soon_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';

/// Theme, guidance, demo reset and developer diagnostics. Lands after the
/// four required features.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => const TitledScreen(
    title: AppStrings.settingsTitle,
    badgeLabel: AppStrings.simulatedMarketAndFunds,
    body: ComingSoonView(icon: Icons.tune),
  );
}
