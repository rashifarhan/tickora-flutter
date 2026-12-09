import 'package:fake_async/fake_async.dart';
import 'package:tickora/core/clock/clock.dart';

/// A [Clock] that follows `fake_async` time, so timestamps advance exactly
/// with `async.elapse`.
final class FakeAsyncClock implements Clock {
  FakeAsyncClock(this._async, [DateTime? start])
    : _start = start ?? DateTime.utc(2026, 12, 9, 9, 15);

  final FakeAsync _async;
  final DateTime _start;

  @override
  DateTime now() => _start.add(_async.elapsed);
}
