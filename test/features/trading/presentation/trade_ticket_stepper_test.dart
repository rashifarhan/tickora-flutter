import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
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

/// The quantity stepper and Max. TCS trades at ₹3,839.35, so the starting
/// ₹1,00,000 buys 26 shares.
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

  TradeTicketBloc open({OrderSide side = OrderSide.buy}) {
    final bloc = TradeTicketBloc(
      symbol: 'TCS',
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

  /// Opens the ticket and waits until it is ready, as a user would.
  Future<TradeTicketBloc> ready({OrderSide side = OrderSide.buy}) async {
    final bloc = open(side: side);
    await settle(bloc);
    return bloc;
  }

  void hold(int quantity) => ledger.setHoldings(
    Ok([
      Holding(
        symbol: 'TCS',
        quantity: quantity,
        costBasis: Money(quantity * 100),
      ),
    ]),
  );

  test('+ adds one share and revalidates', () async {
    final bloc = (await ready())..add(const TicketQuantityIncreased());

    final state = await settle(bloc);
    expect(state.quantityInput, '2');
    expect(state.evaluation.quantity, 2);
    expect(state.evaluation.estimatedTotal, const Money(767870));
  });

  test('− never goes below 1 share', () async {
    final bloc = (await ready())..add(const TicketQuantityDecreased());

    final state = await settle(bloc);
    expect(state.quantityInput, '1');
    expect(state.evaluation.stepDown, isNull);
  });

  test('+ stops at the most shares the funds can buy', () async {
    final bloc = (await ready())..add(const TicketQuantityChanged('26'));
    expect((await settle(bloc)).evaluation.stepUp, isNull);

    bloc.add(const TicketQuantityIncreased());
    expect((await settle(bloc)).quantityInput, '26');
  });

  test('+ from an empty field starts at 1 share', () async {
    final bloc = (await ready())
      ..add(const TicketQuantityChanged(''))
      ..add(const TicketQuantityIncreased());

    expect((await settle(bloc)).quantityInput, '1');
  });

  test('− brings an unaffordable quantity back to the maximum', () async {
    final bloc = (await ready())
      ..add(const TicketQuantityChanged('40'))
      ..add(const TicketQuantityDecreased());

    final state = await settle(bloc);
    expect(state.quantityInput, '26');
    expect(state.evaluation.validation, const TicketValid());
  });

  test('Max on a buy fills the most affordable whole shares', () async {
    final bloc = (await ready())..add(const TicketMaxQuantityRequested());

    final state = await settle(bloc);
    expect(state.evaluation.maxForSide, 26);
    expect(state.quantityInput, '26');
    expect(state.evaluation.change?.balanceAfter, const Money(17690));
  });

  test('Max follows the live price', () async {
    final bloc = open();
    await settle(bloc);
    market.setPrice('TCS', const Money(400000));
    await settle(bloc);
    bloc.add(const TicketMaxQuantityRequested());

    expect((await settle(bloc)).quantityInput, '25');
  });

  test('Max on a sell fills the shares held', () async {
    hold(7);
    final bloc = (await ready(side: OrderSide.sell))
      ..add(const TicketMaxQuantityRequested());

    final state = await settle(bloc);
    expect(state.quantityInput, '7');
    expect(state.evaluation.change?.quantityAfter, 0);
  });

  test('Max and + do nothing on a sell with no holding', () async {
    final bloc = (await ready(side: OrderSide.sell))
      ..add(const TicketMaxQuantityRequested())
      ..add(const TicketQuantityIncreased());

    final state = await settle(bloc);
    expect(state.evaluation.maxForSide, 0);
    expect(state.evaluation.stepUp, isNull);
    expect(state.quantityInput, '1');
    expect(state.evaluation.validation, const NoHoldingToSell());
  });

  test('Max does nothing with zero funds', () async {
    ledger.setBalance(const Ok(Money.zero()));
    final bloc = (await ready())..add(const TicketMaxQuantityRequested());

    final state = await settle(bloc);
    expect(state.evaluation.maxForSide, 0);
    expect(state.quantityInput, '1');
  });

  test('a step clears a rejection like any other edit', () async {
    ledger.onPlaceOrder = (_) async => const Err(OrderNotSaved('fault'));
    final bloc = open();
    await settle(bloc);
    bloc.add(const TicketSubmitted());
    expect((await settle(bloc)).status, isA<TicketRejected>());

    bloc.add(const TicketQuantityIncreased());
    expect((await settle(bloc)).status, const TicketEditing());
  });

  test('the stepper is ignored while an order is placed', () async {
    final pending = Completer<Result<TradeOrder>>();
    ledger.onPlaceOrder = (_) => pending.future;
    final bloc = open();
    await settle(bloc);

    bloc
      ..add(const TicketSubmitted())
      ..add(const TicketQuantityIncreased());
    final state = await settle(bloc);

    expect(state.isSubmitting, isTrue);
    expect(state.quantityInput, '1');
    pending.complete(Ok(FakeLedger.filled(ledger.requests.single)));
    await pumpEventQueue();
    expect(ledger.requests.single.quantity, 1);
  });
}
