import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/watchlist/domain/watchlist_failure.dart';
import 'package:tickora/features/watchlist/domain/watchlist_name_rules.dart';

void main() {
  Object? outcome(Result<String> result) => switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => failure,
  };

  test('returns the trimmed name', () {
    expect(outcome(WatchlistNameRules.validate('  Banks  ')), 'Banks');
  });

  test('rejects an empty name', () {
    expect(
      outcome(WatchlistNameRules.validate('')),
      const WatchlistNameEmpty(),
    );
  });

  test('rejects a whitespace-only name', () {
    expect(
      outcome(WatchlistNameRules.validate(' \t\n ')),
      const WatchlistNameEmpty(),
    );
  });

  test('accepts exactly 30 characters', () {
    final name = 'a' * 30;
    expect(outcome(WatchlistNameRules.validate(name)), name);
  });

  test('rejects 31 characters', () {
    expect(
      outcome(WatchlistNameRules.validate('a' * 31)),
      const WatchlistNameTooLong(maxLength: 30),
    );
  });

  test('counts length after trimming', () {
    final name = 'a' * 30;
    expect(outcome(WatchlistNameRules.validate('  $name  ')), name);
  });

  test('counts an emoji as one character', () {
    final name = '${'a' * 29}📈';
    expect(outcome(WatchlistNameRules.validate(name)), name);
  });

  test('rejects a name taken by another list, ignoring case', () {
    expect(
      outcome(
        WatchlistNameRules.validate(
          ' my watchlist ',
          takenNames: ['My Watchlist'],
        ),
      ),
      const WatchlistNameTaken('my watchlist'),
    );
  });

  test('accepts a name that only resembles a taken one', () {
    expect(
      outcome(
        WatchlistNameRules.validate(
          'My Watchlist 2',
          takenNames: ['My Watchlist'],
        ),
      ),
      'My Watchlist 2',
    );
  });
}
