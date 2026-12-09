import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';

/// One holding valued at one market snapshot. Every figure is exact paise or
/// basis points; nothing here is stored.
final class HoldingValuation extends Equatable {
  const HoldingValuation({
    required this.symbol,
    required this.quantity,
    required this.averageCost,
    required this.ltp,
    required this.invested,
    required this.currentValue,
    required this.pnl,
    required this.pnlBps,
  });

  final String symbol;
  final int quantity;

  /// Display only (rounded); never used for further math.
  final Money averageCost;

  /// Last traded price, or null when the snapshot has no quote for this
  /// symbol. The row is then valued at cost, so it adds zero P&L.
  final Money? ltp;

  /// Cost basis of the shares held.
  final Money invested;

  /// `ltp × quantity`.
  final Money currentValue;

  /// Unrealised: `currentValue − invested`.
  final Money pnl;

  /// `pnl / invested`, rounded by the shared rule; 0 when nothing was paid.
  final Bps pnlBps;

  @override
  List<Object?> get props => [
    symbol,
    quantity,
    averageCost,
    ltp,
    invested,
    currentValue,
    pnl,
    pnlBps,
  ];
}
