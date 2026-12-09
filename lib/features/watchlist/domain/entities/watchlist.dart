import 'package:equatable/equatable.dart';

/// A named, ordered list of stock symbols the user follows.
///
/// Holds symbols only: prices are looked up live by symbol, so the same stock
/// in two lists always shows the same quote.
final class Watchlist extends Equatable {
  Watchlist({
    required this.id,
    required this.name,
    required List<String> symbols,
  }) : symbols = List.unmodifiable(symbols);

  final String id;
  final String name;

  /// In display order.
  final List<String> symbols;

  bool contains(String symbol) => symbols.contains(symbol);

  Watchlist copyWith({String? name, List<String>? symbols}) => Watchlist(
    id: id,
    name: name ?? this.name,
    symbols: symbols ?? this.symbols,
  );

  /// This list without [symbol]; unchanged if it is not present.
  Watchlist withoutSymbol(String symbol) =>
      copyWith(symbols: [...symbols.where((s) => s != symbol)]);

  /// This list with [symbol] at [index] (clamped to the list bounds);
  /// unchanged if it is already present.
  Watchlist withSymbolAt(String symbol, int index) {
    if (contains(symbol)) return this;
    final position = index.clamp(0, symbols.length);
    return copyWith(symbols: [...symbols]..insert(position, symbol));
  }

  /// This list with the symbol at [from] moved so it ends up at [to].
  /// Unchanged if either index is out of range.
  Watchlist withSymbolMoved({required int from, required int to}) {
    bool inRange(int i) => i >= 0 && i < symbols.length;
    if (!inRange(from) || !inRange(to) || from == to) return this;
    final reordered = [...symbols];
    final symbol = reordered.removeAt(from);
    reordered.insert(to, symbol);
    return copyWith(symbols: reordered);
  }

  @override
  List<Object> get props => [id, name, symbols];
}
