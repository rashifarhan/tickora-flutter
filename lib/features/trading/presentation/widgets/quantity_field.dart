import 'package:flutter/material.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// The whole-share quantity input.
///
/// It owns only its text controller. Parsing and validation happen in the
/// bloc; this widget shows the resulting message under the field.
class QuantityField extends StatefulWidget {
  const QuantityField({
    required this.initialText,
    required this.helperText,
    required this.errorText,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  /// Used once, when the field is first built.
  final String initialText;
  final String helperText;

  /// Null when the input is valid.
  final String? errorText;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  State<QuantityField> createState() => _QuantityFieldState();
}

class _QuantityFieldState extends State<QuantityField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          enabled: widget.enabled,
          onChanged: widget.onChanged,
          // No input formatter: a pasted "1.5" or "-2" stays visible with an
          // inline explanation instead of being silently altered.
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          style: textTheme.titleLarge,
          decoration: InputDecoration(
            labelText: TradingStrings.quantityLabel,
            errorText: widget.errorText,
            errorMaxLines: 6,
          ),
        ),
        // Outside the decoration on purpose: InputDecoration hides helper
        // text while an error shows, and the limit matters most then.
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.xxs,
            AppSpacing.sm,
            0,
          ),
          child: Text(
            widget.helperText,
            style: textTheme.bodySmall?.copyWith(
              color: context.tradingTheme.secondaryText,
            ),
          ),
        ),
      ],
    );
  }
}
