import 'package:flutter/material.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';

/// Confirms deleting a list. Pops true only when the user confirms.
class DeleteWatchlistDialog extends StatelessWidget {
  const DeleteWatchlistDialog({required this.listName, super.key});

  final String listName;

  static Future<bool> show(BuildContext context, String listName) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => DeleteWatchlistDialog(listName: listName),
      ) ??
      false;

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(WatchlistStrings.deleteTitle(listName)),
    content: const Text(WatchlistStrings.deleteMessage),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: const Text(WatchlistStrings.cancel),
      ),
      TextButton(
        style: TextButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.error,
        ),
        onPressed: () => Navigator.of(context).pop(true),
        child: const Text(WatchlistStrings.delete),
      ),
    ],
  );
}
