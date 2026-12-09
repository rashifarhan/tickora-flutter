import 'package:flutter/widgets.dart';

/// Calls [onShown] each time [child] comes back into view after being
/// hidden, without polling.
///
/// The tab shell keeps hidden tabs alive with tickers muted, so a
/// [TickerMode] change from off to on means this tab is visible again. Home
/// uses it to pick up a different active watchlist chosen on the Watchlist
/// tab, which the active-list store does not broadcast.
class RefreshWhenShown extends StatefulWidget {
  const RefreshWhenShown({
    required this.onShown,
    required this.child,
    super.key,
  });

  final VoidCallback onShown;
  final Widget child;

  @override
  State<RefreshWhenShown> createState() => _RefreshWhenShownState();
}

class _RefreshWhenShownState extends State<RefreshWhenShown> {
  bool? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shown = TickerMode.valuesOf(context).enabled;
    if (_shown == false && shown) widget.onShown();
    _shown = shown;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
