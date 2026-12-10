import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/strings/screen_guides.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/widgets/app_empty_state.dart';
import 'package:tickora/core/widgets/app_error_view.dart';
import 'package:tickora/core/widgets/app_loading_view.dart';
import 'package:tickora/core/widgets/max_content_width.dart';
import 'package:tickora/core/widgets/simulated_label.dart';
import 'package:tickora/core/widgets/titled_screen.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/portfolio/presentation/bloc/order_confirmation_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/order_confirmation_state.dart';
import 'package:tickora/features/portfolio/presentation/widgets/confirmation_actions.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_rejected_view.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_success_view.dart';

/// The result of an order, read by id from the ledger: executed or rejected.
///
/// Right after the order ([placed]) it is a full-screen result with the
/// mark and a title; opened from the history it is "Order details" with a
/// Back button.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({
    required this.orderId,
    this.placed = false,
    super.key,
  });

  final String orderId;
  final bool placed;

  @override
  Widget build(BuildContext context) {
    final body = BlocBuilder<OrderConfirmationCubit, OrderConfirmationState>(
      builder: (context, state) => switch (state) {
        OrderConfirmationLoading() => const AppLoadingView(),
        OrderConfirmationLoaded(entry: ExecutedEntry(:final order)) =>
          OrderSuccessView(order: order, placed: placed),
        OrderConfirmationLoaded(entry: RejectedEntry(:final order)) =>
          OrderRejectedView(order: order, placed: placed),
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
    );
    if (!placed) {
      return TitledScreen(
        guide: ScreenGuides.orderDetails,
        title: PortfolioStrings.orderDetailsTitle,
        simulatedLabel: AppStrings.virtualFunds,
        body: body,
      );
    }
    return Scaffold(
      body: SafeArea(
        child: MaxContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SimulatedLabel(label: AppStrings.virtualFunds),
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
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
