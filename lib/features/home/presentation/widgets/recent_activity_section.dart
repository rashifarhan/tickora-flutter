import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/home/presentation/bloc/recent_orders_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/recent_orders_state.dart';
import 'package:tickora/features/home/presentation/widgets/home_section.dart';
import 'package:tickora/features/home/presentation/widgets/recent_activity_row.dart';
import 'package:tickora/features/home/presentation/widgets/section_loading.dart';
import 'package:tickora/features/home/presentation/widgets/section_message.dart';

/// Recent activity: the newest executed orders, with a way to the full
/// order history.
class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({super.key});

  @override
  Widget build(BuildContext context) => HomeSection(
    title: HomeStrings.recentActivityTitle,
    actionLabel: HomeStrings.seeAll,
    actionSemanticLabel: HomeStrings.seeAllOrders,
    onAction: () => context.go(AppRoutes.portfolioOrders),
    child: BlocBuilder<RecentOrdersCubit, RecentOrdersState>(
      builder: (context, state) => switch (state) {
        RecentOrdersLoading() => const SectionLoading(),
        RecentOrdersFailed() => SectionMessage(
          icon: Icons.error_outline,
          title: HomeStrings.ordersErrorTitle,
          message: HomeStrings.ordersErrorMessage,
          actionLabel: AppStrings.retry,
          onAction: () => context.read<RecentOrdersCubit>().retry(),
        ),
        RecentOrdersEmpty() => Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            HomeStrings.noOrders,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.tradingTheme.secondaryText),
          ),
        ),
        RecentOrdersReady(:final orders) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, order) in orders.indexed) ...[
              if (index > 0)
                Divider(
                  color: context.tradingTheme.rowDivider,
                  indent: AppSpacing.md,
                  endIndent: AppSpacing.md,
                ),
              RecentActivityRow(key: ValueKey(order.id), order: order),
            ],
          ],
        ),
      },
    ),
  );
}
