import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/widgets/coming_soon_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';

/// A titled screen with no feature behind it, for routing tests and for
/// routes whose feature has not landed.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) => TitledScreen(
    title: title,
    simulatedLabel: AppStrings.simulatedMarket,
    body: const ComingSoonView(icon: Icons.construction_outlined),
  );
}
