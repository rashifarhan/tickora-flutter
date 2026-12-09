import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_bloc.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_event.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_state.dart';
import 'package:tickora/features/trading/presentation/widgets/order_preview_card.dart';
import 'package:tickora/features/trading/presentation/widgets/quantity_field.dart';
import 'package:tickora/features/trading/presentation/widgets/side_toggle.dart';
import 'package:tickora/features/trading/presentation/widgets/submit_bar.dart';
import 'package:tickora/features/trading/presentation/widgets/ticket_header.dart';
import 'package:tickora/features/trading/presentation/widgets/ticket_messages.dart';

/// The ticket's scrollable form with the submit bar.
///
/// When there is room, the submit bar is pinned below the scrolling form, so
/// it stays visible above the keyboard. On very short windows (landscape
/// phone with the keyboard open, or large text) it moves to the end of the
/// scrolling content instead of squeezing the form. The form widgets keep
/// their positions in the tree either way, so the quantity field keeps its
/// focus and text when the layout switches.
class TicketForm extends StatelessWidget {
  const TicketForm({required this.state, super.key});

  final TicketReady state;

  /// The pinned bar is used only when the body is at least this many
  /// (text-scaled) touch targets tall; below that it scrolls with the form.
  static const double _pinnedBarMinTargets = 5;

  /// The pinned bar never takes more than this share of the body, so the
  /// form above it always keeps room to scroll.
  static const double _pinnedBarMaxShare = 0.5;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TradeTicketBloc>();
    final minHeightToPin = MediaQuery.textScalerOf(context)
        .scale(AppSpacing.minTouchTarget * _pinnedBarMinTargets);
    void submit() => bloc.add(const TicketSubmitted());

    return LayoutBuilder(
      builder: (context, constraints) {
        final pinned = constraints.maxHeight >= minHeightToPin;
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Fields(state: state, bloc: bloc),
                    if (!pinned) ...[
                      const SizedBox(height: AppSpacing.lg),
                      SubmitBar(state: state, pinned: false, onSubmit: submit),
                    ],
                  ],
                ),
              ),
            ),
            if (pinned)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: constraints.maxHeight * _pinnedBarMaxShare,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: SubmitBar(
                      state: state,
                      pinned: true,
                      onSubmit: submit,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Fields extends StatelessWidget {
  const _Fields({required this.state, required this.bloc});

  final TicketReady state;
  final TradeTicketBloc bloc;

  @override
  Widget build(BuildContext context) {
    final editable = !state.isSubmitting;
    final helper = switch (state.side) {
      OrderSide.buy => TradingStrings.maxBuyable(state.evaluation.maxBuyable),
      OrderSide.sell => TradingStrings.youHold(state.heldQuantity),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TicketHeader(state: state),
        const SizedBox(height: AppSpacing.md),
        SideToggle(
          side: state.side,
          onChanged: editable
              ? (side) => bloc.add(TicketSideChanged(side))
              : null,
        ),
        const SizedBox(height: AppSpacing.lg),
        QuantityField(
          initialText: state.quantityInput,
          helperText: helper,
          errorText: TicketMessages.validation(
            state.evaluation.validation,
            state.symbol,
          ),
          enabled: editable,
          onChanged: (input) => bloc.add(TicketQuantityChanged(input)),
        ),
        const SizedBox(height: AppSpacing.lg),
        OrderPreviewCard(state: state),
      ],
    );
  }
}
