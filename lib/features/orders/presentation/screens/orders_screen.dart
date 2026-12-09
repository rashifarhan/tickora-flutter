import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/widgets/coming_soon_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';

/// Order history. Implemented in issue #6.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) => const TitledScreen(
    title: AppStrings.ordersTitle,
    badgeLabel: AppStrings.virtualFunds,
    body: ComingSoonView(icon: Icons.receipt_long_outlined),
  );
}
