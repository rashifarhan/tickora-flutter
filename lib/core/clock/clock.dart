/// Source of the current time. Injected everywhere so tests control time and
/// domain/data code never calls `DateTime.now()` directly.
abstract interface class Clock {
  DateTime now();
}
