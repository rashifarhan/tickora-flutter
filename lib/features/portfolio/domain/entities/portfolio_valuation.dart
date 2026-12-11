import 'package:equatable/equatable.dart';
import 'package:tickora/features/portfolio/domain/entities/holding_valuation.dart';
import 'package:tickora/features/portfolio/domain/entities/portfolio_totals.dart';

/// Every holding valued at one market snapshot, in display order, with the
/// totals of exactly those rows.
final class PortfolioValuation extends Equatable {
  PortfolioValuation({
    required List<HoldingValuation> rows,
    required this.totals,
  }) : rows = List.unmodifiable(rows);

  final List<HoldingValuation> rows;
  final PortfolioTotals totals;

  bool get isEmpty => rows.isEmpty;

  @override
  List<Object> get props => [rows, totals];
}
