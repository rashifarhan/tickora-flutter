import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_result_mark.dart';
import 'package:tickora/features/portfolio/presentation/widgets/split_line.dart';

/// The top of an order result. Right after the order ([placed]) it shows
/// the mark and [title], centred, and is announced to screen readers; opened
/// later from the history it is a plain left-aligned [sentence].
class OrderResultHeadline extends StatelessWidget {
  const OrderResultHeadline({
    required this.placed,
    required this.executed,
    required this.title,
    required this.sentence,
    super.key,
  });

  final bool placed;
  final bool executed;
  final String title;
  final String sentence;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    if (!placed) {
      return Text(sentence, style: textTheme.titleLarge);
    }
    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          OrderResultMark(executed: executed, animate: true),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            sentence,
            style: textTheme.bodyLarge?.copyWith(
              color: context.tradingTheme.secondaryText,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// The money that moved, large, with what happened to it underneath.
class OrderResultAmount extends StatelessWidget {
  const OrderResultAmount({
    required this.amount,
    required this.caption,
    required this.centred,
    super.key,
  });

  final String amount;
  final String caption;
  final bool centred;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final align = centred ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: centred
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          amount,
          textAlign: align,
          style: textTheme.displaySmall?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          caption,
          textAlign: align,
          style: textTheme.bodySmall?.copyWith(
            color: context.tradingTheme.muted,
          ),
        ),
      ],
    );
  }
}

/// One white card holding the reference details of a result, one per line.
class OrderReceiptCard extends StatelessWidget {
  const OrderReceiptCard({required this.lines, super.key});

  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
      child: Column(
        children: [
          for (var i = 0; i < lines.length; i++) ...[
            if (i > 0)
              Divider(height: 1, color: context.tradingTheme.rowDivider),
            lines[i],
          ],
        ],
      ),
    ),
  );
}

/// A label on the left and its value on the right; the value moves under the
/// label when both do not fit.
class OrderReceiptLine extends StatelessWidget {
  const OrderReceiptLine({required this.label, required this.value, super.key});

  OrderReceiptLine.text({
    required String label,
    required String value,
    Key? key,
  }) : this(label: label, value: OrderReceiptValue(value), key: key);

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: SizedBox(
      width: double.infinity,
      child: SplitLine(
        start: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.tradingTheme.muted),
        ),
        end: value,
      ),
    ),
  );
}

/// A receipt value: medium weight, tabular digits.
class OrderReceiptValue extends StatelessWidget {
  const OrderReceiptValue(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.titleSmall
        ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
  );
}

/// "Simulated order · 10:51 am" under the card.
class OrderResultFootnote extends StatelessWidget {
  const OrderResultFootnote({
    required this.text,
    required this.centred,
    super.key,
  });

  final String text;
  final bool centred;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: centred ? TextAlign.center : TextAlign.start,
    style: Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: context.tradingTheme.muted),
  );
}
