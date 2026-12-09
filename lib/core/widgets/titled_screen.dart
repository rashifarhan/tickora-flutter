import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/widgets/max_content_width.dart';
import 'package:tickora/core/widgets/simulated_badge.dart';

/// Standard screen frame: Fraunces title on the left, a simulated badge on
/// the right, and the screen body below, capped to a readable width.
///
/// When the title and badge do not fit on one line (narrow phone, large
/// text), the badge reflows onto its own line under the title, and the bar
/// grows to fit the scaled title instead of shrinking it.
class TitledScreen extends StatelessWidget {
  const TitledScreen({
    required this.title,
    required this.badgeLabel,
    required this.body,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String badgeLabel;
  final Widget body;

  /// Icon buttons at the end of the bar, after the badge. Each takes one
  /// minimum touch target of width.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final header = _HeaderLayout.measure(
        context,
        title: title,
        badgeLabel: badgeLabel,
        width: constraints.maxWidth,
        actionCount: actions.length,
      );
      final badge = SimulatedBadge(label: badgeLabel);

      return Scaffold(
        appBar: AppBar(
          toolbarHeight: header.toolbarHeight,
          title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
          actions: [
            if (header.badgeInline)
              Padding(
                padding: EdgeInsets.only(
                  right: actions.isEmpty ? AppSpacing.md : AppSpacing.xxs,
                ),
                child: Center(child: badge),
              ),
            ...actions,
            if (actions.isNotEmpty) const SizedBox(width: AppSpacing.xxs),
          ],
          bottom: header.badgeInline
              ? null
              : PreferredSize(
                  preferredSize: Size.fromHeight(header.badgeRowHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.xs,
                    ),
                    child: Align(alignment: Alignment.centerLeft, child: badge),
                  ),
                ),
        ),
        body: SafeArea(top: false, child: MaxContentWidth(child: body)),
      );
    },
  );
}

/// Measures the scaled title and badge to decide how the header lays out.
final class _HeaderLayout {
  const _HeaderLayout({
    required this.toolbarHeight,
    required this.badgeInline,
    required this.badgeRowHeight,
  });

  factory _HeaderLayout.measure(
    BuildContext context, {
    required String title,
    required String badgeLabel,
    required double width,
    required int actionCount,
  }) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final leading = (ModalRoute.of(context)?.canPop ?? false)
        ? kToolbarHeight
        : 0.0;
    final trailing = actionCount * kMinInteractiveDimension;
    // NavigationToolbar keeps a gap on each side of the title.
    final available = math.max(
      0,
      width - leading - trailing - 2 * AppSpacing.md,
    );

    TextPainter measure(String text, TextStyle? style, {int? maxLines}) =>
        TextPainter(
          text: TextSpan(text: text, style: style),
          textScaler: scaler,
          textDirection: direction,
          maxLines: maxLines,
        )..layout(maxWidth: available.toDouble());

    final titleStyle =
        theme.appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge;
    final titleOneLine = measure(title, titleStyle, maxLines: 1);
    final titleWrapped = measure(title, titleStyle, maxLines: 2);
    final badgeText = measure(badgeLabel, theme.textTheme.labelSmall);

    final badgeInline =
        !titleOneLine.didExceedMaxLines &&
        titleOneLine.width +
                AppSpacing.md +
                badgeText.width +
                SimulatedBadge.chromeWidth <=
            available;
    final titleHeight = badgeInline ? titleOneLine.height : titleWrapped.height;
    final layout = _HeaderLayout(
      toolbarHeight: math.max(kToolbarHeight, titleHeight + 2 * AppSpacing.xs),
      badgeInline: badgeInline,
      badgeRowHeight:
          badgeText.height + SimulatedBadge.chromeHeight + AppSpacing.xs,
    );

    titleOneLine.dispose();
    titleWrapped.dispose();
    badgeText.dispose();
    return layout;
  }

  final double toolbarHeight;
  final bool badgeInline;
  final double badgeRowHeight;
}
