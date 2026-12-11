import 'package:tickora/core/clock/clock.dart';

/// A clock tests can set and advance by hand.
final class FakeClock implements Clock {
  FakeClock([DateTime? start])
    : _now = start ?? DateTime.utc(2026, 12, 9, 9, 15);

  DateTime _now;

  @override
  DateTime now() => _now;

  void advance(Duration by) => _now = _now.add(by);
}
