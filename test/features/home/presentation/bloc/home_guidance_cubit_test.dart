import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/home/domain/entities/home_audience.dart';
import 'package:tickora/features/home/presentation/bloc/home_guidance_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/home_guidance_state.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';

import '../../../portfolio/fakes/fake_holdings_repository.dart';
import '../../../portfolio/fakes/fake_order_history_repository.dart';
import '../../../portfolio/fakes/order_builder.dart';
import '../../helpers/fake_home_guidance_store.dart';

/// Lets the fake streams and store deliver.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeHoldingsRepository holdings;
  late FakeOrderHistoryRepository history;
  late FakeHomeGuidanceStore store;

  setUp(() {
    holdings = FakeHoldingsRepository();
    history = FakeOrderHistoryRepository();
    store = FakeHomeGuidanceStore();
  });

  tearDown(() async {
    await holdings.dispose();
    await history.dispose();
  });

  HomeGuidanceCubit buildCubit() {
    final cubit = HomeGuidanceCubit(
      store: store,
      holdingsRepository: holdings,
      orderHistoryRepository: history,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test('a fresh install greets a first-time user with the welcome', () async {
    final cubit = buildCubit();
    expect(cubit.state, const HomeGuidanceLoading());

    await _settle();

    expect(
      cubit.state,
      const HomeGuidanceReady(
        audience: HomeAudience.firstTime,
        showWelcome: true,
      ),
    );
  });

  test('an order makes the user returning', () async {
    history.commit([buildOrder(id: 'o1')]);
    final cubit = buildCubit();
    await _settle();

    expect(
      cubit.state,
      const HomeGuidanceReady(
        audience: HomeAudience.returning,
        showWelcome: true,
      ),
    );
  });

  test('the first purchase switches to returning while open', () async {
    final cubit = buildCubit();
    await _settle();

    holdings.commit([
      const Holding(symbol: 'TCS', quantity: 1, costBasis: Money(383935)),
    ]);
    history.commit([buildOrder(id: 'o1')]);
    await _settle();

    expect(
      cubit.state,
      isA<HomeGuidanceReady>().having(
        (s) => s.audience,
        'audience',
        HomeAudience.returning,
      ),
    );
  });

  test('dismissing hides the welcome now and remembers it', () async {
    final cubit = buildCubit();
    await _settle();

    await cubit.welcomeDismissed();

    expect(
      cubit.state,
      isA<HomeGuidanceReady>().having((s) => s.showWelcome, 'welcome', false),
    );
    expect(store.welcomeDismissed, isTrue);
  });

  test('a stored dismissal keeps the welcome hidden', () async {
    store.welcomeDismissed = true;
    final cubit = buildCubit();
    await _settle();

    expect(
      cubit.state,
      isA<HomeGuidanceReady>().having((s) => s.showWelcome, 'welcome', false),
    );
  });

  test('an unreadable dismissal flag still shows the welcome', () async {
    store.failure = StorageFailure(Exception('locked'));
    final cubit = buildCubit();
    await _settle();

    expect(
      cubit.state,
      isA<HomeGuidanceReady>().having((s) => s.showWelcome, 'welcome', true),
    );
  });

  test('a failed save still hides the welcome for this session', () async {
    final cubit = buildCubit();
    await _settle();
    store.failure = StorageFailure(Exception('locked'));

    await cubit.welcomeDismissed();

    expect(
      cubit.state,
      isA<HomeGuidanceReady>().having((s) => s.showWelcome, 'welcome', false),
    );
  });

  test('an unreadable ledger leads with the summary', () async {
    holdings.fail(StorageFailure(Exception('locked')));
    final cubit = buildCubit();
    await _settle();

    expect(
      cubit.state,
      isA<HomeGuidanceReady>().having(
        (s) => s.audience,
        'audience',
        HomeAudience.returning,
      ),
    );
  });
}
