import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/widgets/app_empty_state.dart';

/// Temporary body for tabs whose feature has not landed yet.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({required this.icon, super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => AppEmptyState(
    icon: icon,
    title: AppStrings.comingSoonTitle,
    message: AppStrings.comingSoonMessage,
  );
}
