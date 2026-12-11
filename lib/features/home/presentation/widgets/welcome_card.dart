import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/home/presentation/bloc/home_guidance_cubit.dart';

/// Beginner guidance: what this app is, in plain words, on a soft accent
/// card with a book icon. The message runs the full card width under the
/// title, so large text reflows instead of squeezing beside the icon.
/// Dismissible, and the dismissal is remembered. It explains the simulation
/// only; it never encourages trading and never changes a figure.
class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trading = context.tradingTheme;
    return Card(
      color: trading.accentTint,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.card),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.menu_book_outlined, color: trading.accent),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      HomeStrings.welcomeTitle,
                      style: textTheme.titleMedium,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              HomeStrings.welcomeMessage(MoneyFormat.rupees(kStartingWallet)),
              style: textTheme.bodyMedium?.copyWith(
                color: trading.secondaryText,
              ),
            ),
            const _DismissButton(),
          ],
        ),
      ),
    );
  }
}

class _DismissButton extends StatelessWidget {
  const _DismissButton();

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Tooltip(
      message: HomeStrings.welcomeDismissHint,
      child: TextButton(
        onPressed: () => context.read<HomeGuidanceCubit>().welcomeDismissed(),
        child: const Text(HomeStrings.welcomeDismiss),
      ),
    ),
  );
}
