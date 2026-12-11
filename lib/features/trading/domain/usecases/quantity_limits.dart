import 'dart:math' as math;

import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

/// How far the ticket's quantity controls may go, as pure functions.
///
/// These only suggest a quantity; `OrderRules` still decides whether the
/// order is allowed, at the price the ledger reads at submission.
abstract final class QuantityLimits {
  /// The most whole shares one order on [side] can be for right now.
  ///
  /// Buy: what [balance] pays for at [price]; Sell: the shares held. Both are
  /// capped at [maxQuantity], and are 0 when nothing can be traded.
  static int maxFor({
    required OrderSide side,
    required Money price,
    required Money balance,
    required int heldQuantity,
    required int maxQuantity,
  }) {
    final available = switch (side) {
      OrderSide.buy => balance.wholeUnitsAt(price),
      OrderSide.sell => heldQuantity,
    };
    return math.max(0, math.min(available, maxQuantity));
  }

  /// The quantity after one tap on +, or null when + must do nothing.
  ///
  /// An empty or unreadable [current] starts at 1. It never goes above
  /// [limit], and nothing is offered when [limit] is below 1.
  static int? stepUp(int? current, {required int limit}) {
    if (limit < 1) return null;
    if (current == null || current < 1) return 1;
    return current < limit ? current + 1 : null;
  }

  /// The quantity after one tap on −, or null when − must do nothing.
  ///
  /// It never goes below 1. A quantity above [limit] comes straight back to
  /// the limit, so one tap makes an oversized order fit again.
  static int? stepDown(int? current, {required int limit}) {
    if (current == null || current <= 1) return null;
    final next = current - 1;
    return limit >= 1 && next > limit ? limit : next;
  }
}
