import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';

/// Centered progress indicator for a screen's loading state.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      label: AppStrings.loading,
      child: const CircularProgressIndicator(),
    ),
  );
}
