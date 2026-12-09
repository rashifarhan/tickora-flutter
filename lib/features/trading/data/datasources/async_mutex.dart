import 'dart:async';

/// Runs async actions one at a time, in the order they were requested.
///
/// The ledger uses it so two orders never read the same balance: each one
/// re-reads the wallet only after the previous order has committed or rolled
/// back.
final class AsyncMutex {
  Future<void> _tail = Future<void>.value();

  Future<T> run<T>(Future<T> Function() action) {
    final previous = _tail;
    final released = Completer<void>();
    _tail = released.future;
    return previous.then((_) => action()).whenComplete(released.complete);
  }
}
