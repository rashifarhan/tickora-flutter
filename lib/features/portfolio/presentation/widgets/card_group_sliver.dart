import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// A lazily built list of rows inside one rounded card, separated by row
/// dividers.
class CardGroupSliver extends StatelessWidget {
  const CardGroupSliver({
    required this.itemCount,
    required this.itemBuilder,
    super.key,
  });

  final int itemCount;
  final NullableIndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedSliver(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: AppRadii.card,
        border: Border.all(color: colors.outlineVariant),
      ),
      sliver: SliverList.separated(
        itemCount: itemCount,
        itemBuilder: itemBuilder,
        separatorBuilder: (context, index) => Divider(
          color: context.tradingTheme.rowDivider,
          indent: AppSpacing.md,
          endIndent: AppSpacing.md,
        ),
      ),
    );
  }
}
