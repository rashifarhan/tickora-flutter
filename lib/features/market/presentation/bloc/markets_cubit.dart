import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/stock_info.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/features/market/presentation/bloc/markets_state.dart';

/// Decides which stocks the Markets tab lists. It never holds prices.
class MarketsCubit extends Cubit<MarketsState> {
  MarketsCubit(this._repository, {List<StockInfo> stocks = StockCatalog.all})
    : _stocks = List.unmodifiable(stocks),
      super(const MarketsLoading());

  final MarketRepository _repository;
  final List<StockInfo> _stocks;

  /// Lists every stock, provided the market has a quote for each of them.
  void load() {
    if (_stocks.isEmpty) {
      emit(const MarketsEmpty());
      return;
    }
    final snapshot = _repository.snapshot;
    final complete = _stocks.every((s) => snapshot.quoteOf(s.symbol) != null);
    emit(complete ? MarketsLoaded(_stocks) : const MarketsUnavailable());
  }

  void feedResumed() => _repository.resume();
}
