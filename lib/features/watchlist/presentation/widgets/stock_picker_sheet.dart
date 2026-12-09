import 'package:flutter/material.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/stock_info.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/max_content_width.dart';

/// Multi-select picker over the tradable stocks. Stocks already in the list
/// show checked and disabled. Pops the chosen symbols in catalog order, or
/// null when dismissed.
class StockPickerSheet extends StatefulWidget {
  const StockPickerSheet({required this.alreadyAdded, super.key});

  final Set<String> alreadyAdded;

  static Future<List<String>?> show(
    BuildContext context, {
    required Set<String> alreadyAdded,
  }) => showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => StockPickerSheet(alreadyAdded: alreadyAdded),
  );

  @override
  State<StockPickerSheet> createState() => _StockPickerSheetState();
}

class _StockPickerSheetState extends State<StockPickerSheet> {
  final Set<String> _selected = {};

  void _toggle(String symbol, {required bool selected}) => setState(
    () => selected ? _selected.add(symbol) : _selected.remove(symbol),
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final chosen = [
      for (final stock in StockCatalog.all)
        if (_selected.contains(stock.symbol)) stock.symbol,
    ];
    return MaxContentWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Text(
              WatchlistStrings.pickerTitle,
              style: textTheme.headlineSmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xxs,
              AppSpacing.xl,
              AppSpacing.xs,
            ),
            child: Text(
              WatchlistStrings.pickerHint,
              style: textTheme.bodyMedium?.copyWith(
                color: context.tradingTheme.muted,
              ),
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final stock in StockCatalog.all)
                  _StockOption(
                    stock: stock,
                    added: widget.alreadyAdded.contains(stock.symbol),
                    selected: _selected.contains(stock.symbol),
                    onChanged: (selected) =>
                        _toggle(stock.symbol, selected: selected),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: FilledButton(
              onPressed: chosen.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(chosen),
              child: Text(
                WatchlistStrings.addSelected(chosen.length),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StockOption extends StatelessWidget {
  const _StockOption({
    required this.stock,
    required this.added,
    required this.selected,
    required this.onChanged,
  });

  final StockInfo stock;
  final bool added;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    value: added || selected,
    onChanged: added ? null : (value) => onChanged(value ?? false),
    controlAffinity: ListTileControlAffinity.leading,
    title: Text(stock.symbol),
    subtitle: Text(
      added
          ? WatchlistStrings.alreadyAdded(stock.companyName)
          : stock.companyName,
    ),
  );
}
