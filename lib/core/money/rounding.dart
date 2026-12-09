/// The single rounding rule used for every derived money value and ratio.
///
/// Divides [numerator] by [denominator] and rounds half away from zero
/// (`2.5 -> 3`, `-2.5 -> -3`). Integer-only, so results are exact and
/// reproducible on every platform.
///
/// Returns 0 when [denominator] is 0, so it never throws. That default is
/// meant for display ratios only (see `Bps.ratio`). Code that moves money
/// validates its denominator first instead of relying on it, as
/// `Money.proportion` does.
int divideRounded(int numerator, int denominator) {
  if (denominator == 0) return 0;

  final isNegative = (numerator < 0) != (denominator < 0);
  final n = numerator.abs();
  final d = denominator.abs();
  final quotient = n ~/ d;
  final remainder = n % d;
  final rounded = remainder * 2 >= d ? quotient + 1 : quotient;
  return isNegative ? -rounded : rounded;
}
