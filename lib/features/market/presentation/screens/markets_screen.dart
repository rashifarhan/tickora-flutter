import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/widgets/coming_soon_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';

/// Live market overview. Implemented in issue #2.
class MarketsScreen extends StatelessWidget {
  const MarketsScreen({super.key});

  @override
  Widget build(BuildContext context) => const TitledScreen(
    title: AppStrings.marketsTitle,
    badgeLabel: AppStrings.simulatedMarket,
    body: ComingSoonView(icon: Icons.show_chart),
  );
}
