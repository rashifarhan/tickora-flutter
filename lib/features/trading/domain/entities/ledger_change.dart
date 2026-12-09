import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/money.dart';

/// What one order does to the ledger, worked out before anything is written.
///
/// The repository writes exactly these values in its transaction, and the
/// ticket shows the same values as its "what this order does" preview, so the
/// preview can never disagree with what is executed at the same price.
final class LedgerChange extends Equatable {
  const LedgerChange({
    required this.value,
    required this.balanceAfter,
    required this.quantityAfter,
    required this.costBasisAfter,
    required this.realizedPnl,
  });

  /// `price × quantity`: debited on a buy, credited on a sell.
  final Money value;

  final Money balanceAfter;

  /// Shares held after the order. 0 means the holding is closed.
  final int quantityAfter;

  /// Cost basis of the shares still held after the order.
  final Money costBasisAfter;

  /// Sells only: proceeds minus the cost basis removed. Null for buys.
  final Money? realizedPnl;

  @override
  List<Object?> get props => [
    value,
    balanceAfter,
    quantityAfter,
    costBasisAfter,
    realizedPnl,
  ];
}
