import 'package:flutter/material.dart';
import 'package:tickora/core/widgets/app_empty_state.dart';

/// A recoverable error: what happened in plain words, plus a way forward.
/// Never shows a raw exception.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    super.key,
  });

  final String title;
  final String message;
  final String actionLabel;

  /// Null shows the action disabled, e.g. while a retry is running.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => AppEmptyState(
    icon: Icons.error_outline,
    title: title,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}
