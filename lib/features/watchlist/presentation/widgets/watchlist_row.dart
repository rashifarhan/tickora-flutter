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

/// One stock in a list: − to remove, symbol and company, live price and
/// change, ≡ to drag. Tap opens the order ticket.
///
/// Built only when the list itself changes. Prices tick inside
/// [LivePriceText] / [LiveChangeText], which select this symbol's quote, so
/// a tick never rebuilds the row or its neighbours.
class WatchlistRow extends StatelessWidget {
  const WatchlistRow({
    required this.watchlistId,
    required this.symbol,
    required this.index,
    required this.count,
    super.key,
  });

  final String watchlistId;
  final String symbol;
  final int index;
  final int count;

  bool get _isFirst => index == 0;
  bool get _isLast => index == count - 1;

  void _move(BuildContext context, int to) => context.read<WatchlistBloc>().add(
    WatchlistReordered(watchlistId, from: index, to: to),
  );

  @override
  Widget build(BuildContext context) {
    const radius = Radius.circular(AppRadii.cardValue);
    return Semantics(
      // Dragging is not available to screen readers; these actions are.
      customSemanticsActions: {
        if (!_isFirst)
          const CustomSemanticsAction(label: WatchlistStrings.moveUp): () =>
              _move(context, index - 1),
        if (!_isLast)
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
          onTap: () => context.push(AppRoutes.tradeFor(symbol)),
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
                _RemoveButton(watchlistId: watchlistId, symbol: symbol),
                Expanded(child: _RowBody(symbol: symbol)),
                _DragHandle(index: index, symbol: symbol),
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
  Widget build(BuildContext context) => IconButton(
    onPressed: () => context.read<WatchlistBloc>().add(
      WatchlistStockRemoved(watchlistId, symbol),
    ),
    icon: const Icon(Icons.remove_circle_outline),
    color: Theme.of(context).colorScheme.error,
    tooltip: WatchlistStrings.removeStock(symbol),
  );
}

/// The ≡ handle. Dragging starts on touch-down here, so the rest of the row
/// stays free to tap and scroll.
class _DragHandle extends StatelessWidget {
  const _DragHandle({required this.index, required this.symbol});

  final int index;
  final String symbol;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: Semantics(
      label: WatchlistStrings.reorderStock(symbol),
      child: SizedBox.square(
        dimension: AppSpacing.minTouchTarget,
        child: Icon(Icons.drag_handle, color: context.tradingTheme.muted),
      ),
    ),
  );
}

/// Name and quote side by side when there is room, stacked otherwise (narrow
/// windows, large text), so nothing shrinks or clips.
class _RowBody extends StatelessWidget {
  const _RowBody({required this.symbol});

  final String symbol;

  /// Width (at 1× text) below which the quote moves under the name. Fits a
  /// long symbol plus a change like `▲ +₹38.39 (+1.00%)`.
  static const double _sideBySideMinWidth = 220;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sideBySide =
              constraints.maxWidth >= scaler.scale(_sideBySideMinWidth);
          if (!sideBySide) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StockName(symbol: symbol),
                const SizedBox(height: AppSpacing.xxs),
                _LiveQuote(symbol: symbol, alignEnd: false),
              ],
            );
          }
          return Row(
            children: [
              Expanded(flex: 2, child: _StockName(symbol: symbol)),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                flex: 3,
                child: _LiveQuote(symbol: symbol, alignEnd: true),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StockName extends StatelessWidget {
  const _StockName({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _LiveQuote extends StatelessWidget {
  const _LiveQuote({required this.symbol, required this.alignEnd});

  final String symbol;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        LivePriceText(symbol: symbol, style: textTheme.titleSmall),
        LiveChangeText(symbol: symbol, style: textTheme.bodySmall),
      ],
    );
  }
}
