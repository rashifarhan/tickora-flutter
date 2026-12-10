import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_durations.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// The round mark at the top of an order result: a tick when the order
/// executed, a cross when it was rejected.
///
/// The tick is the accent green for Buy and Sell alike, because it means
/// "completed"; red is kept for P&L and for a rejection. It draws in once
/// when [animate] is set, and appears still when the platform asks for
/// reduced motion.
class OrderResultMark extends StatefulWidget {
  const OrderResultMark({
    required this.executed,
    required this.animate,
    super.key,
  });

  final bool executed;
  final bool animate;

  /// Diameter of the circle.
  static const double size = AppSpacing.xxl * 2 + AppSpacing.xs;

  @override
  State<OrderResultMark> createState() => _OrderResultMarkState();
}

class _OrderResultMarkState extends State<OrderResultMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.resultMark,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = !widget.animate || MediaQuery.disableAnimationsOf(context);
    if (still) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    final fill = widget.executed ? trading.accentTint : trading.flashLoss;
    final ink = widget.executed ? trading.accent : trading.loss;
    final circle = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    final glyph = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1, curve: Curves.easeOut),
    );
    return ExcludeSemantics(
      child: ScaleTransition(
        scale: circle,
        child: SizedBox.square(
          dimension: OrderResultMark.size,
          child: DecoratedBox(
            decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
            child: ScaleTransition(
              scale: glyph,
              child: Icon(
                widget.executed ? Icons.check_rounded : Icons.close_rounded,
                size: OrderResultMark.size / 2,
                color: ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
