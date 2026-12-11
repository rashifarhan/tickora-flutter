/// Who Home is talking to, which decides only the order of its sections and
/// a line of explanatory copy. It never changes a figure or a trading rule.
enum HomeAudience {
  /// Has never traded: no holdings and no orders.
  firstTime,

  /// Has traded at least once.
  returning;

  /// First-time only when the ledger holds neither shares nor orders. One
  /// executed order is enough to count as returning, even after selling
  /// everything.
  static HomeAudience of({
    required bool hasHoldings,
    required bool hasOrders,
  }) => hasHoldings || hasOrders ? returning : firstTime;
}
