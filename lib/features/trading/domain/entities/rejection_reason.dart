import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/money.dart';

/// Why the ledger refused an order it then recorded as rejected.
///
/// Only reasons a user can understand and act on are recorded; programming
/// guards (an invalid quantity, an unknown symbol, a duplicate) and storage
/// errors are not.
sealed class RejectionReason extends Equatable {
  const RejectionReason();
}

/// At the execution price the buy cost more than the virtual funds.
final class NotEnoughFunds extends RejectionReason {
  const NotEnoughFunds({required this.required, required this.available});

  final Money required;
  final Money available;

  Money get shortfall => required - available;

  @override
  List<Object> get props => [required, available];
}

/// The sell asked for more shares than were held.
final class NotEnoughShares extends RejectionReason {
  const NotEnoughShares({required this.held});

  final int held;

  @override
  List<Object> get props => [held];
}

/// The simulated market was paused, so there was no price to execute at.
final class MarketWasPaused extends RejectionReason {
  const MarketWasPaused();

  @override
  List<Object> get props => const [];
}
