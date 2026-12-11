import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/trading/domain/entities/rejected_order.dart';

/// Why an order was not executed. Presentation switches over this family
/// exhaustively and builds actionable copy from the carried values.
sealed class OrderFailure extends Failure {
  const OrderFailure();
}

/// Quantity is not a whole number from 1 to [max].
final class InvalidQuantity extends OrderFailure {
  const InvalidQuantity({required this.max});

  final int max;

  @override
  List<Object> get props => [max];
}

/// A buy costs more than the virtual funds available.
final class InsufficientFunds extends OrderFailure {
  const InsufficientFunds({required this.required, required this.available});

  final Money required;
  final Money available;

  Money get shortfall => required - available;

  @override
  List<Object> get props => [required, available];
}

/// A sell asks for more shares than are held. [held] is 0 when there is no
/// holding at all.
final class InsufficientShares extends OrderFailure {
  const InsufficientShares({required this.requested, required this.held});

  final int requested;
  final int held;

  @override
  List<Object> get props => [requested, held];
}

/// The symbol is not in the catalog.
final class UnknownSymbol extends OrderFailure {
  const UnknownSymbol(this.symbol);

  final String symbol;

  @override
  List<Object> get props => [symbol];
}

/// The feed is paused, so there is no current price to execute at.
final class MarketPaused extends OrderFailure {
  const MarketPaused();
}

/// An order with this client id was already executed.
final class DuplicateOrder extends OrderFailure {
  const DuplicateOrder(this.clientOrderId);

  final String clientOrderId;

  @override
  List<Object> get props => [clientOrderId];
}

/// The ledger transaction failed and was rolled back. Nothing changed.
final class OrderNotSaved extends OrderFailure {
  const OrderNotSaved(this.cause);

  /// For logging only.
  final Object cause;

  @override
  List<Object> get props => [cause];
}

/// The ledger refused the order and recorded the attempt, so it appears in
/// the order history. Nothing else changed.
final class OrderRejected extends OrderFailure {
  const OrderRejected(this.order);

  final RejectedOrder order;

  @override
  List<Object> get props => [order];
}
