import 'package:flutter/material.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/app_theme.dart';
import 'package:tickora/core/widgets/app_error_view.dart';

/// Shown instead of the app when local storage cannot be opened. It never
/// deletes data; it only offers to try again.
class StartupFailureApp extends StatefulWidget {
  const StartupFailureApp({required this.onRetry, super.key});

  /// Runs one startup attempt. Retry stays disabled until it completes.
  final Future<void> Function() onRetry;

  @override
  State<StartupFailureApp> createState() => _StartupFailureAppState();
}

class _StartupFailureAppState extends State<StartupFailureApp> {
  bool _retrying = false;

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    try {
      await widget.onRetry();
    } on Object catch (error, stackTrace) {
      // The user stays on this screen and can try again.
      AppLogger.error('Startup retry failed', error, stackTrace);
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: AppStrings.appTitle,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    home: Scaffold(
      body: SafeArea(
        child: AppErrorView(
          title: AppStrings.startupFailedTitle,
          message: AppStrings.startupFailedMessage,
          actionLabel: AppStrings.retry,
          onAction: _retrying ? null : _retry,
        ),
      ),
    ),
  );
}
