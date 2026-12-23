import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/carrier/models/nawris_parcel.dart';
import 'package:dayaa/features/carrier/repositories/carrier_repository.dart';
import 'package:dayaa/features/carrier/usecases/lodge_order.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundle_cubit.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/usecases/get_orders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockBundleRepository extends Mock implements OrderBundleRepository {}

class _MockCarrierRepository extends Mock implements CarrierRepository {}

/// The orders list, answering every page from [pages] and remembering the customer asked for.
/// A Fake rather than a Mock: `GetOrders` passes a dozen named arguments, and only these two
/// matter here.
class _OrdersFake extends Fake implements OrderRepository {
  _OrdersFake(this.pages);

  final List<List<Order>> pages;
  final List<Object?> customers = [];

  /// The named arguments of the last `orders` call.
  Map<Symbol, Object?> lastQuery = const {};

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName != #orders) return super.noSuchMethod(invocation);

    final page = invocation.namedArguments[#page] as int;
    customers.add(invocation.namedArguments[#customerId]);
    lastQuery = invocation.namedArguments;

    return Future.value(
      Right<Failure, Paginated<Order>>(
        Paginated(
          items: pages[page - 1],
          meta: PageMeta(currentPage: page, perPage: 1, lastPage: pages.length, total: 9),
        ),
      ),
    );
  }
}

/// The bundle page's Cubit: what it loads, what it keeps when a write is refused, and exactly
/// which orders «إرسال معاً للنورس» sends.
void main() {
  late _MockBundleRepository repository;
  late _MockCarrierRepository carrier;

  Order order(int id, {OrderStatus status = OrderStatus.ready, int cityId = 1}) => Order(
    id: id,
    code: '$id',
    status: status,
    statusLabel: status.label,
    isFinal: false,
    customerId: 10,
    cityId: cityId,
    designSource: 'customer',
    cityName: 'طرابلس',
    fulfilmentTypeLabel: 'توصيل',
    isOfficePickup: false,
    designSourceLabel: 'من الزبون',
    itemsTotal: '110.00',
    designFee: '0.00',
    deliveryPrice: '15.00',
    discount: '0.00',
    grandTotal: '125.00',
  );

  OrderBundle bundle(List<Order> orders, {String? notes}) => OrderBundle(
    id: 4,
    code: 'G4',
    customerId: 10,
    notes: notes,
    ordersCount: orders.length,
    totals: const OrderBundleTotals(
      grandTotal: '250.00',
      paidAmount: '50.00',
      remainingAmount: '200.00',
    ),
    orders: orders,
  );

  const refusal = Failure.server(message: 'المجموعة غير موجودة');

  OrderBundleCubit build({OrderRepository? orders}) => OrderBundleCubit(
    bundleId: 4,
    getBundle: GetOrderBundle(repository),
    attachOrders: AttachOrdersToBundle(repository),
    detachOrder: DetachOrderFromBundle(repository),
    updateNotes: UpdateOrderBundleNotes(repository),
    deleteBundle: DeleteOrderBundle(repository),
    lodgeTogether: LodgeOrdersTogether(carrier),
    getOrders: GetOrders(orders ?? _OrdersFake(const [[]])),
  );

  setUp(() {
    repository = _MockBundleRepository();
    carrier = _MockCarrierRepository();
  });

  blocTest<OrderBundleCubit, OrderBundleState>(
    'load shows the bundle',
    build: () {
      when(() => repository.getBundle(4)).thenAnswer((_) async => Right(bundle([order(1)])));
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      OrderBundleState.loaded(bundle: bundle([order(1)])),
    ],
  );

  blocTest<OrderBundleCubit, OrderBundleState>(
    'a load that fails carries the server message',
    build: () {
      when(() => repository.getBundle(4)).thenAnswer((_) async => const Left(refusal));
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [const OrderBundleState.failure(refusal)],
  );

  blocTest<OrderBundleCubit, OrderBundleState>(
    'a detach that fails keeps the bundle and says why',
    build: () {
      when(() => repository.getBundle(4)).thenAnswer((_) async => Right(bundle([order(1)])));
      when(
        () => repository.detach(4, 1),
      ).thenAnswer((_) async => const Left(Failure.server(message: 'الطلبية مغلقة')));
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.detach(1);
    },
    skip: 1,
    expect: () => [
      OrderBundleState.loaded(bundle: bundle([order(1)]), busy: true),
      OrderBundleState.loaded(
        bundle: bundle([order(1)]),
        actionFailure: const Failure.server(message: 'الطلبية مغلقة'),
      ),
    ],
  );

  blocTest<OrderBundleCubit, OrderBundleState>(
    'a detach that works shows the bundle the server returned',
    build: () {
      when(() => repository.getBundle(4)).thenAnswer((_) async => Right(bundle([order(1)])));
      when(() => repository.detach(4, 1)).thenAnswer((_) async => Right(bundle(const [])));
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.detach(1);
    },
    skip: 2,
    expect: () => [OrderBundleState.loaded(bundle: bundle(const []))],
  );

  blocTest<OrderBundleCubit, OrderBundleState>(
    'notes keep the orders the answer does not carry',
    build: () {
      when(() => repository.getBundle(4)).thenAnswer((_) async => Right(bundle([order(1)])));
      when(
        () => repository.updateNotes(4, 'مهم'),
      ).thenAnswer((_) async => Right(bundle(const [], notes: 'مهم')));
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.updateNotes('مهم');
    },
    skip: 2,
    expect: () => [
      OrderBundleState.loaded(bundle: bundle([order(1)], notes: 'مهم')),
    ],
  );

  blocTest<OrderBundleCubit, OrderBundleState>(
    'a delete ends in deleted',
    build: () {
      when(() => repository.getBundle(4)).thenAnswer((_) async => Right(bundle([order(1)])));
      when(() => repository.delete(4)).thenAnswer((_) async => const Right('تم'));
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.delete();
    },
    skip: 2,
    expect: () => [const OrderBundleState.deleted()],
  );

  blocTest<OrderBundleCubit, OrderBundleState>(
    'shipTogether sends exactly the plan ids, then reloads',
    build: () {
      final orders = [
        order(1),
        order(2),
        order(3, cityId: 2),
        order(4, status: OrderStatus.printing),
      ];
      when(() => repository.getBundle(4)).thenAnswer((_) async => Right(bundle(orders)));
      when(
        () => carrier.lodgeTogether(any()),
      ).thenAnswer((_) async => const Right(NawrisParcel(id: 1, code: 'N1')));
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.shipTogether();
    },
    verify: (_) {
      verify(() => carrier.lodgeTogether([1, 2])).called(1);
      verify(() => repository.getBundle(4)).called(2);
    },
  );

  test(
    'attachCandidates reads every page of this customer and keeps only the free orders',
    () async {
      // Arrange
      final taken = order(
        2,
      ).copyWith(bundle: const OrderBundleRef(id: 9, code: 'G9', ordersCount: 2));
      final fake = _OrdersFake([
        [order(1), taken],
        [
          order(3).copyWith(isClosed: true),
          order(4).copyWith(deletedAt: DateTime(2026)),
          order(5).copyWith(orderType: 'instant'),
          order(6),
        ],
      ]);
      when(() => repository.getBundle(4)).thenAnswer((_) async => Right(bundle([order(1)])));
      final cubit = build(orders: fake);
      await cubit.load();

      // Act
      final result = await cubit.attachCandidates();

      // Assert
      expect(result.getOrElse(() => []).map((o) => o.id), [1, 6]);
      expect(fake.customers, [10, 10]);
      // Only open, normal orders are asked for, in the endpoint's largest pages.
      expect(fake.lastQuery[#statuses], OrderStatus.inProgress.map((s) => s.wire).toList());
      expect(fake.lastQuery[#orderType], 'normal');
      expect(fake.lastQuery[#perPage], 100);
    },
  );

  group('an answer that lands after the page was left is dropped', () {
    Future<OrderBundleCubit> loaded() async {
      when(
        () => repository.getBundle(4),
      ).thenAnswer((_) async => Right(bundle([order(1), order(2)])));
      final cubit = build();
      await cubit.load();

      return cubit;
    }

    test('a read', () async {
      final cubit = await loaded();
      final answer = Completer<Either<Failure, OrderBundle>>();
      when(() => repository.getBundle(4)).thenAnswer((_) => answer.future);

      final reading = cubit.load();
      await cubit.close();
      answer.complete(Right(bundle(const [])));

      await expectLater(reading, completes);
    });

    test('a move', () async {
      final cubit = await loaded();
      final answer = Completer<Either<Failure, OrderBundle>>();
      when(() => repository.detach(4, 1)).thenAnswer((_) => answer.future);

      final move = cubit.detach(1);
      await cubit.close();
      answer.complete(Right(bundle(const [])));

      await expectLater(move, completes);
    });

    test('a delete', () async {
      final cubit = await loaded();
      final answer = Completer<Either<Failure, String>>();
      when(() => repository.delete(4)).thenAnswer((_) => answer.future);

      final delete = cubit.delete();
      await cubit.close();
      answer.complete(const Right('تم'));

      await expectLater(delete, completes);
    });

    test('a shipment, whose parcel is still answered', () async {
      final cubit = await loaded();
      final answer = Completer<Either<Failure, NawrisParcel>>();
      when(() => carrier.lodgeTogether(any())).thenAnswer((_) => answer.future);

      final shipment = cubit.shipTogether();
      await cubit.close();
      answer.complete(const Right(NawrisParcel(id: 1, code: 'N1')));

      expect((await shipment)!.code, 'N1');
    });
  });

  group('unfolded orders', () {
    Set<int> unfolded(OrderBundleCubit cubit) => (cubit.state as OrderBundleLoaded).unfolded;

    Future<OrderBundleCubit> loaded(List<Order> orders) async {
      when(() => repository.getBundle(4)).thenAnswer((_) async => Right(bundle(orders)));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();

      return cubit;
    }

    test('a toggle opens an order, and a second one folds it', () async {
      final cubit = await loaded([order(1), order(2)]);
      expect(unfolded(cubit), isEmpty);

      cubit
        ..toggleOrder(1)
        ..toggleOrder(2);
      expect(unfolded(cubit), {1, 2});

      cubit.toggleOrder(1);
      expect(unfolded(cubit), {2});
    });

    test('a reload keeps them open, except an order that is gone', () async {
      final cubit = await loaded([order(1), order(2)]);
      cubit
        ..toggleOrder(1)
        ..toggleOrder(2);

      when(() => repository.getBundle(4)).thenAnswer((_) async => Right(bundle([order(1)])));
      await cubit.load();

      expect(unfolded(cubit), {1});
    });

    test('one opened while a move is under way stays open when the answer lands', () async {
      final cubit = await loaded([order(1), order(2)]);
      final answer = Completer<Either<Failure, OrderBundle>>();
      when(() => repository.detach(4, 2)).thenAnswer((_) => answer.future);

      final move = cubit.detach(2);
      cubit.toggleOrder(1);
      expect((cubit.state as OrderBundleLoaded).busy, isTrue);
      answer.complete(Right(bundle([order(1)])));
      await move;

      expect(unfolded(cubit), {1});
      expect((cubit.state as OrderBundleLoaded).busy, isFalse);
    });

    test('and when the move is refused', () async {
      final cubit = await loaded([order(1), order(2)]);
      final answer = Completer<Either<Failure, OrderBundle>>();
      when(() => repository.detach(4, 2)).thenAnswer((_) => answer.future);

      final move = cubit.detach(2);
      cubit.toggleOrder(1);
      answer.complete(const Left(refusal));
      await move;

      expect(unfolded(cubit), {1});
      expect((cubit.state as OrderBundleLoaded).actionFailure, refusal);
    });

    test('and when a read, a delete or a shipment is refused', () async {
      final cubit = await loaded([order(1), order(2)]);

      final read = Completer<Either<Failure, OrderBundle>>();
      when(() => repository.getBundle(4)).thenAnswer((_) => read.future);
      final reading = cubit.load();
      cubit.toggleOrder(1);
      read.complete(const Left(refusal));
      await reading;
      expect(unfolded(cubit), {1});

      final delete = Completer<Either<Failure, String>>();
      when(() => repository.delete(4)).thenAnswer((_) => delete.future);
      final deleting = cubit.delete();
      cubit.toggleOrder(2);
      delete.complete(const Left(refusal));
      await deleting;
      expect(unfolded(cubit), {1, 2});

      final send = Completer<Either<Failure, NawrisParcel>>();
      when(() => carrier.lodgeTogether(any())).thenAnswer((_) => send.future);
      final sending = cubit.shipTogether();
      cubit.toggleOrder(1);
      send.complete(const Left(refusal));
      await sending;
      expect(unfolded(cubit), {2});
      expect((cubit.state as OrderBundleLoaded).busy, isFalse);
    });
  });
}
