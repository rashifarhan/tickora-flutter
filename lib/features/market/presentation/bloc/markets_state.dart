import 'package:equatable/equatable.dart';
import 'package:tickora/core/constants/stock_info.dart';

/// What the Markets list shows. Prices are not part of this state: each row
/// selects its own quote from `MarketCubit`, so this state changes only when
/// the list itself does.
sealed class MarketsState extends Equatable {
  const MarketsState();

  @override
  List<Object> get props => [];
}

final class MarketsLoading extends MarketsState {
  const MarketsLoading();
}

final class MarketsEmpty extends MarketsState {
  const MarketsEmpty();
}

/// A listed stock has no quote, so the list cannot be shown consistently.
final class MarketsUnavailable extends MarketsState {
  const MarketsUnavailable();
}

final class MarketsLoaded extends MarketsState {
  MarketsLoaded(List<StockInfo> stocks) : stocks = List.unmodifiable(stocks);

  /// In catalog order.
  final List<StockInfo> stocks;

  @override
  List<Object> get props => [stocks];
}
