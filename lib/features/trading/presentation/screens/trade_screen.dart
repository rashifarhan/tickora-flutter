import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/widgets/coming_soon_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';

/// Buy/sell ticket for one stock. Implemented in issue #4.
class TradeScreen extends StatelessWidget {
  const TradeScreen({required this.symbol, super.key});

  /// A symbol already validated against the catalog by the router.
  final String symbol;

  @override
  Widget build(BuildContext context) => TitledScreen(
    title: symbol,
    badgeLabel: AppStrings.virtualFunds,
    body: const ComingSoonView(icon: Icons.swap_vert),
  );
}
