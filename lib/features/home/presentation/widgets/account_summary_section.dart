import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/features/home/presentation/bloc/account_summary_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/account_summary_state.dart';
import 'package:tickora/features/home/presentation/widgets/account_summary_body.dart';
import 'package:tickora/features/home/presentation/widgets/home_section.dart';
import 'package:tickora/features/home/presentation/widgets/section_loading.dart';
import 'package:tickora/features/home/presentation/widgets/section_message.dart';

/// Total account value, virtual funds, holdings value and unrealised P&L,
/// from one valuation pass. Tapping opens the Portfolio tab.
class AccountSummarySection extends StatelessWidget {
  const AccountSummarySection({super.key});

  @override
  Widget build(BuildContext context) => HomeSection(
    title: HomeStrings.accountTitle,
    actionLabel: HomeStrings.openPortfolio,
    onAction: () => context.go(AppRoutes.portfolio),
    child: BlocBuilder<AccountSummaryCubit, AccountSummaryState>(
      builder: (context, state) => switch (state) {
        AccountSummaryLoading() => const SectionLoading(),
        AccountSummaryFailed() => SectionMessage(
          icon: Icons.error_outline,
          title: HomeStrings.accountErrorTitle,
          message: HomeStrings.accountErrorMessage,
          actionLabel: AppStrings.retry,
          onAction: () => context.read<AccountSummaryCubit>().retry(),
        ),
        AccountSummaryReady(:final summary, :final pricesPaused) => InkWell(
          onTap: () => context.go(AppRoutes.portfolio),
          child: AccountSummaryBody(
            summary: summary,
            pricesPaused: pricesPaused,
          ),
        ),
      },
    ),
  );
}
