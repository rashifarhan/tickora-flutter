import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// A label and its value on one line, or the value under the label when
/// both do not fit (narrow window, large text).
class DiagnosticsMetricRow extends StatelessWidget {
  const DiagnosticsMetricRow({
    required this.label,
    required this.value,
    super.key,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        children: [
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: context.tradingTheme.secondaryText,
            ),
          ),
          Text(value, style: textTheme.titleSmall),
        ],
      ),
    );
  }
}
