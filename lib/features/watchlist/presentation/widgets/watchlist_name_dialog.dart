import 'package:flutter/material.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/features/watchlist/domain/watchlist_failure.dart';
import 'package:tickora/features/watchlist/domain/watchlist_name_rules.dart';
import 'package:tickora/features/watchlist/presentation/watchlist_failure_copy.dart';

/// Asks for a list name and validates it as the user types, with the same
/// rules the repository applies. Pops the trimmed name, or null on cancel.
class WatchlistNameDialog extends StatefulWidget {
  const WatchlistNameDialog({
    required this.title,
    required this.confirmLabel,
    required this.takenNames,
    this.initialName = '',
    super.key,
  });

  final String title;
  final String confirmLabel;

  /// Names of the other lists; a match ignoring case is rejected.
  final List<String> takenNames;
  final String initialName;

  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String confirmLabel,
    required List<String> takenNames,
    String initialName = '',
  }) => showDialog<String>(
    context: context,
    builder: (_) => WatchlistNameDialog(
      title: title,
      confirmLabel: confirmLabel,
      takenNames: takenNames,
      initialName: initialName,
    ),
  );

  @override
  State<WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<WatchlistNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  /// Errors appear once the user has typed or tried to save, not on open.
  bool _showErrors = false;

  Result<String> get _validation => WatchlistNameRules.validate(
    _controller.text,
    takenNames: widget.takenNames,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    switch (_validation) {
      case Ok(value: final name):
        Navigator.of(context).pop(name);
      case Err():
        setState(() => _showErrors = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = switch (_validation) {
      // The name rules only produce watchlist failures.
      Err(:final WatchlistFailure failure) when _showErrors =>
        WatchlistFailureCopy.message(failure),
      _ => null,
    };
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: WatchlistStrings.nameLabel,
          errorText: error,
          errorMaxLines: 4,
        ),
        onChanged: (_) => setState(() => _showErrors = true),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(WatchlistStrings.cancel),
        ),
        TextButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
