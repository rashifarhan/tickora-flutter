import 'package:flutter_bloc/flutter_bloc.dart';

/// A bloc or cubit provided above the router, so every route shares it
/// (for example `MarketCubit`).
typedef AppProvider = BlocProvider<StateStreamableSource<Object?>>;
