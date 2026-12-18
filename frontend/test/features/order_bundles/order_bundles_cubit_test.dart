import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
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
    Object? hasOpenOrders = const _Any(),
    Object? page = const _Any(),
  }) => when(
    () => repository.getBundles(
      search: search is _Any ? any(named: 'search') : search as String?,
      customerId: any(named: 'customerId'),
      hasOpenOrders: hasOpenOrders is _Any ? any(named: 'hasOpenOrders') : hasOpenOrders as bool?,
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
      'loads the first page asking for bundles with open orders',
      setUp: () => bundlesCall(
        hasOpenOrders: true,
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

  group('toggleOpenOnly', () {
    test('drops the open-orders filter, then puts it back', () async {
      bundlesCall().thenAnswer((_) async => Right(pageOf([bundle(1)])));

      expect(cubit.openOnly, isTrue);

      await cubit.toggleOpenOnly();
      expect(cubit.openOnly, isFalse);
      verify(
        () => repository.getBundles(
          search: any(named: 'search'),
          customerId: any(named: 'customerId'),
          hasOpenOrders: null,
          page: 1,
        ),
      ).called(1);

      await cubit.toggleOpenOnly();
      expect(cubit.openOnly, isTrue);
      verify(
        () => repository.getBundles(
          search: any(named: 'search'),
          customerId: any(named: 'customerId'),
          hasOpenOrders: true,
          page: 1,
        ),
      ).called(1);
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
