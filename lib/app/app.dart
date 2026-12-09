import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/app_theme.dart';

/// Root widget: theming (light/dark from the system for now; the settings
/// feature adds a user choice) and routing.
class TickoraApp extends StatelessWidget {
  const TickoraApp({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: AppStrings.appTitle,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    routerConfig: router,
  );
}
