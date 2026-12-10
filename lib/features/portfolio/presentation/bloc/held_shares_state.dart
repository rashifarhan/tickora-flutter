import 'package:equatable/equatable.dart';

/// Shares held now, by symbol, as the order result shows them.
sealed class HeldSharesState extends Equatable {
  const HeldSharesState();
}

final class HeldSharesLoading extends HeldSharesState {
  const HeldSharesLoading();

  @override
  List<Object> get props => const [];
}

final class HeldSharesKnown extends HeldSharesState {
  HeldSharesKnown(Map<String, int> quantities)
    : quantities = Map.unmodifiable(quantities);

  /// Symbols with no holding are absent: they hold 0.
  final Map<String, int> quantities;

  int of(String symbol) => quantities[symbol] ?? 0;

  @override
  List<Object> get props => [quantities];
}

/// The holdings could not be read.
final class HeldSharesUnavailable extends HeldSharesState {
  const HeldSharesUnavailable();

  @override
  List<Object> get props => const [];
}
