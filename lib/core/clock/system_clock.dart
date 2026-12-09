import 'package:tickora/core/clock/clock.dart';

/// The real wall clock, used outside tests.
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
