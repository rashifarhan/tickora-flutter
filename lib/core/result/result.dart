import 'package:tickora/core/result/failure.dart';

/// The outcome of an operation that can fail in an expected way.
///
/// Repositories return a [Result] instead of throwing across layers, and
/// callers handle both cases with an exhaustive `switch`. This sealed family
/// lives in one file because Dart requires it.
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
