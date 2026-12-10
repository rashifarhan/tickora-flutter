import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/glossary_entry.dart';
import 'package:tickora/core/strings/settings_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/widgets/header_actions_scope.dart';
import 'package:tickora/core/widgets/key_terms_sheet.dart';
import 'package:tickora/core/widgets/max_content_width.dart';
import 'package:tickora/core/widgets/simulated_label.dart';

/// Standard screen frame: a Fraunces title with a "● Simulated market" pill
/// under it, header icons on the right, and the body capped to a readable
/// width.
///
/// The icons are the screen's own [actions], then help (the screen's key
/// [terms], when it has any), then
/// Settings when a [HeaderActionsScope] provides it (the tab screens). The
/// title wraps to two lines and the bar grows with the text scale instead of
/// shrinking the text.
class TitledScreen extends StatelessWidget {
  const TitledScreen({
    required this.title,
    required this.simulatedLabel,
    required this.body,
    this.actions = const [],
    this.terms = const [],
    super.key,
  });

  final String title;

  /// Shown under the title, e.g. "Simulated market" or "Virtual funds".
  final String simulatedLabel;
  final Widget body;

  /// Screen-specific icon buttons, placed before help and settings.
  final List<Widget> actions;

  /// The terms this screen shows, explained behind the ? button; no button
  /// when empty.
  final List<GlossaryEntry> terms;

  @override
  Widget build(BuildContext context) {
    final scope = HeaderActionsScope.maybeOf(context);
    final allActions = [
      ...actions,
      if (terms.isNotEmpty)
        IconButton(
          onPressed: () => KeyTermsSheet.show(context, terms),
          icon: const Icon(Icons.help_outline),
          tooltip: AppStrings.openHelp,
        ),
      if (scope != null)
        IconButton(
          onPressed: scope.onOpenSettings,
          icon: const Icon(Icons.settings_outlined),
          tooltip: SettingsStrings.openSettings,
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final toolbarHeight = _measureToolbarHeight(
          context,
          title: title,
          label: simulatedLabel,
          width: constraints.maxWidth,
          actionCount: allActions.length,
        );
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: toolbarHeight,
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: AppSpacing.xs),
                SimulatedLabel(label: simulatedLabel),
              ],
            ),
            actions: [
              ...allActions,
              SizedBox(
                width: allActions.isEmpty ? AppSpacing.md : AppSpacing.xxs,
              ),
            ],
          ),
          body: SafeArea(top: false, child: MaxContentWidth(child: body)),
        );
      },
    );
  }
}

/// Height that fits the scaled title (up to two lines) and the label pill.
double _measureToolbarHeight(
  BuildContext context, {
  required String title,
  required String label,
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
  final available = math.max(0, width - leading - trailing - 2 * AppSpacing.md);

  TextPainter measure(String text, TextStyle? style, int maxLines) =>
      TextPainter(
        text: TextSpan(text: text, style: style),
        textScaler: scaler,
        textDirection: direction,
        maxLines: maxLines,
      )..layout(maxWidth: available.toDouble());

  final titlePainter = measure(
    title,
    theme.appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge,
    2,
  );
  final labelPainter = measure(label, SimulatedLabel.labelStyle(context), 1);
  final content =
      titlePainter.height +
      AppSpacing.xs +
      labelPainter.height +
      2 * SimulatedLabel.verticalPadding;
  titlePainter.dispose();
  labelPainter.dispose();
  return math.max(kToolbarHeight, content + 2 * AppSpacing.sm);
}
