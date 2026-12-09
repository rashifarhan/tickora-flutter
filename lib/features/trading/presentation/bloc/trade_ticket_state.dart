import 'package:equatable/equatable.dart';
import 'package:tickora/core/market/quote.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/presentation/bloc/ticket_evaluation.dart';
import 'package:tickora/features/trading/presentation/bloc/ticket_status.dart';

/// The buy/sell ticket for one symbol.
sealed class TradeTicketState extends Equatable {
  const TradeTicketState();

  /// The submit status, for listeners that react to success or rejection.
  TicketStatus get status => const TicketEditing();

  @override
  List<Object?> get props => const [];
}

/// Waiting for the first wallet and holdings read.
final class TicketLoading extends TradeTicketState {
  const TicketLoading();
}

enum TicketProblem {
  /// The symbol is not in the market, so there is no price to trade at.
  unknownSymbol,

  /// Wallet or holdings could not be read, so nothing can be validated.
  ledgerUnavailable,
}

/// The ticket cannot be used; the screen offers a way back.
final class TicketUnavailable extends TradeTicketState {
  const TicketUnavailable(this.problem);

  final TicketProblem problem;

  @override
  List<Object?> get props => [problem];
}

/// Everything the form shows, recomputed on every quote, wallet, holding
/// and input change.
final class TicketReady extends TradeTicketState {
  const TicketReady({
    required this.symbol,
    required this.side,
    required this.quantityInput,
    required this.quote,
    required this.isLive,
    required this.balance,
    required this.heldQuantity,
    required this.evaluation,
    required this.showPriceChangedNotice,
    required this.status,
  });

  final String symbol;
  final OrderSide side;

  /// Raw text of the quantity field, exactly as typed.
  final String quantityInput;

  /// The live quote from the market feed; its price drives every estimate.
  final Quote quote;

  /// False while the feed is paused: orders cannot execute.
  final bool isLive;

  final Money balance;

  /// Shares of [symbol] held now (0 when there is no holding).
  final int heldQuantity;

  final TicketEvaluation evaluation;

  /// A tick flipped the validation while the user was editing. Shown once
  /// per ticket.
  final bool showPriceChangedNotice;

  @override
  final TicketStatus status;

  bool get isSubmitting => status is TicketSubmitting;

  bool get canSubmit =>
      isLive &&
      evaluation.validation.isValid &&
      status is! TicketSubmitting &&
      status is! TicketSucceeded;

  @override
  List<Object?> get props => [
    symbol,
    side,
    quantityInput,
    quote,
    isLive,
    balance,
    heldQuantity,
    evaluation,
    showPriceChangedNotice,
    status,
  ];
}
