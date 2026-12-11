import 'package:flutter/widgets.dart';
import 'package:tickora/core/market/market_repository.dart';

/// Pauses the market feed while the app is hidden and resumes it when the app
/// is shown again, so no ticks are simulated for a screen nobody sees.
///
/// Uses hide/show rather than pause/resume so a minimised desktop window is
/// covered too; on mobile, going to the background passes through hidden.
///
/// Only a pause this binding made is undone on return: a feed the user paused
/// from diagnostics stays paused.
final class FeedLifecycleBinding {
  FeedLifecycleBinding(this._repository, {WidgetsBinding? binding}) {
    _listener = AppLifecycleListener(
      binding: binding,
      onHide: _onHide,
      onShow: _onShow,
    );
  }

  final MarketRepository _repository;
  late final AppLifecycleListener _listener;
  bool _pausedByLifecycle = false;

  void _onHide() {
    if (!_repository.snapshot.isLive) return;
    _pausedByLifecycle = true;
    _repository.pause();
  }

  void _onShow() {
    if (!_pausedByLifecycle) return;
    _pausedByLifecycle = false;
    _repository.resume();
  }

  void dispose() => _listener.dispose();
}
