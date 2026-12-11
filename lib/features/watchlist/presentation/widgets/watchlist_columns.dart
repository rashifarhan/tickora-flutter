import 'package:flutter/material.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';

/// Lays out one watchlist line: the stock, its price and its change.
///
/// When the width allows, they sit in three columns whose widths fit the
/// widest price and change at the current text size, so every row and the
/// column header line up. Otherwise (phones, large text, edit mode) the
/// price sits above the change at the end, and the whole block wraps under
/// the stock when even that does not fit. Text never shrinks.
class WatchlistColumns extends StatelessWidget {
  const WatchlistColumns({
    required this.stock,
    required this.price,
    required this.change,
    super.key,
  });

  final Widget stock;
  final Widget price;
  final Widget change;

  /// Styles of the live cells. Rows use them and the widths are measured
  /// with them, so a measured column always fits its value.
  static TextStyle? priceStyle(TextTheme textTheme) => textTheme.titleSmall;
  static TextStyle? changeStyle(TextTheme textTheme) => textTheme.bodySmall;

  /// Narrowest stock column (at 1× text) worth keeping in column mode.
  static const double _minStockWidth = 120;
  static const double _gap = AppSpacing.sm;

  /// Prices up to this fit their column; larger ones ellipsize. Seed prices
  /// are well under a fifth of it.
  static const Money _widestPrice = Money(9999995);
  static const Money _widestChange = Money(-99995);
  static const Bps _widestChangeBps = Bps(-9995);

  /// The same shape `LiveChangeText` draws, at its widest.
  static String get _widestChangeText =>
      '${AppStrings.arrowDown} '
      '${MoneyFormat.rupees(_widestChange, signed: true)} '
      '(${MoneyFormat.percent(_widestChangeBps)})';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double measure(String text, TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width.ceilToDouble();
    }

    // The price cell pads its flash background on both sides.
    final priceWidth =
        measure(MoneyFormat.rupees(_widestPrice), priceStyle(textTheme)) +
        2 * AppSpacing.xxs;
    final changeWidth = measure(_widestChangeText, changeStyle(textTheme));
    final columnsMinWidth =
        scaler.scale(_minStockWidth) + priceWidth + changeWidth + 2 * _gap;

    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= columnsMinWidth
          ? _Columns(
              stock: stock,
              price: price,
              change: change,
              priceWidth: priceWidth,
              changeWidth: changeWidth,
            )
          : _Stacked(stock: stock, price: price, change: change),
    );
  }
}

class _Columns extends StatelessWidget {
  const _Columns({
    required this.stock,
    required this.price,
    required this.change,
    required this.priceWidth,
    required this.changeWidth,
  });

  final Widget stock;
  final Widget price;
  final Widget change;
  final double priceWidth;
  final double changeWidth;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: stock),
      const SizedBox(width: WatchlistColumns._gap),
      SizedBox(
        width: priceWidth,
        child: Align(alignment: AlignmentDirectional.centerEnd, child: price),
      ),
      const SizedBox(width: WatchlistColumns._gap),
      SizedBox(
        width: changeWidth,
        child: Align(alignment: AlignmentDirectional.centerEnd, child: change),
      ),
    ],
  );
}

class _Stacked extends StatelessWidget {
  const _Stacked({
    required this.stock,
    required this.price,
    required this.change,
  });

  final Widget stock;
  final Widget price;
  final Widget change;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: WatchlistColumns._gap,
    runSpacing: AppSpacing.xxs,
    children: [
      stock,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [price, change],
      ),
    ],
  );
}
