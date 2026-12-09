import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:tickora/core/theme/app_breakpoints.dart';

/// Centres [child] and caps its width at [AppBreakpoints.contentMaxWidth], so
/// rows never stretch across a tablet or desktop window. The child still
/// receives tight constraints and fills the height it is given.
class MaxContentWidth extends StatelessWidget {
  const MaxContentWidth({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final gutter = math
          .max(0, (constraints.maxWidth - AppBreakpoints.contentMaxWidth) / 2)
          .toDouble();
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter),
        child: child,
      );
    },
  );
}
