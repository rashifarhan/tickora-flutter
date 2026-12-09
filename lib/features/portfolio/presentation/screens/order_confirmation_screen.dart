import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/widgets/app_empty_state.dart';
import 'package:tickora/core/widgets/app_error_view.dart';
import 'package:tickora/core/widgets/app_loading_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';
import 'package:tickora/features/portfolio/presentation/bloc/order_confirmation_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/order_confirmation_state.dart';
import 'package:tickora/features/portfolio/presentation/widgets/confirmation_actions.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_confirmation_details.dart';

/// Result of an executed order, read by ID from the order history.
///
/// Reached with `go` after a successful order, so there is no Back to the
/// ticket; the actions lead on to holdings, orders or markets.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context) => TitledScreen(
    title: AppStrings.orderConfirmationTitle,
    simulatedLabel: AppStrings.virtualFunds,
    body: BlocBuilder<OrderConfirmationCubit, OrderConfirmationState>(
      builder: (context, state) => switch (state) {
        OrderConfirmationLoading() => const AppLoadingView(),
        OrderConfirmationLoaded(:final order) => OrderConfirmationDetails(
          order: order,
        ),
        OrderConfirmationNotFound() => const _Problem(
          child: AppEmptyState(
            icon: Icons.search_off,
            title: PortfolioStrings.orderNotFoundTitle,
            message: PortfolioStrings.orderNotFoundMessage,
          ),
        ),
        OrderConfirmationFailed() => _Problem(
          child: AppErrorView(
            title: PortfolioStrings.orderErrorTitle,
            message: PortfolioStrings.orderErrorMessage,
            actionLabel: AppStrings.retry,
            onAction: () => context.read<OrderConfirmationCubit>().load(),
          ),
        ),
      },
    ),
  );
}

/// An error or not-found message that still offers every way on.
class _Problem extends StatelessWidget {
  const _Problem({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.md),
    children: [child, const ConfirmationActions()],
  );
}
