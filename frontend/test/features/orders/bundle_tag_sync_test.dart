import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/order_bundles/models/bundle_hand_back.dart';
import 'package:dayaa/features/order_bundles/models/bundle_readiness.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_counts.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/models/orders_filter.dart';
import 'package:dayaa/features/orders/models/orders_sort.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/filtered_orders_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/orders_cubit.dart';
import 'package:dayaa/features/orders/presentation/views/filtered_orders_page.dart';
import 'package:dayaa/features/orders/presentation/views/orders_page.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_card.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/usecases/get_order_counts.dart';
import 'package:dayaa/features/orders/usecases/get_orders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockOrderRepository extends Mock implements OrderRepository {}

/// The bundle tags on an orders list, kept telling the same story after a trip to an order or to
/// the bundle.
///
/// Rows 1 and 2 sit in G7, row 3 in no bundle.
void main() {
  setUpAll(() => registerFallbackValue(OrdersSort.newest));

  late _MockOrderRepository repository;

  OrderBundleRef g7({required int ready, int active = 2, int orders = 2}) => OrderBundleRef(
    id: 7,
    code: 'G7',
    ordersCount: orders,
    readiness: BundleReadiness(
      state: ready == active ? BundleState.ready : BundleState.partiallyReady,
      readyCount: ready,
      activeCount: active,
      deliveredCount: 0,
    ),
  );

  Order order(int id, {OrderStatus status = OrderStatus.ready, OrderBundleRef? bundle}) => Order(
    id: id,
    code: '$id',
    status: status,
    statusLabel: status.label,
    isFinal: false,
    customerId: 5,
    cityId: 3,
    designSource: 'none',
    cityName: 'طرابلس',
    fulfilmentTypeLabel: 'توصيل',
    isOfficePickup: false,
    designSourceLabel: 'بدون تصميم',
    itemsTotal: '100.00',
    designFee: '0.00',
    deliveryPrice: '20.00',
    discount: '0.00',
    grandTotal: '120.00',
    bundle: bundle,
  );

  OrderBundle bundleOf(List<Order> orders) => OrderBundle(
    id: 7,
    code: 'G7',
    customerId: 5,
    ordersCount: orders.length,
    totals: const OrderBundleTotals(
      grandTotal: '0.00',
      paidAmount: '0.00',
      remainingAmount: '0.00',
    ),
    orders: orders,
  );

  Future<dynamic> ask() => repository.orders(
    search: any(named: 'search'),
    statuses: any(named: 'statuses'),
    paymentStatuses: any(named: 'paymentStatuses'),
    isUrgent: any(named: 'isUrgent'),
    sort: any(named: 'sort'),
    customerId: any(named: 'customerId'),
    from: any(named: 'from'),
    to: any(named: 'to'),
    page: any(named: 'page'),
    perPage: any(named: 'perPage'),
  );

  setUp(() {
    repository = _MockOrderRepository();
    when(
      () => repository.orders(
        search: any(named: 'search'),
        statuses: any(named: 'statuses'),
        paymentStatuses: any(named: 'paymentStatuses'),
        isUrgent: any(named: 'isUrgent'),
        sort: any(named: 'sort'),
        customerId: any(named: 'customerId'),
        from: any(named: 'from'),
        to: any(named: 'to'),
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    ).thenAnswer(
      (_) async => Right(
        Paginated<Order>(
          items: [
            order(1, bundle: g7(ready: 1)),
            order(2, bundle: g7(ready: 1)),
            order(3),
          ],
          meta: const PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: 3),
        ),
      ),
    );
  });

  Future<FilteredOrdersCubit> loaded({List<String> statuses = const []}) async {
    final cubit = FilteredOrdersCubit(
      getOrders: GetOrders(repository),
      filter: OrdersFilter(title: 'قائمة', statuses: statuses),
    );
    addTearDown(cubit.close);
    await cubit.load();

    return cubit;
  }

  Map<int, OrderBundleRef?> tags(PagedState<Order> state) => {
    for (final row in (state as PagedLoaded<Order>).page.items) row.id: row.bundle,
  };

  group('back from an order', () {
    test('it brings the fresh figures to the rest of its bundle, with no request', () async {
      final cubit = await loaded();

      await cubit.takeBack(order(2, bundle: g7(ready: 2)));

      expect(tags(cubit.state), {1: g7(ready: 2), 2: g7(ready: 2), 3: null});
      verify(ask).called(1);
    });

    test('one that leaves the filter still updates the others', () async {
      final cubit = await loaded(statuses: ['ready']);

      await cubit.takeBack(order(2, status: OrderStatus.delivered, bundle: g7(ready: 2)));

      expect(tags(cubit.state), {1: g7(ready: 2), 3: null});
      verify(ask).called(1);
    });

    test('one that left its bundle makes the list read again', () async {
      final cubit = await loaded();

      await cubit.takeBack(order(2));

      verify(ask).called(2);
    });

    test('one whose bundle gained an order makes the list read again', () async {
      final cubit = await loaded();

      await cubit.takeBack(order(2, bundle: g7(ready: 1, active: 3, orders: 3)));

      verify(ask).called(2);
    });

    test('one that joined a bundle from none is patched in place', () async {
      final cubit = await loaded();

      await cubit.takeBack(order(3, bundle: g7(ready: 2, active: 3, orders: 3)));

      final fresh = g7(ready: 2, active: 3, orders: 3);
      expect(tags(cubit.state), {1: fresh, 2: fresh, 3: fresh});
      verify(ask).called(1);
    });

    test('one in no bundle touches no other row', () async {
      final cubit = await loaded();

      await cubit.takeBack(order(3, status: OrderStatus.outForDelivery));

      expect(tags(cubit.state), {1: g7(ready: 1), 2: g7(ready: 1), 3: null});
      verify(ask).called(1);
    });
  });

  group('back from the bundle page', () {
    test('the rows follow what it was holding, with no request', () async {
      final cubit = await loaded();
      final kept = order(1, status: OrderStatus.officePickup, bundle: g7(ready: 1, active: 1));

      cubit.takeBackBundle(7, bundleOf([kept]));

      expect((cubit.state as PagedLoaded<Order>).page.items.first, kept);
      expect(tags(cubit.state)[2], isNull);
      verify(ask).called(1);
    });

    test('a deleted bundle takes its tags with it', () async {
      final cubit = await loaded();

      cubit.takeBackBundle(7, null);

      expect(tags(cubit.state), {1: null, 2: null, 3: null});
      verify(ask).called(1);
    });
  });

  test('on the orders tab the numbers beside the filter are read again', () async {
    when(
      () => repository.statusCounts(
        search: any(named: 'search'),
        customerId: any(named: 'customerId'),
      ),
    ).thenAnswer((_) async => const Right(OrderCounts.empty()));
    final cubit = OrdersCubit(
      getOrders: GetOrders(repository),
      getCounts: GetOrderCounts(repository),
    );
    addTearDown(cubit.close);
    await cubit.load();

    await cubit.takeBack(order(2, status: OrderStatus.delivered, bundle: g7(ready: 2)));

    expect(tags(cubit.state)[1], g7(ready: 2));
    verify(
      () => repository.statusCounts(
        search: any(named: 'search'),
        customerId: any(named: 'customerId'),
      ),
    ).called(2);
  });

  /// A list under the real router, whose bundle page is a stub that hands [back] over and leaves.
  Future<void> open(
    WidgetTester tester, {
    required BundleHandBack back,
    Widget list = const FilteredOrdersPage(filter: OrdersFilter(title: 'قائمة')),
    List<String> permissions = const ['orders.view'],
  }) async {
    await Injector.reset();
    addTearDown(Injector.reset);
    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          AuthUser(id: 1, name: 'x', phone: '0911234567', permissions: permissions),
        ),
      )
      ..registerFactoryParam<FilteredOrdersCubit, OrdersFilter, void>(
        (filter, _) => FilteredOrdersCubit(getOrders: GetOrders(repository), filter: filter),
      )
      ..registerFactory<OrdersCubit>(
        () => OrdersCubit(getOrders: GetOrders(repository), getCounts: GetOrderCounts(repository))
          ..showFilters(status: OrderStatus.ready, paymentStatuses: {}, isUrgent: null).ignore(),
      );
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp.router(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: GoRouter(
            routes: [
              GoRoute(path: '/', builder: (_, _) => list),
              GoRoute(
                path: '/order-bundles/:id',
                builder: (context, _) => Scaffold(
                  body: TextButton(
                    onPressed: () {
                      context
                        ..handBack(back)
                        ..pop();
                    },
                    child: const Text('bundle page'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> visitBundle(WidgetTester tester) async {
    await tester.tap(find.text('مجموعة G7').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('bundle page'));
    await tester.pumpAndSettle();
  }

  testWidgets('a tap on the tag opens the bundle, and coming back updates the cards', (
    tester,
  ) async {
    // Arrange
    await open(tester, back: const BundleHandBack(null));
    expect(find.text('مجموعة G7'), findsWidgets);

    // Act
    await visitBundle(tester);

    // Assert
    expect(find.text('مجموعة G7'), findsNothing);
    verify(ask).called(1);
  });

  testWidgets('a bundle page left mid-way makes the list read again', (tester) async {
    // Arrange
    await open(tester, back: BundleHandBack(bundleOf([order(1), order(2)]), stale: true));

    // Act
    await visitBundle(tester);

    // Assert
    verify(ask).called(2);
  });

  testWidgets('a picked order that left the list is no longer picked', (tester) async {
    // Arrange — «جاهزة», with order 1 picked for a shared parcel.
    when(
      () => repository.statusCounts(
        search: any(named: 'search'),
        customerId: any(named: 'customerId'),
      ),
    ).thenAnswer((_) async => const Right(OrderCounts.empty()));
    await open(
      tester,
      back: BundleHandBack(
        bundleOf([
          order(1, status: OrderStatus.delivered, bundle: g7(ready: 1, active: 1)),
          order(2, bundle: g7(ready: 1, active: 1)),
        ]),
      ),
      list: const OrdersPage(),
      permissions: ['orders.view', 'carrier.manage'],
    );
    await tester.tap(find.byTooltip('إرسال معاً للنورس'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(OrderCard).first);
    await tester.pumpAndSettle();
    expect(find.text('المختار: 1'), findsOneWidget);

    // Act — it is delivered from the bundle page.
    await visitBundle(tester);

    // Assert
    expect(find.text('المختار: 1'), findsNothing);
    expect(find.text('اختر طلبيتين أو أكثر لزبون واحد'), findsOneWidget);
  });
}
