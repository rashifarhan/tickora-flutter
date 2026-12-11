import 'dart:async';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/database/app_database.dart';
import 'package:tickora/core/database/db_schema.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/trading/data/datasources/async_mutex.dart';
import 'package:tickora/features/trading/data/datasources/ledger_dao.dart';
import 'package:tickora/features/trading/domain/entities/order_request.dart';
import 'package:tickora/features/trading/domain/entities/rejected_order.dart';
import 'package:tickora/features/trading/domain/entities/rejection_reason.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';
import 'package:tickora/features/trading/domain/repositories/trading_repository.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';
import 'package:tickora/features/trading/domain/usecases/order_rules.dart';

/// The single SQLite ledger behind wallet, holdings, order history and order
/// execution.
///
/// One instance serves all four interfaces, so a committed order is the only
/// thing that ever changes what they report, and every watcher hears about
/// it after the commit, never before.
final class SqliteLedger
    implements
        TradingRepository,
        WalletRepository,
        HoldingsRepository,
        OrderHistoryRepository {
  SqliteLedger({
    required AppDatabase database,
    required this._market,
    required this._clock,
    required this._newId,
  }) : _db = database.db;

  final Database _db;
  final MarketRepository _market;
  final Clock _clock;
  final String Function() _newId;

  final LedgerDao _dao = const LedgerDao();
  final AsyncMutex _orderLock = AsyncMutex();
  final StreamController<void> _commits = StreamController<void>.broadcast();

  static const String _clientOrderIdColumn =
      '${DbSchema.tradeOrderTable}.${DbSchema.colClientOrderId}';

  @override
  Future<Result<TradeOrder>> placeOrder(OrderRequest request) {
    // The execution price is read synchronously, before any await, so a tick
    // that lands while this order waits for the lock cannot change it.
    final snapshot = _market.snapshot;
    final quote = snapshot.quoteOf(request.symbol);
    if (quote == null) {
      return Future.value(Err(UnknownSymbol(request.symbol)));
    }
    final executedAt = _clock.now().toUtc();
    if (!snapshot.isLive) {
      return _orderLock.run(
        () => _recordOnly(request, const MarketWasPaused(), executedAt),
      );
    }

    final price = quote.ltp;
    return _orderLock.run(() => _execute(request, price, executedAt));
  }

  /// Records a rejection decided before any ledger read (a paused market).
  Future<Result<TradeOrder>> _recordOnly(
    OrderRequest request,
    RejectionReason reason,
    DateTime rejectedAt,
  ) async {
    try {
      final rejected = _rejection(request, null, reason, rejectedAt);
      await _db.transaction((txn) => _dao.insertRejected(txn, rejected));
      _publishCommit();
      return Err(OrderRejected(rejected));
    } on Object catch (error, stackTrace) {
      return _notSaved(error, stackTrace);
    }
  }

  RejectedOrder _rejection(
    OrderRequest request,
    Money? price,
    RejectionReason reason,
    DateTime rejectedAt,
  ) => RejectedOrder(
    id: _newId(),
    clientOrderId: request.clientOrderId,
    symbol: request.symbol,
    side: request.side,
    quantity: request.quantity,
    price: price,
    reason: reason,
    rejectedAt: rejectedAt,
  );

  /// The rules failures worth recording; guards and storage errors are not.
  static RejectionReason? _recordableReason(Failure failure) =>
      switch (failure) {
        InsufficientFunds(:final required, :final available) => NotEnoughFunds(
          required: required,
          available: available,
        ),
        InsufficientShares(:final held) => NotEnoughShares(held: held),
        _ => null,
      };

  Future<Result<TradeOrder>> _execute(
    OrderRequest request,
    Money price,
    DateTime executedAt,
  ) async {
    try {
      final result = await _db.transaction(
        (txn) => _executeIn(txn, request, price, executedAt),
      );
      // A plain rejection wrote nothing; an execution or a recorded
      // rejection changed what watchers report.
      if (result case Ok() || Err(failure: OrderRejected())) _publishCommit();
      return result;
    } on DatabaseException catch (error, stackTrace) {
      // The pre-check inside the transaction normally catches this; the
      // UNIQUE constraint is the last line of defence.
      if (error.isUniqueConstraintError(_clientOrderIdColumn)) {
        return Err(DuplicateOrder(request.clientOrderId));
      }
      return _notSaved(error, stackTrace);
    } on Object catch (error, stackTrace) {
      return _notSaved(error, stackTrace);
    }
  }

  /// Runs inside the transaction. A rules rejection writes only its
  /// `rejected_order` row; other rejections write nothing. Any exception
  /// rolls everything back.
  Future<Result<TradeOrder>> _executeIn(
    Transaction txn,
    OrderRequest request,
    Money price,
    DateTime executedAt,
  ) async {
    if (await _dao.orderExists(txn, request.clientOrderId)) {
      return Err(DuplicateOrder(request.clientOrderId));
    }
    final balance = await _dao.readBalance(txn);
    final holding = await _dao.readHolding(txn, request.symbol);

    final outcome = OrderRules.apply(
      side: request.side,
      quantity: request.quantity,
      price: price,
      balance: balance,
      heldQuantity: holding?.quantity ?? 0,
      heldCostBasis: holding?.costBasis ?? const Money.zero(),
      maxQuantity: kMaxOrderQuantity,
    );
    switch (outcome) {
      case Err(:final failure):
        final reason = _recordableReason(failure);
        if (reason == null) return Err(failure);
        final rejected = _rejection(request, price, reason, executedAt);
        await _dao.insertRejected(txn, rejected);
        return Err(OrderRejected(rejected));
      case Ok(value: final change):
        final order = TradeOrder(
          id: _newId(),
          clientOrderId: request.clientOrderId,
          symbol: request.symbol,
          side: request.side,
          quantity: request.quantity,
          price: price,
          value: change.value,
          realizedPnl: change.realizedPnl,
          executedAt: executedAt,
        );
        await _dao.writeBalance(txn, change.balanceAfter);
        await _dao.writeHolding(
          txn,
          symbol: request.symbol,
          existed: holding != null,
          quantity: change.quantityAfter,
          costBasis: change.costBasisAfter,
        );
        await _dao.insertOrder(txn, order);
        return Ok(order);
    }
  }

  Result<TradeOrder> _notSaved(Object error, StackTrace stackTrace) {
    // The cause only; balances and order payloads are never logged.
    AppLogger.error(
      'Order not saved; transaction rolled back',
      error,
      stackTrace,
    );
    return Err(OrderNotSaved(error));
  }

  void _publishCommit() {
    if (!_commits.isClosed) _commits.add(null);
  }

  @override
  Stream<Result<Money>> watchBalance() =>
      _watch(() => _read(() => _dao.readBalance(_db)));

  @override
  Stream<Result<List<Holding>>> watchHoldings() =>
      _watch(() => _read(() => _dao.readHoldings(_db)));

  @override
  Stream<Result<List<TradeOrder>>> watchOrders() =>
      _watch(() => _read(() => _dao.readOrders(_db)));

  @override
  Future<Result<TradeOrder>> orderById(String id) async {
    final result = await _read(() => _dao.readOrder(_db, id));
    return switch (result) {
      Ok(value: final TradeOrder order) => Ok(order),
      Ok() => Err(NotFoundFailure(id)),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Stream<Result<List<OrderHistoryEntry>>> watchHistory() =>
      _watch(() => _read(_readHistory));

  @override
  Future<Result<OrderHistoryEntry>> entryById(String id) async {
    final result = await _read(() async {
      final order = await _dao.readOrder(_db, id);
      if (order != null) return ExecutedEntry(order);
      final rejected = await _dao.readRejectedOrder(_db, id);
      return rejected == null ? null : RejectedEntry(rejected);
    });
    return switch (result) {
      Ok(value: final OrderHistoryEntry entry) => Ok(entry),
      Ok() => Err(NotFoundFailure(id)),
      Err(:final failure) => Err(failure),
    };
  }

  /// Both tables, each already newest first, merged newest first. On the
  /// same instant the executed order is listed first.
  Future<List<OrderHistoryEntry>> _readHistory() async {
    final executed = await _dao.readOrders(_db);
    final rejected = await _dao.readRejected(_db);
    final entries = <OrderHistoryEntry>[];
    var e = 0;
    var r = 0;
    while (e < executed.length || r < rejected.length) {
      final takeExecuted =
          r == rejected.length ||
          (e < executed.length &&
              !executed[e].executedAt.isBefore(rejected[r].rejectedAt));
      entries.add(
        takeExecuted
            ? ExecutedEntry(executed[e++])
            : RejectedEntry(rejected[r++]),
      );
    }
    return List.unmodifiable(entries);
  }

  /// Emits a fresh read on listen and after every commit.
  ///
  /// It subscribes to commits before the first read, so a commit that lands
  /// in between is never missed, and it chains the reads so values arrive in
  /// commit order.
  Stream<Result<T>> _watch<T>(Future<Result<T>> Function() read) =>
      Stream<Result<T>>.multi((controller) {
        var cancelled = false;
        var pending = Future<void>.value();
        void refresh() {
          pending = pending.then((_) async {
            final result = await read();
            if (!cancelled) controller.add(result);
          });
        }

        final subscription = _commits.stream.listen((_) => refresh());
        controller.onCancel = () {
          cancelled = true;
          return subscription.cancel();
        };
        refresh();
      });

  Future<Result<T>> _read<T>(Future<T> Function() query) async {
    try {
      return Ok(await query());
    } on Object catch (error, stackTrace) {
      AppLogger.error('Ledger read failed', error, stackTrace);
      return Err(StorageFailure(error));
    }
  }

  /// Stops notifying watchers. The database itself belongs to its owner.
  Future<void> dispose() => _commits.close();
}
