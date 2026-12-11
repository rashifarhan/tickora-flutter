import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/features/home/presentation/widgets/prices_paused_note.dart';

/// [PricesPausedNote] while the single feed is paused, nothing while it is
/// live. Selects only the feed status, so ticks never rebuild it, and it
/// disappears by itself when the feed resumes.
class FeedPausedNote extends StatelessWidget {
  const FeedPausedNote({this.padding = EdgeInsets.zero, super.key});

  /// Space around the note when it shows.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<MarketCubit, MarketSnapshot, FeedStatus>(
        selector: (snapshot) => snapshot.status,
        builder: (context, status) => switch (status) {
          FeedStatus.live => const SizedBox.shrink(),
          FeedStatus.paused => Padding(
            padding: padding,
            child: const PricesPausedNote(),
          ),
        },
      );

  /// The padding sections use above their rows.
  static const EdgeInsets sectionPadding = EdgeInsets.fromLTRB(
    AppSpacing.md,
    AppSpacing.sm,
    AppSpacing.md,
    0,
  );
}
