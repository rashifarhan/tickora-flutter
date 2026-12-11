import 'package:equatable/equatable.dart';
import 'package:tickora/core/market/quote.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

sealed class TradeTicketEvent extends Equatable {
  const TradeTicketEvent();

  @override
  List<Object?> get props => const [];
}

/// The user picked Buy or Sell.
final class TicketSideChanged extends TradeTicketEvent {
  const TicketSideChanged(this.side);

  final OrderSide side;

  @override
  List<Object?> get props => [side];
}

/// The quantity field changed; [input] is the raw text.
final class TicketQuantityChanged extends TradeTicketEvent {
  const TicketQuantityChanged(this.input);

  final String input;

  @override
  List<Object?> get props => [input];
}

/// The user tapped + on the quantity stepper.
final class TicketQuantityIncreased extends TradeTicketEvent {
  const TicketQuantityIncreased();
}

/// The user tapped − on the quantity stepper.
final class TicketQuantityDecreased extends TradeTicketEvent {
  const TicketQuantityDecreased();
}

/// The user tapped Max: the most shares this side allows right now.
final class TicketMaxQuantityRequested extends TradeTicketEvent {
  const TicketMaxQuantityRequested();
}

/// The user tapped the submit button. Dropped while one is in flight.
final class TicketSubmitted extends TradeTicketEvent {
  const TicketSubmitted();
}

/// The feed published a snapshot. Added by the bloc itself.
final class TicketQuoteUpdated extends TradeTicketEvent {
  const TicketQuoteUpdated({required this.quote, required this.isLive});

  final Quote? quote;
  final bool isLive;

  @override
  List<Object?> get props => [quote, isLive];
}

/// The ledger reported the wallet balance. Added by the bloc itself.
final class TicketBalanceUpdated extends TradeTicketEvent {
  const TicketBalanceUpdated(this.balance);

  final Result<Money> balance;

  @override
  List<Object?> get props => [balance];
}

/// The ledger reported holdings. Added by the bloc itself.
final class TicketHoldingsUpdated extends TradeTicketEvent {
  const TicketHoldingsUpdated(this.holdings);

  final Result<List<Holding>> holdings;

  @override
  List<Object?> get props => [holdings];
}
