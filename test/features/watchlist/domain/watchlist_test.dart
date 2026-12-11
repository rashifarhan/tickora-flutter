import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';

void main() {
  final list = Watchlist(
    id: 'w1',
    name: 'Banks',
    symbols: const ['HDFCBANK', 'SBIN', 'ICICIBANK'],
  );

  test('symbols cannot be modified', () {
    expect(() => list.symbols.add('TCS'), throwsUnsupportedError);
  });

  test('moves a symbol down to its final index', () {
    expect(list.withSymbolMoved(from: 0, to: 2).symbols, [
      'SBIN',
      'ICICIBANK',
      'HDFCBANK',
    ]);
  });

  test('moves a symbol up to its final index', () {
    expect(list.withSymbolMoved(from: 2, to: 0).symbols, [
      'ICICIBANK',
      'HDFCBANK',
      'SBIN',
    ]);
  });

  test('ignores a move with an index out of range', () {
    expect(list.withSymbolMoved(from: 0, to: 3), list);
    expect(list.withSymbolMoved(from: -1, to: 0), list);
  });

  test('removes a symbol and keeps the rest in order', () {
    expect(list.withoutSymbol('SBIN').symbols, ['HDFCBANK', 'ICICIBANK']);
  });

  test('puts a removed symbol back at its index', () {
    expect(list.withoutSymbol('SBIN').withSymbolAt('SBIN', 1), list);
  });

  test('clamps an insert index past the end', () {
    expect(list.withSymbolAt('TCS', 99).symbols.last, 'TCS');
  });

  test('does not insert a symbol twice', () {
    expect(list.withSymbolAt('SBIN', 0), list);
  });
}
