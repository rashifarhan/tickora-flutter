import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';

/// Portfolio-wide sums, computed in the same pass as the rows they add up.
final class PortfolioTotals extends Equatable {
  const PortfolioTotals({
    required this.invested,
    required this.currentValue,
    required this.pnl,
    required this.pnlBps,
  });

  final Money invested;
  final Money currentValue;

  /// Equals the sum of every row's P&L.
  final Money pnl;

  /// Total P&L over total invested (not an average of the row percentages).
  final Bps pnlBps;

  @override
  List<Object> get props => [invested, currentValue, pnl, pnlBps];
}
