/// Table and column names plus the DDL for every schema version.
///
/// Constraints here are the last line of defence behind the domain rules:
/// a bug elsewhere can never produce a negative balance, a zero-quantity
/// holding or a duplicate order.
///
/// Money and quantity columns also check `typeof(...) = 'integer'`. An
/// INTEGER column in SQLite still stores 1.5 as a REAL (and 'abc' as TEXT),
/// so without that check a fractional paisa or share could be persisted.
abstract final class DbSchema {
  static const int version = 2;
  static const String fileName = 'tickora.db';

  static const String stockTable = 'stock';
  static const String watchlistTable = 'watchlist';
  static const String watchlistItemTable = 'watchlist_item';
  static const String holdingTable = 'holding';
  static const String tradeOrderTable = 'trade_order';
  static const String walletTable = 'wallet';
  static const String rejectedOrderTable = 'rejected_order';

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
  static const String colReason = 'reason';
  static const String colRequiredPaise = 'required_paise';
  static const String colAvailablePaise = 'available_paise';
  static const String colHeldQuantity = 'held_quantity';
  static const String colRejectedAt = 'rejected_at';

  /// `reason` values; they match the CHECK constraint below.
  static const String reasonNotEnoughFunds = 'NOT_ENOUGH_FUNDS';
  static const String reasonNotEnoughShares = 'NOT_ENOUGH_SHARES';
  static const String reasonMarketPaused = 'MARKET_PAUSED';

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
  $colQuantity INTEGER NOT NULL
    CHECK (typeof($colQuantity) = 'integer' AND $colQuantity > 0),
  $colCostBasisPaise INTEGER NOT NULL
    CHECK (typeof($colCostBasisPaise) = 'integer' AND $colCostBasisPaise >= 0)
)''',
    '''
CREATE TABLE $tradeOrderTable (
  $colId TEXT PRIMARY KEY NOT NULL,
  $colClientOrderId TEXT NOT NULL UNIQUE,
  $colSymbol TEXT NOT NULL REFERENCES $stockTable($colSymbol),
  $colSide TEXT NOT NULL CHECK ($colSide IN ('BUY', 'SELL')),
  $colQuantity INTEGER NOT NULL
    CHECK (typeof($colQuantity) = 'integer' AND $colQuantity > 0),
  $colPricePaise INTEGER NOT NULL
    CHECK (typeof($colPricePaise) = 'integer' AND $colPricePaise > 0),
  $colValuePaise INTEGER NOT NULL
    CHECK (typeof($colValuePaise) = 'integer' AND $colValuePaise > 0),
  $colRealizedPnlPaise INTEGER
    CHECK ($colRealizedPnlPaise IS NULL
      OR typeof($colRealizedPnlPaise) = 'integer'),
  $colExecutedAt INTEGER NOT NULL
)''',
    '''
CREATE INDEX idx_trade_order_executed_at
  ON $tradeOrderTable ($colExecutedAt DESC)''',
    '''
CREATE TABLE $walletTable (
  $colId INTEGER PRIMARY KEY NOT NULL CHECK ($colId = $walletRowId),
  $colBalancePaise INTEGER NOT NULL
    CHECK (typeof($colBalancePaise) = 'integer' AND $colBalancePaise >= 0)
)''',
  ];

  /// Version 2: rejected attempts, kept apart from `trade_order` so the
  /// executed-order constraints, holdings and P&L never see them.
  /// `client_order_id` is not unique: the same ticket may be refused twice.
  static const List<String> createV2 = [
    '''
CREATE TABLE $rejectedOrderTable (
  $colId TEXT PRIMARY KEY NOT NULL,
  $colClientOrderId TEXT NOT NULL,
  $colSymbol TEXT NOT NULL REFERENCES $stockTable($colSymbol),
  $colSide TEXT NOT NULL CHECK ($colSide IN ('BUY', 'SELL')),
  $colQuantity INTEGER NOT NULL
    CHECK (typeof($colQuantity) = 'integer' AND $colQuantity > 0),
  $colPricePaise INTEGER
    CHECK ($colPricePaise IS NULL
      OR (typeof($colPricePaise) = 'integer' AND $colPricePaise > 0)),
  $colReason TEXT NOT NULL CHECK ($colReason IN
    ('$reasonNotEnoughFunds', '$reasonNotEnoughShares', '$reasonMarketPaused')),
  $colRequiredPaise INTEGER,
  $colAvailablePaise INTEGER,
  $colHeldQuantity INTEGER,
  $colRejectedAt INTEGER NOT NULL,
  CHECK ($colReason <> '$reasonNotEnoughFunds'
    OR (typeof($colRequiredPaise) = 'integer'
      AND typeof($colAvailablePaise) = 'integer')),
  CHECK ($colReason <> '$reasonNotEnoughShares'
    OR typeof($colHeldQuantity) = 'integer')
)''',
    '''
CREATE INDEX idx_rejected_order_rejected_at
  ON $rejectedOrderTable ($colRejectedAt DESC)''',
  ];
}
