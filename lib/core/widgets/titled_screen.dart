import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/widgets/simulated_badge.dart';

/// Standard tab screen frame: Fraunces title on the left, a simulated badge
/// on the right, and the screen body below.
class TitledScreen extends StatelessWidget {
  const TitledScreen({
    required this.title,
    required this.badgeLabel,
    required this.body,
    super.key,
  });

  final String title;
  final String badgeLabel;
  final Widget body;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.md),
          child: Center(child: SimulatedBadge(label: badgeLabel)),
        ),
      ],
    ),
    body: SafeArea(top: false, child: body),
  );
}
