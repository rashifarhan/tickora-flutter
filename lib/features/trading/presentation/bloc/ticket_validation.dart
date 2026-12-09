import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/money.dart';

/// Whether the ticket's current input can be submitted, and if not, why.
/// The screen turns each case into an inline message.
sealed class TicketValidation extends Equatable {
  const TicketValidation();

  bool get isValid => this is TicketValid;

  @override
  List<Object> get props => const [];
}

final class TicketValid extends TicketValidation {
  const TicketValid();
}

final class QuantityEmpty extends TicketValidation {
  const QuantityEmpty();
}

/// Decimals, letters, spaces or anything else that is not a whole number.
final class QuantityNotWhole extends TicketValidation {
  const QuantityNotWhole();
}

final class QuantityZero extends TicketValidation {
  const QuantityZero();
}

final class QuantityNegative extends TicketValidation {
  const QuantityNegative();
}

final class QuantityAboveMax extends TicketValidation {
  const QuantityAboveMax(this.max);

  final int max;

  @override
  List<Object> get props => [max];
}

final class FundsShort extends TicketValidation {
  const FundsShort({required this.required, required this.available});

  final Money required;
  final Money available;

  Money get shortfall => required - available;

  @override
  List<Object> get props => [required, available];
}

final class SharesShort extends TicketValidation {
  const SharesShort({required this.requested, required this.held});

  final int requested;
  final int held;

  @override
  List<Object> get props => [requested, held];
}

/// Sell side with no shares of this stock at all.
final class NoHoldingToSell extends TicketValidation {
  const NoHoldingToSell();
}
