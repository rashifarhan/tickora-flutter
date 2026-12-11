/// Copy for the watchlist feature.
///
/// Shared copy stays in `AppStrings`.
abstract final class WatchlistStrings {
  // Lists and editing
  static const String newList = 'New list';
  static const String addStocks = 'Add stocks';
  static const String edit = 'Edit';
  static const String done = 'Done';
  static const String editHint = 'Remove, reorder or rename this list';
  static const String doneHint = 'Stop editing this list';
  static const String renameList = 'Rename list';
  static const String deleteList = 'Delete list';
  static const String listsLabel = 'Your watchlists';

  // Column header
  static const String columnStock = 'Stock';
  static const String columnPrice = 'Price';
  static const String columnChange = 'Change';

  // Rows
  static String removeStock(String symbol) => 'Remove $symbol from this list';
  static String reorderStock(String symbol) => 'Drag to reorder $symbol';
  static const String moveUp = 'Move up';
  static const String moveDown = 'Move down';

  // Name dialog
  static const String createTitle = 'New watchlist';
  static const String renameTitle = 'Rename watchlist';
  static const String nameLabel = 'List name';
  static const String cancel = 'Cancel';
  static const String create = 'Create';
  static const String save = 'Save';

  // Delete dialog
  static String deleteTitle(String name) => 'Delete “$name”?';
  static const String deleteMessage =
      'The list and the stocks in it are removed. Your holdings, orders and '
      'virtual funds are not affected.';
  static const String delete = 'Delete';

  // Stock picker
  static const String pickerTitle = 'Add stocks';
  static const String pickerHint = 'Adding a stock does not buy it.';
  static String alreadyAdded(String companyName) =>
      '$companyName · Already in this list';
  static String addSelected(int count) => switch (count) {
    0 => 'Select stocks to add',
    1 => 'Add 1 stock',
    _ => 'Add $count stocks',
  };

  // Notices
  static String removed(String symbol, String listName) =>
      'Removed $symbol from $listName';
  static const String undo = 'Undo';

  // Empty states
  static const String noListsTitle = 'No watchlists yet';
  static const String noListsMessage =
      'A watchlist is a list of stocks you follow. Adding a stock does not '
      'buy it.';
  static const String createFirstList = 'Create a watchlist';
  static const String emptyListTitle = 'This list is empty';
  static const String emptyListMessage =
      'Add a stock to track its simulated price. Adding a stock does not '
      'buy it.';

  // Errors
  static const String loadFailedTitle = 'Watchlists could not be loaded';
  static const String nameEmpty = 'Enter a name for the list.';
  static String nameTooLong(int maxLength) =>
      'Use $maxLength characters or fewer.';
  static String nameTaken(String name) =>
      'You already have a list called “$name”. Choose another name.';
  static const String listNotFound =
      'This list no longer exists. Your lists have been refreshed.';
  static String unknownStock(String symbol) =>
      '$symbol is not available in this simulated market.';
  static const String outOfDate =
      'This list changed while you were editing it. Try again.';
  static const String storageFailed =
      'Your change could not be saved, so nothing was changed. Try again.';
}
