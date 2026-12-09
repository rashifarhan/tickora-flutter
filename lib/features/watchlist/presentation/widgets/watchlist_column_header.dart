import 'package:flutter/material.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_columns.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_row.dart';

/// "Stock · Price · Change" above the rows, laid out by the same
/// [WatchlistColumns] and edge widths as the rows, so each label sits over
/// its column in every mode.
class WatchlistColumnHeader extends StatelessWidget {
  const WatchlistColumnHeader({required this.isEditing, super.key});

  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: context.tradingTheme.muted);
    final edge = SizedBox(width: WatchlistRow.edgeWidth(isEditing: isEditing));
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          edge,
          Expanded(
            child: WatchlistColumns(
              stock: Text(WatchlistStrings.columnStock, style: style),
              price: Padding(
                // Matches the price cell's flash padding.
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: Text(WatchlistStrings.columnPrice, style: style),
              ),
              change: Text(WatchlistStrings.columnChange, style: style),
            ),
          ),
          edge,
        ],
      ),
    );
  }
}
