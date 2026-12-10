import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/screen_guides.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/widgets/app_error_view.dart';
import 'package:tickora/core/widgets/app_loading_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';
import 'package:tickora/features/trading/presentation/bloc/ticket_status.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_bloc.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_state.dart';
import 'package:tickora/features/trading/presentation/widgets/ticket_form.dart';

/// Buy/sell ticket for one stock. Expects a [TradeTicketBloc] above it.
class TradeScreen extends StatelessWidget {
  const TradeScreen({required this.symbol, super.key});

  /// A symbol already validated against the catalog by the router. The
  /// bloc above reads the ticket's quote for it.
  final String symbol;

  @override
  Widget build(BuildContext context) => TitledScreen(
    guide: ScreenGuides.trade,
    // The stock is named in the ticket's own header; the bar names the order
    // type, which is the only one the simulated market supports.
    title: TradingStrings.marketOrder,
    simulatedLabel: AppStrings.simulatedMarket,
    body: BlocConsumer<TradeTicketBloc, TradeTicketState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStatusChanged,
      builder: (context, state) => switch (state) {
        TicketLoading() => const AppLoadingView(),
        TicketUnavailable(:final problem) => _Unavailable(problem: problem),
        final TicketReady ready => TicketForm(state: ready),
      },
    ),
  );

  static void _onStatusChanged(BuildContext context, TradeTicketState state) {
    switch (state.status) {
      case TicketSucceeded(:final orderId):
        unawaited(HapticFeedback.mediumImpact());
        // Replace the ticket, so Back cannot resubmit the order; Done and
        // Back then return to where the order was placed from.
        context.pushReplacement(
          AppRoutes.confirmationFor(orderId, placed: true),
        );
      case TicketRejected(failure: OrderRejected(:final order)):
        unawaited(HapticFeedback.heavyImpact());
        // Nothing executed, so the ticket stays underneath with its inputs
        // for "Change order".
        unawaited(
          context.push(AppRoutes.confirmationFor(order.id, placed: true)),
        );
      case TicketRejected():
        unawaited(HapticFeedback.heavyImpact());
      case TicketEditing() || TicketSubmitting():
        break;
    }
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.problem});

  final TicketProblem problem;

  @override
  Widget build(BuildContext context) {
    final (title, message) = switch (problem) {
      TicketProblem.unknownSymbol => (
        TradingStrings.unknownSymbolTitle,
        TradingStrings.unknownSymbolMessage,
      ),
      TicketProblem.ledgerUnavailable => (
        TradingStrings.ledgerUnavailableTitle,
        TradingStrings.ledgerUnavailableMessage,
      ),
    };
    return AppErrorView(
      title: title,
      message: message,
      actionLabel: AppStrings.goHome,
      onAction: () => context.go(AppRoutes.watchlist),
    );
  }
}
