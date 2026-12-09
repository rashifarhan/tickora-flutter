import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/widgets/coming_soon_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';

/// Result of an executed order, read by ID from the order repository.
/// Implemented in issue #6.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context) => const TitledScreen(
    title: AppStrings.orderConfirmationTitle,
    badgeLabel: AppStrings.virtualFunds,
    body: ComingSoonView(icon: Icons.check_circle_outline),
  );
}
