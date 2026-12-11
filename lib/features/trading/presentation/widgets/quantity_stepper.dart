import 'package:flutter/material.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// "Number of shares": − | field | + in one rounded input, with Max beside.
///
/// It owns only its text controller. The buttons dispatch intents; the bloc
/// decides the new quantity and the field follows [text]. Validation
/// happens in the bloc and arrives here as [errorText].
class QuantityStepper extends StatefulWidget {
  const QuantityStepper({
    required this.text,
    required this.errorText,
    required this.enabled,
    required this.onChanged,
    required this.onDecrease,
    required this.onIncrease,
    required this.onMax,
    required this.maxHint,
    super.key,
  });

  /// The bloc's current input; the field shows it when it changes.
  final String text;

  /// Null when the input is valid.
  final String? errorText;
  final bool enabled;
  final ValueChanged<String> onChanged;

  /// Null disables − (at 1 share).
  final VoidCallback? onDecrease;

  /// Null disables + (at the most shares allowed).
  final VoidCallback? onIncrease;

  /// Null disables Max (nothing can be traded).
  final VoidCallback? onMax;

  /// What Max fills in, for screen readers and the tooltip.
  final String maxHint;

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(QuantityStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Typing round-trips through the bloc unchanged; only a stepper or Max
    // change differs, and then the cursor goes to the end of the new number.
    if (widget.text != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.text,
        selection: TextSelection.collapsed(offset: widget.text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Unscaled width a six-digit quantity and the Max pill need beside the
  /// − and + buttons. Below it (narrow window or large text) Max moves under
  /// the field so the number is never squeezed.
  static const double _fieldAndMaxWidth = 120;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    final field = _StepperField(
      controller: _controller,
      stepper: widget,
      enabled: enabled,
    );
    final max = _MaxButton(
      onPressed: enabled ? widget.onMax : null,
      hint: widget.maxHint,
    );
    final sideBySide =
        2 * kMinInteractiveDimension +
        AppSpacing.xs +
        MediaQuery.textScalerOf(context).scale(_fieldAndMaxWidth);

    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= sideBySide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: field),
                const SizedBox(width: AppSpacing.xs),
                max,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [field, max],
            ),
    );
  }
}

/// − | number | + as one rounded input; the error shows under it.
class _StepperField extends StatelessWidget {
  const _StepperField({
    required this.controller,
    required this.stepper,
    required this.enabled,
  });

  final TextEditingController controller;
  final QuantityStepper stepper;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Semantics(
    label: TradingStrings.numberOfShares,
    child: TextField(
      controller: controller,
      enabled: enabled,
      onChanged: stepper.onChanged,
      // No input formatter: a pasted "1.5" or "-2" stays visible with an
      // inline explanation instead of being silently altered.
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleLarge,
      decoration: InputDecoration(
        errorText: stepper.errorText,
        errorMaxLines: 6,
        prefixIcon: IconButton(
          onPressed: enabled ? stepper.onDecrease : null,
          icon: const Icon(Icons.remove),
          tooltip: TradingStrings.oneShareFewer,
        ),
        suffixIcon: IconButton(
          onPressed: enabled ? stepper.onIncrease : null,
          icon: const Icon(Icons.add),
          tooltip: TradingStrings.oneShareMore,
        ),
      ),
    ),
  );
}

/// A small tinted pill that fills in the most shares allowed.
class _MaxButton extends StatelessWidget {
  const _MaxButton({required this.onPressed, required this.hint});

  final VoidCallback? onPressed;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    return Padding(
      // Lines the pill up with the field, not with its error text below.
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: Tooltip(
        message: hint,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            backgroundColor: trading.accentTint,
            foregroundColor: trading.accent,
            disabledBackgroundColor: trading.segmentFill,
            disabledForegroundColor: trading.muted,
            minimumSize: const Size(
              AppSpacing.minTouchTarget,
              AppSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            shape: const RoundedRectangleBorder(borderRadius: AppRadii.pill),
          ),
          child: const Text(TradingStrings.max),
        ),
      ),
    );
  }
}
