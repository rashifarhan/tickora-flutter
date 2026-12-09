import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/market/widgets/live_change_text.dart';
import 'package:tickora/core/market/widgets/live_price_text.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_columns.dart';

/// One stock in a list: symbol and company, live price, change. Tap opens
/// the order ticket. While editing, a − removes the stock and a ≡ handle
/// drags it, and tapping no longer opens the ticket, so a missed drag never
/// navigates away.
///
/// Built only when the list or edit mode changes. Prices tick inside
/// [LivePriceText] / [LiveChangeText], which select this symbol's quote, so
/// a tick never rebuilds the row or its neighbours.
class WatchlistRow extends StatelessWidget {
  const WatchlistRow({
    required this.watchlistId,
    required this.symbol,
    required this.index,
    required this.count,
    required this.isEditing,
    super.key,
  });

  final String watchlistId;
  final String symbol;
  final int index;
  final int count;
  final bool isEditing;

  /// Width of the space before and after a row's text: the − and ≡ controls
  /// while editing, plain padding otherwise. The column header uses it too,
  /// so its labels sit over the columns.
  static double edgeWidth({required bool isEditing}) =>
      isEditing ? AppSpacing.minTouchTarget : AppSpacing.md;

  bool get _isFirst => index == 0;
  bool get _isLast => index == count - 1;

  void _move(BuildContext context, int to) => context.read<WatchlistBloc>().add(
    WatchlistReordered(watchlistId, from: index, to: to),
  );

  @override
  Widget build(BuildContext context) {
    const radius = Radius.circular(AppRadii.cardValue);
    final edge = SizedBox(width: edgeWidth(isEditing: isEditing));
    return Semantics(
      // Dragging is not available to screen readers; these actions are.
      customSemanticsActions: {
        if (isEditing && !_isFirst)
          const CustomSemanticsAction(label: WatchlistStrings.moveUp): () =>
              _move(context, index - 1),
        if (isEditing && !_isLast)
          const CustomSemanticsAction(label: WatchlistStrings.moveDown): () =>
              _move(context, index + 1),
      },
      child: Material(
        type: MaterialType.transparency,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: _isFirst ? radius : Radius.zero,
            bottom: _isLast ? radius : Radius.zero,
          ),
        ),
        child: InkWell(
          onTap: isEditing
              ? null
              : () => context.push(AppRoutes.tradeFor(symbol)),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: _isLast
                  ? null
                  : Border(
                      bottom: BorderSide(
                        color: context.tradingTheme.rowDivider,
                      ),
                    ),
            ),
            child: Row(
              children: [
                if (isEditing)
                  _RemoveButton(watchlistId: watchlistId, symbol: symbol)
                else
                  edge,
                Expanded(child: _RowBody(symbol: symbol)),
                if (isEditing)
                  _DragHandle(index: index, symbol: symbol)
                else
                  edge,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The − control: removes the stock at once; the screen then offers Undo.
class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.watchlistId, required this.symbol});

  final String watchlistId;
  final String symbol;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppSpacing.minTouchTarget,
    child: IconButton(
      onPressed: () => context.read<WatchlistBloc>().add(
        WatchlistStockRemoved(watchlistId, symbol),
      ),
      padding: EdgeInsets.zero,
      icon: const Icon(Icons.remove_circle),
      color: context.tradingTheme.loss,
      tooltip: WatchlistStrings.removeStock(symbol),
    ),
  );
}

/// The ≡ handle. Dragging starts on touch-down here, so the rest of the row
/// stays free to scroll.
class _DragHandle extends StatelessWidget {
  const _DragHandle({required this.index, required this.symbol});

  final int index;
  final String symbol;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: Semantics(
      container: true,
      label: WatchlistStrings.reorderStock(symbol),
      child: SizedBox.square(
        dimension: AppSpacing.minTouchTarget,
        child: Icon(Icons.drag_handle, color: context.tradingTheme.muted),
      ),
    ),
  );
}

class _RowBody extends StatelessWidget {
  const _RowBody({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: WatchlistColumns(
        stock: _StockName(symbol: symbol),
        price: LivePriceText(
          symbol: symbol,
          style: WatchlistColumns.priceStyle(textTheme),
        ),
        change: LiveChangeText(
          symbol: symbol,
          style: WatchlistColumns.changeStyle(textTheme),
        ),
      ),
    );
  }
}

/// Symbol first, the company name under it in muted text.
class _StockName extends StatelessWidget {
  const _StockName({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          symbol,
          style: textTheme.titleSmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          StockCatalog.bySymbol(symbol)?.companyName ?? symbol,
          style: textTheme.bodySmall?.copyWith(
            color: context.tradingTheme.muted,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
