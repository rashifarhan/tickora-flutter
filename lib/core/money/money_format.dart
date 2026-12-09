import 'package:intl/intl.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';

/// Formats [Money] and [Bps] for display, built from integers only.
///
/// Indian digit grouping (`1,00,000.00`), a true minus sign (U+2212) for
/// negatives, and an explicit `+` only when `signed` is requested.
abstract final class MoneyFormat {
  static final NumberFormat _indianGrouping = NumberFormat('#,##,##0', 'en_IN');

  static const String _rupee = '₹';
  static const String _minus = '−';

  /// `₹1,452.50`, or `+₹1,452.50` / `−₹12.05` when [signed].
  static String rupees(Money amount, {bool signed = false}) =>
      '${_sign(amount.paise, signed: signed)}$_rupee${_digits(amount.paise)}';

  /// `1,452.50` without the currency symbol, for dense rows and tables.
  /// Negative amounts keep their minus sign.
  static String plain(Money amount, {bool signed = false}) =>
      '${_sign(amount.paise, signed: signed)}${_digits(amount.paise)}';

  /// `+1.25%` / `−0.40%` / `0.00%`.
  static String percent(Bps bps, {bool signed = true}) {
    final whole = bps.value.abs() ~/ 100;
    final fraction = (bps.value.abs() % 100).toString().padLeft(2, '0');
    return '${_sign(bps.value, signed: signed)}$whole.$fraction%';
  }

  static String _digits(int paise) {
    final abs = paise.abs();
    final rupees = _indianGrouping.format(abs ~/ 100);
    final fraction = (abs % 100).toString().padLeft(2, '0');
    return '$rupees.$fraction';
  }

  static String _sign(int value, {required bool signed}) {
    if (value < 0) return _minus;
    if (signed && value > 0) return '+';
    return '';
  }
}
