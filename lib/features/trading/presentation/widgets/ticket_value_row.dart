import 'package:flutter/material.dart';
import 'package:tickora/core/strings/glossary_entry.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/info_button.dart';

/// A muted label on the left and its figure right-aligned.
///
/// When both do not fit on one line (narrow window or large text) the
/// figure drops under the label instead of shrinking or clipping.
class TicketValueRow extends StatelessWidget {
  const TicketValueRow({
    required this.label,
    required this.value,
    this.info,
    super.key,
  });

  final String label;
  final String value;

  /// Optional ⓘ explaining the label.
  final GlossaryEntry? info;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final info = this.info;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        // Full width, so spaceBetween pushes the value to the far edge.
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: textTheme.bodyMedium?.copyWith(
                        color: context.tradingTheme.secondaryText,
                      ),
                    ),
                  ),
                  if (info != null) InfoButton(entry: info),
                ],
              ),
              Text(value, style: textTheme.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}
