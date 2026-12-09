import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/app_theme.dart';
import 'package:tickora/core/widgets/app_error_view.dart';

/// Shown instead of the app when local storage cannot be opened. It never
/// deletes data; it only offers to try again.
class StartupFailureApp extends StatelessWidget {
  const StartupFailureApp({required this.onRetry, super.key});

  final VoidCallback onRetry;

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
          onAction: onRetry,
        ),
      ),
    ),
  );
}
