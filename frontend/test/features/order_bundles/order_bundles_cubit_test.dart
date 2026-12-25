import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/order_bundles/models/bundle_filter.dart';
import 'package:dayaa/features/order_bundles/models/bundle_readiness.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundles_cubit.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockBundleRepository extends Mock implements OrderBundleRepository {}

/// The bundles list's Cubit: its default question, a stale reply, and a failed later page.
void main() {
  late _MockBundleRepository repository;
  late OrderBundlesCubit cubit;

  OrderBundle bundle(int id) => OrderBundle(
    id: id,
    code: 'G$id',
    customerId: 1,
    ordersCount: 2,
    totals: const OrderBundleTotals(
      grandTotal: '100.00',
      paidAmount: '40.00',
      remainingAmount: '60.00',
    ),
  );

  Paginated<OrderBundle> pageOf(List<OrderBundle> items, {int page = 1, int lastPage = 1}) =>
      Paginated<OrderBundle>(
        items: items,
        meta: PageMeta(currentPage: page, perPage: 20, lastPage: lastPage, total: items.length),
      );

  When<Future<Either<Failure, Paginated<OrderBundle>>>> bundlesCall({
    Object? search = const _Any(),
    Object? state = const _Any(),
    Object? page = const _Any(),
  }) => when(
    () => repository.getBundles(
      search: search is _Any ? any(named: 'search') : search as String?,
      customerId: any(named: 'customerId'),
      hasOpenOrders: any(named: 'hasOpenOrders'),
      state: state is _Any ? any(named: 'state') : state as String?,
      page: page is _Any ? any(named: 'page') : page as int,
    ),
  );

  setUp(() {
    repository = _MockBundleRepository();
    cubit = OrderBundlesCubit(getBundles: GetOrderBundles(repository));
  });

  tearDown(() async {
    await cubit.close();
  });

  group('load', () {
    blocTest<OrderBundlesCubit, OrderBundlesState>(
      'loads the first page asking for the open bundles',
      setUp: () => bundlesCall(
        state: 'open',
        page: 1,
      ).thenAnswer((_) async => Right(pageOf([bundle(2), bundle(1)]))),
      build: () => cubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        const OrderBundlesState.loading(),
        isA<OrderBundlesLoaded>().having((s) => s.page.items.map((b) => b.code), 'codes', [
          'G2',
          'G1',
        ]),
      ],
    );

    blocTest<OrderBundlesCubit, OrderBundlesState>(
      'reports an empty list as loaded with no items',
      setUp: () => bundlesCall().thenAnswer((_) async => Right(pageOf([]))),
      build: () => cubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        const OrderBundlesState.loading(),
        isA<OrderBundlesLoaded>().having((s) => s.page.isEmpty, 'isEmpty', true),
      ],
    );
  });

  group('showFilter', () {
    void verifyAsked({required String? state, String? search, int times = 1}) => verify(
      () => repository.getBundles(
        search: search,
        customerId: any(named: 'customerId'),
        hasOpenOrders: any(named: 'hasOpenOrders'),
        state: state,
        page: 1,
      ),
    ).called(times);

    test('asks from page one with the new state, keeping the search term', () async {
      bundlesCall().thenAnswer((_) async => Right(pageOf([bundle(1)])));
      await cubit.load(search: 'eyad');
      expect(cubit.filter, BundleFilter.open);
      verifyAsked(state: 'open', search: 'eyad');

      await cubit.showFilter(BundleFilter.all);

      expect(cubit.filter, BundleFilter.all);
      verifyAsked(state: null, search: 'eyad');
    });

    test('the filter already on asks nothing', () async {
      bundlesCall().thenAnswer((_) async => Right(pageOf([bundle(1)])));
      await cubit.load();
      clearInteractions(repository);

      await cubit.showFilter(BundleFilter.open);

      verifyZeroInteractions(repository);
    });
  });

  group('takeBack', () {
    OrderBundle inState(int id, BundleState state) => bundle(id).copyWith(
      readiness: BundleReadiness(state: state, readyCount: 0, activeCount: 2, deliveredCount: 0),
    );

    List<int> shown() => (cubit.state as OrderBundlesLoaded).page.items.map((b) => b.id).toList();

    /// The list under [filter], holding bundles 3, 2 and 1, with nothing asked since.
    Future<void> listed(BundleFilter filter) async {
      bundlesCall().thenAnswer((_) async => Right(pageOf([bundle(3), bundle(2), bundle(1)])));
      await cubit.load();
      await cubit.showFilter(filter);
      clearInteractions(repository);
    }

    test('the row takes the new reading in its place, with no request', () async {
      await listed(BundleFilter.open);

      cubit.takeBack(2, inState(2, BundleState.ready));

      expect(shown(), [3, 2, 1]);
      final row = (cubit.state as OrderBundlesLoaded).page.items[1];
      expect(row.readiness?.state, BundleState.ready);
      verifyZeroInteractions(repository);
    });

    test('a deleted bundle leaves the list', () async {
      await listed(BundleFilter.open);

      cubit.takeBack(2, null);

      expect(shown(), [3, 1]);
      verifyZeroInteractions(repository);
    });

    // The states each filter keeps, as the server's `state` parameter answers them.
    const kept = {
      BundleFilter.open: {BundleState.notReady, BundleState.partiallyReady, BundleState.ready},
      BundleFilter.notReady: {BundleState.notReady, BundleState.partiallyReady},
      BundleFilter.ready: {BundleState.ready},
      BundleFilter.all: {...BundleState.values},
    };

    for (final MapEntry(key: filter, value: states) in kept.entries) {
      for (final state in BundleState.values) {
        // A state this build does not know is not a reason to hide a bundle.
        final stays = states.contains(state) || state == BundleState.unknown;

        test(
          'under ${filter.name}, a ${state.name} bundle ${stays ? 'stays' : 'leaves'}',
          () async {
            await listed(filter);

            cubit.takeBack(2, inState(2, state));

            expect(shown(), stays ? [3, 2, 1] : [3, 1]);
          },
        );
      }
    }

    test('a bundle without readiness, an older server, stays under every filter', () async {
      await listed(BundleFilter.ready);

      cubit.takeBack(2, bundle(2));

      expect(shown(), [3, 2, 1]);
    });
  });

  group('stale replies', () {
    test('a slow answer for an older term does not overwrite a newer one', () async {
      final slow = Completer<Either<Failure, Paginated<OrderBundle>>>();
      bundlesCall(search: 'old').thenAnswer((_) => slow.future);
      bundlesCall(search: 'new').thenAnswer((_) async => Right(pageOf([bundle(7)])));

      final first = cubit.load(search: 'old');
      await cubit.load(search: 'new');

      slow.complete(Right(pageOf([bundle(1)])));
      await first;

      final state = cubit.state;
      expect(state, isA<OrderBundlesLoaded>());
      expect((state as OrderBundlesLoaded).page.items.single.id, 7);
    });
  });

  group('loadMore', () {
    test('keeps the shown page when the next one fails', () async {
      bundlesCall(page: 1).thenAnswer((_) async => Right(pageOf([bundle(1)], lastPage: 2)));
      bundlesCall(
        page: 2,
      ).thenAnswer((_) async => const Left(Failure.network(message: FailureMessages.noConnection)));

      await cubit.load();
      await cubit.loadMore();

      final state = cubit.state;
      expect(state, isA<OrderBundlesLoaded>());
      expect((state as OrderBundlesLoaded).page.items.map((b) => b.id), [1]);
      expect(state.isLoadingMore, isFalse);
    });
  });
}

/// Marks an argument the stub does not care about.
class _Any {
  const _Any();
}
