import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_bloc.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_event.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_state.dart';
import 'package:tickora/features/trading/presentation/widgets/order_preview_card.dart';
import 'package:tickora/features/trading/presentation/widgets/quantity_stepper.dart';
import 'package:tickora/features/trading/presentation/widgets/side_toggle.dart';
import 'package:tickora/features/trading/presentation/widgets/submit_bar.dart';
import 'package:tickora/features/trading/presentation/widgets/ticket_header.dart';
import 'package:tickora/features/trading/presentation/widgets/ticket_messages.dart';
import 'package:tickora/features/trading/presentation/widgets/ticket_value_row.dart';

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TicketHeader(state: state),
        const SizedBox(height: AppSpacing.lg),
        SideToggle(
          side: state.side,
          onChanged: editable
              ? (side) => bloc.add(TicketSideChanged(side))
              : null,
        ),
        const SizedBox(height: AppSpacing.lg),
        _QuantitySection(state: state, bloc: bloc),
        const SizedBox(height: AppSpacing.md),
        OrderPreviewCard(state: state),
        const SizedBox(height: AppSpacing.sm),
        const _PriceNote(),
      ],
    );
  }
}

/// "Number of shares", the stepper, and what the user has to trade with.
class _QuantitySection extends StatelessWidget {
  const _QuantitySection({required this.state, required this.bloc});

  final TicketReady state;
  final TradeTicketBloc bloc;

  @override
  Widget build(BuildContext context) {
    final evaluation = state.evaluation;
    final stepDown = evaluation.stepDown;
    final stepUp = evaluation.stepUp;
    final (maxHint, availableRow) = switch (state.side) {
      OrderSide.buy => (
        TradingStrings.maxBuyHint,
        TicketValueRow(
          label: TradingStrings.availableFunds,
          info: Glossary.availableFunds,
          value: MoneyFormat.rupees(state.balance),
        ),
      ),
      OrderSide.sell => (
        TradingStrings.maxSellHint,
        TicketValueRow(
          label: TradingStrings.sharesYouOwn,
          value: TradingStrings.count(state.heldQuantity),
        ),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          TradingStrings.numberOfShares,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        QuantityStepper(
          text: state.quantityInput,
          errorText: TicketMessages.validation(
            evaluation.validation,
            state.symbol,
          ),
          enabled: !state.isSubmitting,
          onChanged: (input) => bloc.add(TicketQuantityChanged(input)),
          onDecrease: stepDown == null
              ? null
              : () => bloc.add(const TicketQuantityDecreased()),
          onIncrease: stepUp == null
              ? null
              : () => bloc.add(const TicketQuantityIncreased()),
          onMax: evaluation.maxForSide < 1
              ? null
              : () => bloc.add(const TicketMaxQuantityRequested()),
          maxHint: maxHint,
        ),
        availableRow,
      ],
    );
  }
}

/// The reminder that the estimate is not the execution price.
class _PriceNote extends StatelessWidget {
  const _PriceNote();

  @override
  Widget build(BuildContext context) {
    final muted = context.tradingTheme.muted;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, color: muted, size: AppSpacing.md),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            TradingStrings.previewNote,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: muted),
          ),
        ),
      ],
    );
  }
}
