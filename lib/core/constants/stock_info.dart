import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/money.dart';

/// Static facts about one listed stock. Live prices never live here; they
/// come from the market repository.
final class StockInfo extends Equatable {
  const StockInfo({
    required this.symbol,
    required this.companyName,
    required this.seedPrice,
  });

  final String symbol;
  final String companyName;

  /// Previous close and opening price of the simulation (a multiple of the
  /// ₹0.05 tick size).
  final Money seedPrice;

  @override
  List<Object> get props => [symbol, companyName, seedPrice];
}
