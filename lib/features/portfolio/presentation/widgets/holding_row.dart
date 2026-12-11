import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/features/portfolio/domain/entities/holding_valuation.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_state.dart';
import 'package:tickora/features/portfolio/presentation/widgets/holding_row_content.dart';

/// One holding in its own card. Selects only its own valuation, so a tick on
/// another stock (or a change to the totals) does not rebuild it. Tapping
/// opens the ticket on the Sell side.
class HoldingRow extends StatelessWidget {
  const HoldingRow({required this.symbol, super.key});

  final String symbol;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.push(AppRoutes.tradeFor(symbol, sell: true)),
      child: BlocSelector<HoldingsCubit, HoldingsState, HoldingValuation?>(
        selector: (state) => switch (state) {
          HoldingsLoaded() => state.rowFor(symbol),
          HoldingsLoading() || HoldingsEmpty() || HoldingsFailed() => null,
        },
        // Null only for the frame in which a sold-out row leaves the list.
        builder: (context, holding) => holding == null
            ? const SizedBox.shrink()
            : HoldingRowContent(holding: holding),
      ),
    ),
  );
}
