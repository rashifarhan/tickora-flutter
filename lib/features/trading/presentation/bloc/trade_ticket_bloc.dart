import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/core/market/quote.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/trading/domain/entities/order_request.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/repositories/trading_repository.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';
import 'package:tickora/features/trading/presentation/bloc/ticket_evaluation.dart';
import 'package:tickora/features/trading/presentation/bloc/ticket_status.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_event.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_state.dart';

/// The buy/sell ticket for one symbol.
///
/// It keeps the latest inputs (quote, balance, holding, side, typed text)
/// and recomposes the whole state from them on every change, so validation
/// and the preview always reflect the current price. The price itself is
/// only ever read from [MarketRepository]; the ledger reads it again at
/// submission, which is the price that counts.
class TradeTicketBloc extends Bloc<TradeTicketEvent, TradeTicketState> {
  TradeTicketBloc({
    required String symbol,
    required OrderSide initialSide,
    required this._clientOrderId,
    required MarketRepository market,
    required this._trading,
    required WalletRepository wallet,
    required HoldingsRepository holdings,
  }) : _symbol = symbol,
       _side = initialSide,
       _quote = market.snapshot.quoteOf(symbol),
       _isLive = market.snapshot.isLive,
       super(
         market.snapshot.quoteOf(symbol) == null
             ? const TicketUnavailable(TicketProblem.unknownSymbol)
             : const TicketLoading(),
       ) {
    on<TicketQuoteUpdated>(_onQuoteUpdated);
    on<TicketBalanceUpdated>(_onBalanceUpdated);
    on<TicketHoldingsUpdated>(_onHoldingsUpdated);
    on<TicketSideChanged>(_onSideChanged);
    on<TicketQuantityChanged>(_onQuantityChanged);
    on<TicketQuantityIncreased>(
      (event, emit) => _setQuantity(emit, (e) => e.stepUp),
    );
    on<TicketQuantityDecreased>(
      (event, emit) => _setQuantity(emit, (e) => e.stepDown),
    );
    on<TicketMaxQuantityRequested>(
      (event, emit) =>
          _setQuantity(emit, (e) => e.maxForSide >= 1 ? e.maxForSide : null),
    );
    on<TicketSubmitted>(_onSubmitted, transformer: droppable());

    _subscriptions = [
      market.snapshots.listen(
        (snapshot) => add(
          TicketQuoteUpdated(
            quote: snapshot.quoteOf(symbol),
            isLive: snapshot.isLive,
          ),
        ),
      ),
      wallet.watchBalance().listen((r) => add(TicketBalanceUpdated(r))),
      holdings.watchHoldings().listen((r) => add(TicketHoldingsUpdated(r))),
    ];
  }

  /// Prefilled so the preview shows real numbers as soon as it opens.
  static const String initialQuantityInput = '1';

  final String _symbol;
  final String _clientOrderId;
  final TradingRepository _trading;
  List<StreamSubscription<Object?>> _subscriptions = const [];

  Quote? _quote;
  bool _isLive;
  Result<Money>? _balance;
  Result<Holding?>? _holding;
  OrderSide _side;
  String _input = initialQuantityInput;
  TicketStatus _status = const TicketEditing();
  bool _noticeVisible = false;
  bool _noticeSpent = false;

  void _onQuoteUpdated(
    TicketQuoteUpdated event,
    Emitter<TradeTicketState> emit,
  ) {
    if (event.quote == _quote && event.isLive == _isLive) return;
    final wasValid = _isValidNow();
    _quote = event.quote;
    _isLive = event.isLive;
    final isValid = _isValidNow();
    // Only a tick that flips the outcome is worth interrupting for, and only
    // once per ticket.
    if (!_noticeSpent &&
        wasValid != null &&
        isValid != null &&
        wasValid != isValid) {
      _noticeVisible = true;
      _noticeSpent = true;
    }
    emit(_compose());
  }

  void _onBalanceUpdated(
    TicketBalanceUpdated event,
    Emitter<TradeTicketState> emit,
  ) {
    _balance = event.balance;
    emit(_compose());
  }

  void _onHoldingsUpdated(
    TicketHoldingsUpdated event,
    Emitter<TradeTicketState> emit,
  ) {
    _holding = switch (event.holdings) {
      Ok(value: final holdings) => Ok(
        holdings.where((h) => h.symbol == _symbol).firstOrNull,
      ),
      Err(:final failure) => Err(failure),
    };
    emit(_compose());
  }

  void _onSideChanged(TicketSideChanged event, Emitter<TradeTicketState> emit) {
    _side = event.side;
    _userEdited();
    emit(_compose());
  }

  void _onQuantityChanged(
    TicketQuantityChanged event,
    Emitter<TradeTicketState> emit,
  ) {
    _input = event.input;
    _userEdited();
    emit(_compose());
  }

  /// Replaces the input with the quantity [pick] chooses from the current
  /// evaluation; does nothing when it chooses none or while submitting.
  void _setQuantity(
    Emitter<TradeTicketState> emit,
    int? Function(TicketEvaluation evaluation) pick,
  ) {
    final current = state;
    if (current is! TicketReady || current.isSubmitting) return;
    final quantity = pick(current.evaluation);
    if (quantity == null) return;
    _input = '$quantity';
    _userEdited();
    emit(_compose());
  }

  Future<void> _onSubmitted(
    TicketSubmitted event,
    Emitter<TradeTicketState> emit,
  ) async {
    final current = state;
    if (current is! TicketReady || !current.canSubmit) return;
    final quantity = current.evaluation.quantity;
    if (quantity == null) return;

    _status = const TicketSubmitting();
    _noticeVisible = false;
    emit(_compose());

    final result = await _trading.placeOrder(
      OrderRequest(
        clientOrderId: _clientOrderId,
        symbol: _symbol,
        side: current.side,
        quantity: quantity,
      ),
    );
    if (emit.isDone) return;
    _status = switch (result) {
      Ok(value: final order) => TicketSucceeded(order.id),
      Err(:final failure) => TicketRejected(failure),
    };
    emit(_compose());
  }

  /// A new edit clears the previous rejection and the price notice.
  void _userEdited() {
    _noticeVisible = false;
    if (_status is TicketRejected) _status = const TicketEditing();
  }

  /// Whether the current input is valid, or null until everything has
  /// loaded.
  bool? _isValidNow() => switch (_compose()) {
    TicketReady(:final evaluation) => evaluation.validation.isValid,
    _ => null,
  };

  TradeTicketState _compose() {
    final quote = _quote;
    if (quote == null) {
      return const TicketUnavailable(TicketProblem.unknownSymbol);
    }
    return switch ((_balance, _holding)) {
      (Ok(value: final balance), Ok(value: final holding)) => TicketReady(
        symbol: _symbol,
        side: _side,
        quantityInput: _input,
        quote: quote,
        isLive: _isLive,
        balance: balance,
        heldQuantity: holding?.quantity ?? 0,
        evaluation: TicketEvaluation.of(
          side: _side,
          input: _input,
          price: quote.ltp,
          balance: balance,
          heldQuantity: holding?.quantity ?? 0,
          heldCostBasis: holding?.costBasis ?? const Money.zero(),
          maxQuantity: kMaxOrderQuantity,
        ),
        showPriceChangedNotice: _noticeVisible,
        status: _status,
      ),
      (Err(), _) ||
      (_, Err()) => const TicketUnavailable(TicketProblem.ledgerUnavailable),
      _ => const TicketLoading(),
    };
  }

  @override
  Future<void> close() async {
    await Future.wait(_subscriptions.map((s) => s.cancel()));
    await super.close();
  }
}
