import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/features/home/presentation/bloc/account_summary_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/account_summary_state.dart';
import 'package:tickora/features/home/presentation/widgets/account_summary_body.dart';
import 'package:tickora/features/home/presentation/widgets/section_loading.dart';
import 'package:tickora/features/home/presentation/widgets/section_message.dart';

/// Total account value and its overall change, then virtual funds and
/// holdings value, all from one valuation pass. Tapping opens the Portfolio
/// tab, where unrealised P&L is broken down per holding.
class AccountSummarySection extends StatelessWidget {
  const AccountSummarySection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AccountSummaryCubit, AccountSummaryState>(
        builder: (context, state) => switch (state) {
          AccountSummaryLoading() => const Card(child: SectionLoading()),
          AccountSummaryFailed() => Card(
            child: SectionMessage(
              icon: Icons.error_outline,
              title: HomeStrings.accountErrorTitle,
              message: HomeStrings.accountErrorMessage,
              actionLabel: AppStrings.retry,
              onAction: () => context.read<AccountSummaryCubit>().retry(),
            ),
          ),
          AccountSummaryReady(:final summary, :final pricesPaused) =>
            AccountSummaryBody(
              summary: summary,
              pricesPaused: pricesPaused,
              onOpenPortfolio: () => context.go(AppRoutes.portfolio),
            ),
        },
      );
}
