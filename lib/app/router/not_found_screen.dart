import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/widgets/app_error_view.dart';

/// Shown for any unknown location, with a way back to a real screen.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: AppErrorView(
      title: AppStrings.pageNotFoundTitle,
      message: AppStrings.pageNotFoundMessage,
      actionLabel: AppStrings.goHome,
      onAction: () => context.go(AppRoutes.initial),
    ),
  );
}
