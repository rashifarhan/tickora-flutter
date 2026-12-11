import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/app/di/injection.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:tickora/features/watchlist/presentation/screens/watchlist_screen.dart';

// Route widgets for the watchlist feature: wire blocs here, render the screen.

/// The Watchlist tab. The tab branch stays alive, so the bloc, the active
/// list and the scroll position survive switching tabs.
Widget watchlistPage() => BlocProvider(
  create: (_) =>
      WatchlistBloc(repository: resolve(), activeStore: resolve())
        ..add(const WatchlistStarted()),
  child: const WatchlistScreen(),
);
