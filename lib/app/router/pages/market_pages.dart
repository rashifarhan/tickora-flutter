import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/app/di/injection.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/features/market/presentation/bloc/markets_cubit.dart';
import 'package:tickora/features/market/presentation/screens/markets_screen.dart';

// Route widgets for the market feature: wire blocs here, render the screen.

/// The Markets tab. The repository is provided too, so the diagnostics sheet
/// opened from this screen can build its own cubit while it is open.
Widget marketsPage() => RepositoryProvider<MarketRepository>.value(
  value: resolve<MarketRepository>(),
  child: BlocProvider(
    create: (context) => MarketsCubit(context.read<MarketRepository>())..load(),
    child: const MarketsScreen(),
  ),
);
