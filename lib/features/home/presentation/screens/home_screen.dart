import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/settings_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/widgets/titled_screen.dart';
import 'package:tickora/features/home/domain/entities/home_audience.dart';
import 'package:tickora/features/home/presentation/bloc/home_guidance_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/home_guidance_state.dart';
import 'package:tickora/features/home/presentation/bloc/watchlist_preview_cubit.dart';
import 'package:tickora/features/home/presentation/widgets/account_summary_section.dart';
import 'package:tickora/features/home/presentation/widgets/market_breadth_section.dart';
import 'package:tickora/features/home/presentation/widgets/recent_orders_section.dart';
import 'package:tickora/features/home/presentation/widgets/refresh_when_shown.dart';
import 'package:tickora/features/home/presentation/widgets/watchlist_preview_section.dart';
import 'package:tickora/features/home/presentation/widgets/welcome_card.dart';

/// The Home tab: account summary, market breadth, the active watchlist,
/// recent orders and beginner guidance, each section with its own loading,
/// empty and error states.
///
/// A first-time user sees the welcome card first; a returning user sees the
/// summary first. That order is the only thing guidance changes.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => TitledScreen(
    title: AppStrings.homeTitle,
    badgeLabel: AppStrings.simulatedMarket,
    actions: [
      IconButton(
        onPressed: () => context.push(AppRoutes.settings),
        icon: const Icon(Icons.settings_outlined),
        tooltip: SettingsStrings.openSettings,
      ),
    ],
    body: RefreshWhenShown(
      onShown: () => context.read<WatchlistPreviewCubit>().refreshActiveList(),
      child: const _HomeSections(),
    ),
  );
}

/// Section order. Rebuilds only when the audience or the welcome card's
/// visibility changes; every section follows its own data below this.
class _HomeSections extends StatelessWidget {
  const _HomeSections();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        HomeGuidanceCubit,
        HomeGuidanceState,
        ({bool firstTime, bool showWelcome})
      >(
        selector: (state) => switch (state) {
          HomeGuidanceLoading() => (firstTime: false, showWelcome: false),
          HomeGuidanceReady(:final audience, :final showWelcome) => (
            firstTime: audience == HomeAudience.firstTime,
            showWelcome: showWelcome,
          ),
        },
        builder: (context, layout) {
          const welcome = WelcomeCard(key: ValueKey(WelcomeCard));
          const summary = AccountSummarySection(
            key: ValueKey(AccountSummarySection),
          );
          final sections = <Widget>[
            if (layout.showWelcome && layout.firstTime) welcome,
            summary,
            if (layout.showWelcome && !layout.firstTime) welcome,
            const MarketBreadthSection(key: ValueKey(MarketBreadthSection)),
            const WatchlistPreviewSection(
              key: ValueKey(WatchlistPreviewSection),
            ),
            const RecentOrdersSection(key: ValueKey(RecentOrdersSection)),
          ];
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            itemCount: sections.length,
            itemBuilder: (context, index) => sections[index],
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.lg),
          );
        },
      );
}
