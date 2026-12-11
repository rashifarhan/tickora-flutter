import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/watchlist/domain/watchlist_failure.dart';

/// The rules for a watchlist name, shared by the inline form validation and
/// the repository, so both always agree.
abstract final class WatchlistNameRules {
  static const int maxLength = 30;

  /// Trims [raw] and checks it is 1 to [maxLength] characters and differs,
  /// ignoring case, from every name in [takenNames]. Returns the trimmed
  /// name to store.
  ///
  /// Length counts Unicode code points, matching SQLite's `length()` in the
  /// table's CHECK constraint.
  static Result<String> validate(
    String raw, {
    Iterable<String> takenNames = const [],
  }) {
    final name = raw.trim();
    if (name.isEmpty) return const Err(WatchlistNameEmpty());
    if (name.runes.length > maxLength) {
      return const Err(WatchlistNameTooLong(maxLength: maxLength));
    }
    final folded = name.toLowerCase();
    if (takenNames.any((taken) => taken.trim().toLowerCase() == folded)) {
      return Err(WatchlistNameTaken(name));
    }
    return Ok(name);
  }
}
