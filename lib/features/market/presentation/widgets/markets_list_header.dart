import 'package:flutter/material.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/glossary_entry.dart';
import 'package:tickora/core/strings/market_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/info_button.dart';

/// Column labels above the Markets rows. The ⓘ help lives here, once,
/// rather than inside every ticking row.
class MarketsListHeader extends StatelessWidget {
  const MarketsListHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: context.tradingTheme.muted);
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.md),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(MarketStrings.columnStock, style: style),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _LabelWithHelp(
                label: MarketStrings.columnPrice,
                entry: Glossary.ltp,
                style: style,
              ),
              _LabelWithHelp(
                label: MarketStrings.columnChange,
                entry: Glossary.change,
                style: style,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LabelWithHelp extends StatelessWidget {
  const _LabelWithHelp({
    required this.label,
    required this.entry,
    required this.style,
  });

  final String label;
  final GlossaryEntry entry;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: style),
      InfoButton(entry: entry),
    ],
  );
}
