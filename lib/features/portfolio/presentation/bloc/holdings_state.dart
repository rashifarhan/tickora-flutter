import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/portfolio/domain/entities/holding_valuation.dart';
import 'package:tickora/features/portfolio/domain/entities/holdings_sort.dart';
import 'package:tickora/features/portfolio/domain/entities/portfolio_totals.dart';
import 'package:tickora/features/portfolio/domain/entities/portfolio_valuation.dart';

/// What the Holdings segment shows.
sealed class HoldingsState extends Equatable {
  const HoldingsState();

  /// True when [other] lays the list out the same way: same kind of state,
  /// and for data the same sort and row order. Price changes inside rows do
  /// not count, so the list rebuilds only when its order changes; each row
  /// follows its own values.
  bool hasSameLayoutAs(HoldingsState other) => switch ((this, other)) {
    (final HoldingsLoaded a, final HoldingsLoaded b) =>
      a.sort == b.sort && listEquals(a.symbols, b.symbols),
    _ => this == other,
  };
}

final class HoldingsLoading extends HoldingsState {
  const HoldingsLoading();

  @override
  List<Object> get props => const [];
}

/// The user owns no shares.
final class HoldingsEmpty extends HoldingsState {
  const HoldingsEmpty();

  @override
  List<Object> get props => const [];
}

final class HoldingsFailed extends HoldingsState {
  const HoldingsFailed(this.failure);

  final Failure failure;

  @override
  List<Object> get props => [failure];
}

/// Holdings valued at the latest market snapshot.
final class HoldingsLoaded extends HoldingsState {
  HoldingsLoaded({required this.sort, required this.valuation})
    : symbols = List.unmodifiable(valuation.rows.map((row) => row.symbol)),
      _rowsBySymbol = Map.unmodifiable({
        for (final row in valuation.rows) row.symbol: row,
      });

  final HoldingsSort sort;
  final PortfolioValuation valuation;

  /// Row order for display.
  final List<String> symbols;

  final Map<String, HoldingValuation> _rowsBySymbol;

  PortfolioTotals get totals => valuation.totals;

  /// Null once [symbol] is no longer held.
  HoldingValuation? rowFor(String symbol) => _rowsBySymbol[symbol];

  @override
  List<Object> get props => [sort, valuation];
}
