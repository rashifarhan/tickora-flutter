/// Table and column names plus the DDL for every schema version.
///
/// Constraints here are the last line of defence behind the domain rules:
/// a bug elsewhere can never produce a negative balance, a zero-quantity
/// holding or a duplicate order.
abstract final class DbSchema {
  static const int version = 1;
  static const String fileName = 'tickora.db';

  static const String stockTable = 'stock';
  static const String watchlistTable = 'watchlist';
  static const String watchlistItemTable = 'watchlist_item';
  static const String holdingTable = 'holding';
  static const String tradeOrderTable = 'trade_order';
  static const String walletTable = 'wallet';

  static const String colSymbol = 'symbol';
  static const String colCompanyName = 'company_name';
  static const String colId = 'id';
  static const String colName = 'name';
  static const String colPosition = 'position';
  static const String colCreatedAt = 'created_at';
  static const String colWatchlistId = 'watchlist_id';
  static const String colQuantity = 'quantity';
  static const String colCostBasisPaise = 'cost_basis_paise';
  static const String colClientOrderId = 'client_order_id';
  static const String colSide = 'side';
  static const String colPricePaise = 'price_paise';
  static const String colValuePaise = 'value_paise';
  static const String colRealizedPnlPaise = 'realized_pnl_paise';
  static const String colExecutedAt = 'executed_at';
  static const String colBalancePaise = 'balance_paise';

  /// The wallet is a single row; this is its fixed primary key.
  static const int walletRowId = 1;

  static const List<String> createV1 = [
    '''
CREATE TABLE $stockTable (
  $colSymbol TEXT PRIMARY KEY NOT NULL,
  $colCompanyName TEXT NOT NULL
)''',
    '''
CREATE TABLE $watchlistTable (
  $colId TEXT PRIMARY KEY NOT NULL,
  $colName TEXT NOT NULL COLLATE NOCASE UNIQUE
    CHECK (length(trim($colName)) BETWEEN 1 AND 30),
  $colPosition INTEGER NOT NULL,
  $colCreatedAt INTEGER NOT NULL
)''',
    '''
CREATE TABLE $watchlistItemTable (
  $colWatchlistId TEXT NOT NULL
    REFERENCES $watchlistTable($colId) ON DELETE CASCADE,
  $colSymbol TEXT NOT NULL REFERENCES $stockTable($colSymbol),
  $colPosition INTEGER NOT NULL,
  PRIMARY KEY ($colWatchlistId, $colSymbol)
)''',
    '''
CREATE TABLE $holdingTable (
  $colSymbol TEXT PRIMARY KEY NOT NULL REFERENCES $stockTable($colSymbol),
  $colQuantity INTEGER NOT NULL CHECK ($colQuantity > 0),
  $colCostBasisPaise INTEGER NOT NULL CHECK ($colCostBasisPaise >= 0)
)''',
    '''
CREATE TABLE $tradeOrderTable (
  $colId TEXT PRIMARY KEY NOT NULL,
  $colClientOrderId TEXT NOT NULL UNIQUE,
  $colSymbol TEXT NOT NULL REFERENCES $stockTable($colSymbol),
  $colSide TEXT NOT NULL CHECK ($colSide IN ('BUY', 'SELL')),
  $colQuantity INTEGER NOT NULL CHECK ($colQuantity > 0),
  $colPricePaise INTEGER NOT NULL CHECK ($colPricePaise > 0),
  $colValuePaise INTEGER NOT NULL CHECK ($colValuePaise > 0),
  $colRealizedPnlPaise INTEGER,
  $colExecutedAt INTEGER NOT NULL
)''',
    '''
CREATE INDEX idx_trade_order_executed_at
  ON $tradeOrderTable ($colExecutedAt DESC)''',
    '''
CREATE TABLE $walletTable (
  $colId INTEGER PRIMARY KEY NOT NULL CHECK ($colId = $walletRowId),
  $colBalancePaise INTEGER NOT NULL CHECK ($colBalancePaise >= 0)
)''',
  ];
}
