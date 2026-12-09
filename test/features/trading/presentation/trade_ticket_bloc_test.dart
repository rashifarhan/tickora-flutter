import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/trading/domain/entities/ledger_change.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';
import 'package:tickora/features/trading/presentation/bloc/ticket_status.dart';
import 'package:tickora/features/trading/presentation/bloc/ticket_validation.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_bloc.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_event.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_state.dart';

import '../../../helpers/fake_market_repository.dart';
import '../helpers/fake_ledger.dart';

/// TCS trades at its seed price ₹3,839.35 unless a test moves it.
const Money tcs = Money(383935);

void main() {
  late FakeMarketRepository market;
  late FakeLedger ledger;

  setUp(() {
    market = FakeMarketRepository();
    ledger = FakeLedger();
  });
  tearDown(() async {
    await ledger.dispose();
    await market.dispose();
  });

  TradeTicketBloc open({
    String symbol = 'TCS',
    OrderSide side = OrderSide.buy,
  }) {
    final bloc = TradeTicketBloc(
      symbol: symbol,
      initialSide: side,
      clientOrderId: 'ticket-1',
      market: market,
      trading: ledger,
      wallet: ledger,
      holdings: ledger,
    );
    addTearDown(bloc.close);
    return bloc;
  }

  Future<TicketReady> settle(TradeTicketBloc bloc) async {
    await pumpEventQueue();
    return bloc.state as TicketReady;
  }

  Future<TicketValidation> validationFor(
    String input, {
    OrderSide side = OrderSide.buy,
  }) async {
    final bloc = open(side: side)..add(TicketQuantityChanged(input));
    return (await settle(bloc)).evaluation.validation;
  }

  group('opening', () {
    test('loads, then shows 1 share priced from the live quote', () async {
      final bloc = open();
      expect(bloc.state, const TicketLoading());

      final state = await settle(bloc);

      expect(state.quantityInput, '1');
      expect(state.quote.ltp, tcs);
      expect(state.balance, kStartingWallet);
      expect(state.evaluation.validation, const TicketValid());
      expect(state.evaluation.estimatedTotal, tcs);
      expect(state.evaluation.maxBuyable, 26);
      expect(
        state.evaluation.change,
        LedgerChange(
          value: tcs,
          balanceAfter: kStartingWallet - tcs,
          quantityAfter: 1,
          costBasisAfter: tcs,
          realizedPnl: null,
        ),
      );
      expect(state.canSubmit, isTrue);
    });

    test('opens on the side it was given', () async {
      ledger.setHoldings(
        const Ok([Holding(symbol: 'TCS', quantity: 4, costBasis: Money(8))]),
      );
      final state = await settle(open(side: OrderSide.sell));

      expect(state.side, OrderSide.sell);
      expect(state.heldQuantity, 4);
    });

    test('an unknown symbol is unavailable at once', () {
      expect(
        open(symbol: 'NOPE').state,
        const TicketUnavailable(TicketProblem.unknownSymbol),
      );
    });

    test('a wallet read failure makes the ticket unavailable', () async {
      ledger.setBalance(const Err(StorageFailure('disk')));
      final bloc = open();
      await pumpEventQueue();

      expect(
        bloc.state,
        const TicketUnavailable(TicketProblem.ledgerUnavailable),
      );
    });
  });

  group('inline validation', () {
    test('empty', () async {
      expect(await validationFor(''), const QuantityEmpty());
      expect(await validationFor('   '), const QuantityEmpty());
    });

    test('not a whole number', () async {
      for (final input in ['1.5', '2,5', 'abc', '1e3', '3 4', '+2']) {
        expect(await validationFor(input), const QuantityNotWhole());
      }
    });

    test('zero', () async {
      expect(await validationFor('0'), const QuantityZero());
      expect(await validationFor('000'), const QuantityZero());
      expect(await validationFor('-0'), const QuantityZero());
    });

    test('negative', () async {
      expect(await validationFor('-2'), const QuantityNegative());
      expect(await validationFor('-1.5'), const QuantityNegative());
    });

    test('above max, including numbers too long for an int', () async {
      expect(
        await validationFor('${kMaxOrderQuantity + 1}'),
        const QuantityAboveMax(kMaxOrderQuantity),
      );
      expect(
        await validationFor('999999999999999999999999'),
        const QuantityAboveMax(kMaxOrderQuantity),
      );
    });

    test(
      'insufficient funds reports what is needed and what is held',
      () async {
        // 27 × ₹3,839.35 = ₹1,03,662.45 against ₹1,00,000.
        final validation = await validationFor('27');

        expect(
          validation,
          FundsShort(required: tcs.times(27), available: kStartingWallet),
        );
        expect((validation as FundsShort).shortfall, const Money(366245));
      },
    );

    test('a buy costing exactly the whole balance is valid', () async {
      ledger.setBalance(Ok(tcs.times(3)));

      final validation = await validationFor('3');

      expect(validation, const TicketValid());
    });

    test('insufficient shares reports the held count', () async {
      ledger.setHoldings(
        const Ok([Holding(symbol: 'TCS', quantity: 2, costBasis: Money(10))]),
      );

      expect(
        await validationFor('3', side: OrderSide.sell),
        const SharesShort(requested: 3, held: 2),
      );
    });

    test('no holding to sell', () async {
      expect(
        await validationFor('1', side: OrderSide.sell),
        const NoHoldingToSell(),
      );
    });

    test('switching side revalidates the same input', () async {
      final bloc = open()..add(const TicketSideChanged(OrderSide.sell));

      expect(
        (await settle(bloc)).evaluation.validation,
        const NoHoldingToSell(),
      );
    });
  });

  group('live quote', () {
    test('a quote change updates the projected value and validation', () async {
      final bloc = open()..add(const TicketQuantityChanged('26'));
      expect((await settle(bloc)).evaluation.validation, const TicketValid());

      market.setPrice('TCS', const Money(400000));
      final state = await settle(bloc);

      expect(state.evaluation.estimatedTotal, const Money(10400000));
      expect(
        state.evaluation.validation,
        const FundsShort(required: Money(10400000), available: kStartingWallet),
      );
      expect(state.evaluation.maxBuyable, 25);
      expect(state.canSubmit, isFalse);
    });

    test('ticks of other symbols do not change the ticket', () async {
      final bloc = open();
      final before = await settle(bloc);

      market.setPrice('INFY', const Money(1));

      expect(await settle(bloc), before);
    });

    test(
      'shows the price-changed notice once, when a tick flips validity',
      () async {
        final bloc = open()..add(const TicketQuantityChanged('26'));
        await settle(bloc);

        market.setPrice('TCS', const Money(400000)); // now unaffordable
        expect((await settle(bloc)).showPriceChangedNotice, isTrue);

        bloc.add(const TicketQuantityChanged('25'));
        expect((await settle(bloc)).showPriceChangedNotice, isFalse);

        market.setPrice('TCS', const Money(410000)); // flips again
        expect((await settle(bloc)).showPriceChangedNotice, isFalse);
      },
    );

    test('a tick that keeps the order valid shows no notice', () async {
      final bloc = open();
      await settle(bloc);

      market.setPrice('TCS', const Money(383940));

      final state = await settle(bloc);
      expect(state.evaluation.estimatedTotal, const Money(383940));
      expect(state.showPriceChangedNotice, isFalse);
    });

    test('a paused feed blocks submit and submitting does nothing', () async {
      final bloc = open();
      await settle(bloc);

      market.pause();
      final state = await settle(bloc);
      bloc.add(const TicketSubmitted());
      await pumpEventQueue();

      expect(state.isLive, isFalse);
      expect(state.canSubmit, isFalse);
      expect(ledger.requests, isEmpty);
    });

    test('a wallet change after open revalidates', () async {
      final bloc = open()..add(const TicketQuantityChanged('2'));
      await settle(bloc);

      ledger.setBalance(const Ok(tcs));

      expect(
        (await settle(bloc)).evaluation.validation,
        FundsShort(required: tcs.times(2), available: tcs),
      );
    });
  });

  group('submit', () {
    test('rapid repeated submits place exactly one order', () async {
      final pending = Completer<Result<TradeOrder>>();
      ledger.onPlaceOrder = (_) => pending.future;
      final bloc = open();
      await settle(bloc);

      for (var i = 0; i < 5; i++) {
        bloc.add(const TicketSubmitted());
      }
      await pumpEventQueue();
      expect((bloc.state as TicketReady).isSubmitting, isTrue);
      expect((bloc.state as TicketReady).canSubmit, isFalse);

      pending.complete(Ok(FakeLedger.filled(ledger.requests.single)));
      await pumpEventQueue();
      bloc.add(const TicketSubmitted());
      await pumpEventQueue();

      expect(ledger.requests, hasLength(1));
      expect(bloc.state.status, const TicketSucceeded('order-1'));
    });

    test('sends the ticket client id, side and parsed quantity', () async {
      final bloc = open()..add(const TicketQuantityChanged(' 3 '));
      await settle(bloc);

      bloc.add(const TicketSubmitted());
      await pumpEventQueue();

      final request = ledger.requests.single;
      expect(request.clientOrderId, 'ticket-1');
      expect(request.symbol, 'TCS');
      expect(request.side, OrderSide.buy);
      expect(request.quantity, 3);
    });

    test('an invalid ticket is never submitted', () async {
      final bloc = open()..add(const TicketQuantityChanged('0'));
      await settle(bloc);

      bloc.add(const TicketSubmitted());
      await pumpEventQueue();

      expect(ledger.requests, isEmpty);
    });

    test('a rejection is shown and the next edit clears it', () async {
      const failure = InsufficientFunds(
        required: Money(400000),
        available: Money(383935),
      );
      ledger.onPlaceOrder = (_) async => const Err(failure);
      final bloc = open();
      await settle(bloc);

      bloc.add(const TicketSubmitted());
      expect((await settle(bloc)).status, const TicketRejected(failure));

      bloc.add(const TicketQuantityChanged('2'));
      expect((await settle(bloc)).status, const TicketEditing());
    });

    test('a retry after a rejection reuses the same client order id', () async {
      ledger.onPlaceOrder = (_) async => const Err(OrderNotSaved('fault'));
      final bloc = open();
      await settle(bloc);

      bloc.add(const TicketSubmitted());
      await settle(bloc);
      bloc.add(const TicketSubmitted());
      await settle(bloc);

      expect(ledger.requests.map((r) => r.clientOrderId), [
        'ticket-1',
        'ticket-1',
      ]);
    });
  });
}
