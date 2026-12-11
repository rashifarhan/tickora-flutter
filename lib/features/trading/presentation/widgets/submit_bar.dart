import 'package:flutter/material.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/presentation/bloc/ticket_status.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_state.dart';
import 'package:tickora/features/trading/presentation/widgets/ticket_messages.dart';

/// The full-width submit pill ("Buy 10 shares") and, above it, the one
/// notice that matters most right now: a rejection, a paused market, a
/// price change, or why the button is disabled.
class SubmitBar extends StatelessWidget {
  const SubmitBar({
    required this.state,
    required this.onSubmit,
    required this.pinned,
    super.key,
  });

  final TicketReady state;
  final VoidCallback onSubmit;

  /// Pinned under the form with a bounded height: a long notice scrolls
  /// inside the bar so the button itself never leaves the screen.
  final bool pinned;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    final quantity = state.evaluation.quantity;
    final (label, background, foreground) = switch (state.side) {
      // Buy keeps the theme's accent-green FilledButton.
      OrderSide.buy => (TradingStrings.buyShares(quantity), null, null),
      OrderSide.sell => (
        TradingStrings.sellShares(quantity),
        trading.loss,
        trading.onLossFill,
      ),
    };
    final notice = _notice(state);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (notice != null) ...[
          if (pinned)
            Flexible(child: SingleChildScrollView(child: notice))
          else
            notice,
          const SizedBox(height: AppSpacing.sm),
        ],
        FilledButton(
          onPressed: state.canSubmit ? onSubmit : null,
          style: FilledButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Text(
              state.isSubmitting ? TradingStrings.placingOrder : label,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }

  static Widget? _notice(TicketReady state) {
    final blocked = TicketMessages.blockedReason(state.evaluation.validation);
    return switch (state.status) {
      TicketRejected(:final failure) => _Notice(
        message: TicketMessages.rejection(failure, state.symbol),
        isError: true,
      ),
      _ when !state.isLive => const _Notice(
        message: TradingStrings.marketPaused,
        isError: false,
      ),
      _ when state.showPriceChangedNotice => const _Notice(
        message: TradingStrings.priceChanged,
        isError: false,
      ),
      _ when blocked != null => _Notice(message: blocked, isError: false),
      _ => null,
    };
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    final color = isError ? trading.loss : trading.secondaryText;

    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.info_outline,
            color: color,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
