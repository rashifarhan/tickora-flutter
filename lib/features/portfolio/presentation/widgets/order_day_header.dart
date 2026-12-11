import 'package:flutter/material.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/domain/entities/order_day.dart';
import 'package:tickora/features/portfolio/domain/entities/order_day_group.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_time_format.dart';

/// "Today", "Yesterday" or a date such as "07 Dec 2026" above one day's
/// orders. Marked as a heading for screen readers.
class OrderDayHeader extends StatelessWidget {
  const OrderDayHeader({required this.group, super.key});

  final OrderDayGroup group;

  static String labelOf(OrderDayGroup group) => switch (group.day) {
    OrderDay.today => PortfolioStrings.today,
    OrderDay.yesterday => PortfolioStrings.yesterday,
    OrderDay.earlier => formatOrderDay(group.date),
  };

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      labelOf(group),
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: context.tradingTheme.secondaryText),
    ),
  );
}
