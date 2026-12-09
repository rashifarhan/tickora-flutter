import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/widgets/coming_soon_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';

/// Watchlists tab. Implemented in issue #3.
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) => const TitledScreen(
    title: AppStrings.watchlistsTitle,
    badgeLabel: AppStrings.simulatedMarket,
    body: ComingSoonView(icon: Icons.bookmark_border),
  );
}
