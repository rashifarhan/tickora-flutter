import 'package:flutter/widgets.dart';

/// Supplies the app-wide header actions to every `TitledScreen` below it.
///
/// The tab shell provides it, so core widgets can offer Settings without
/// knowing about routes, and flows pushed above the shell (the ticket, the
/// confirmation) stay focused on their task.
class HeaderActionsScope extends InheritedWidget {
  const HeaderActionsScope({
    required this.onOpenSettings,
    required super.child,
    super.key,
  });

  final VoidCallback onOpenSettings;

  static HeaderActionsScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HeaderActionsScope>();

  @override
  bool updateShouldNotify(HeaderActionsScope oldWidget) =>
      oldWidget.onOpenSettings != onOpenSettings;
}
