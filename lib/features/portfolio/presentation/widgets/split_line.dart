import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_spacing.dart';

/// [start] on the left and [end] on the right when both fit; otherwise [end]
/// moves under [start]. This is how rows reflow at large text sizes.
class SplitLine extends StatelessWidget {
  const SplitLine({required this.start, required this.end, super.key});

  final Widget start;
  final Widget end;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.xxs,
    children: [start, end],
  );
}
