/// The single rounding rule used for every derived money value and ratio.
///
/// Divides [numerator] by [denominator] and rounds half away from zero
/// (`2.5 -> 3`, `-2.5 -> -3`). Integer-only, so results are exact and
/// reproducible on every platform.
///
/// Returns 0 when [denominator] is 0. Callers use this for ratios such as
/// P&L % on a zero cost basis, where "no change" is the meaningful answer;
/// it never throws.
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
