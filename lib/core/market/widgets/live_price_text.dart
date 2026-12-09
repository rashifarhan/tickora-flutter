import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/market/price_direction.dart';
import 'package:tickora/core/market/quote.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/app_durations.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// The live last traded price of [symbol]. Rebuilds only when that symbol's
/// quote changes.
///
/// The background flashes gain/loss for a moment when a new tick moves the
/// price up or down. It never flashes on an unchanged price, on first build,
/// after a reorder or on returning to a tab, and not at all when the platform
/// asks for reduced motion.
class LivePriceText extends StatelessWidget {
  const LivePriceText({required this.symbol, this.style, super.key});

  final String symbol;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<MarketCubit, MarketSnapshot, Quote?>(
        selector: (snapshot) => snapshot.quoteOf(symbol),
        builder: (context, quote) => _FlashingPrice(quote: quote, style: style),
      );
}

class _FlashingPrice extends StatefulWidget {
  const _FlashingPrice({required this.quote, required this.style});

  final Quote? quote;
  final TextStyle? style;

  @override
  State<_FlashingPrice> createState() => _FlashingPriceState();
}

class _FlashingPriceState extends State<_FlashingPrice>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: AppDurations.priceFlash,
  );

  /// The tick already shown. A fresh state (first build, tab return) starts
  /// from the current tick, so it has nothing to flash for.
  int? _lastSeenSeq;
  PriceDirection _flashDirection = PriceDirection.unchanged;
  bool _animationsDisabled = false;

  @override
  void initState() {
    super.initState();
    _lastSeenSeq = widget.quote?.seq;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animationsDisabled = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(_FlashingPrice oldWidget) {
    super.didUpdateWidget(oldWidget);
    final quote = widget.quote;
    if (quote == null) return;
    final lastSeen = _lastSeenSeq;
    _lastSeenSeq = quote.seq;
    if (lastSeen == null || quote.seq <= lastSeen || _animationsDisabled) {
      return;
    }
    final direction = quote.tickDirection;
    if (direction == PriceDirection.unchanged) return;
    _flashDirection = direction;
    _flash.forward(from: 0);
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quote = widget.quote;
    final text = Text(
      quote == null
          ? AppStrings.priceUnavailable
          : MoneyFormat.rupees(quote.ltp),
      style: widget.style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final trading = context.tradingTheme;
    final flashColor = switch (_flashDirection) {
      PriceDirection.up => trading.flashGain,
      PriceDirection.down => trading.flashLoss,
      PriceDirection.unchanged => null,
    };
    return AnimatedBuilder(
      animation: _flash,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: _flash.status == AnimationStatus.forward && flashColor != null
              ? Color.lerp(
                  flashColor,
                  flashColor.withValues(alpha: 0),
                  _flash.value,
                )
              : null,
          borderRadius: AppRadii.input,
        ),
        child: child,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
        child: text,
      ),
    );
  }
}
