import 'dart:async';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/models/orders_filter.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/filtered_orders_cubit.dart';
import 'package:dayaa/features/orders/presentation/views/filtered_orders_page.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_card.dart';
import 'package:dayaa/features/orders/usecases/get_orders.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_pick_cubit.dart';
import 'package:dayaa/features/print_schedule/presentation/views/print_schedule_pick_page.dart';
import 'package:dayaa/features/print_schedule/usecases/print_schedule.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockCandidates extends Mock implements GetPrintScheduleCandidates {}

class _MockActive extends Mock implements GetActivePrintSchedule {}

class _MockCreate extends Mock implements CreatePrintSchedule {}

class _MockAdd extends Mock implements AddOrdersToPrintSchedule {}

class _MockRollOver extends Mock implements RollOverPrintSchedule {}

class _MockGetOrders extends Mock implements GetOrders {}

/// A filtered-orders cubit that answers one fixed page, so the page's app bar can be tested.
class _FixedFilteredCubit extends FilteredOrdersCubit {
  _FixedFilteredCubit(OrdersFilter filter) : super(getOrders: _MockGetOrders(), filter: filter);

  @override
  Future<Either<Failure, Paginated<Order>>> fetchPage({String? search, required int page}) async =>
      const Right(
        Paginated<Order>(
          items: [],
          meta: PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: 0),
        ),
      );
}

Order _order(int id, {String? bags, String? kilos}) => Order(
  id: id,
  code: 'INV-$id',
  status: OrderStatus.readyToPrint,
  statusLabel: 'جاهزة للطباعة',
  isFinal: false,
  customerId: 10,
  cityId: 1,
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
  printBags: bags,
  printKilos: kilos,
);

PrintSchedule _schedule({List<PrintScheduleEntry> entries = const []}) => PrintSchedule(
  id: 5,
  number: 12,
  status: PrintScheduleStatus.active,
  version: 3,
  figures: const PrintScheduleFigures(
    ordersTotal: 0,
    ordersCompleted: 0,
    ordersRemaining: 0,
    ordersPercent: 0,
    bagsTotal: '0.000',
    bagsPrinted: '0.000',
    bagsRemaining: '0.000',
    bagsPercent: 0,
    kilosTotal: '0.000',
    kilosPrinted: '0.000',
  ),
  entries: entries,
);

PrintScheduleEntry _entry(int id, OrderStatus status, {bool completed = false}) =>
    PrintScheduleEntry(id: id, position: id, orderId: id, status: status, completed: completed);

/// The pick page: cards you tick, a bar that offers what the active schedule allows, and the
/// roll-over confirmation.
///
/// Arrange - Act - Assert throughout.
void main() {
  late _MockCandidates candidates;
  late _MockActive getActive;
  late _MockCreate create;
  late _MockAdd add;
  late _MockRollOver rollOver;

  setUp(() {
    candidates = _MockCandidates();
    getActive = _MockActive();
    create = _MockCreate();
    add = _MockAdd();
    rollOver = _MockRollOver();

    when(
      () => candidates(
        statuses: any(named: 'statuses'),
        search: any(named: 'search'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => Right(
        Paginated<Order>(
          items: [_order(1), _order(2)],
          meta: const PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: 2),
        ),
      ),
    );
  });

  tearDown(Injector.reset);

  Future<void> open(
    WidgetTester tester, {
    PrintSchedule? active,
    PickSource source = PickSource.readyToPrint,
    bool stubActive = true,
  }) async {
    await Injector.reset();
    if (stubActive) {
      when(() => getActive()).thenAnswer((_) async => Right<Failure, PrintSchedule?>(active));
    }

    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          const AuthUser(
            id: 1,
            name: 'عبدالوهاب',
            phone: '0911234567',
            permissions: ['print_schedule.manage'],
          ),
        ),
      )
      ..registerFactoryParam<PrintSchedulePickCubit, PickSource, void>(
        (source, _) => PrintSchedulePickCubit(
          source: source,
          getCandidates: candidates,
          getActive: getActive,
          create: create,
          add: add,
          rollOver: rollOver,
        ),
      );

    await tester.pumpWidget(
      _app(
        GoRouter(
          initialLocation: '/start',
          routes: [
            GoRoute(
              path: '/start',
              builder: (context, _) => Scaffold(
                body: TextButton(
                  onPressed: () => context.push(Routes.printSchedulePick, extra: source),
                  child: const Text('open'),
                ),
              ),
            ),
            GoRoute(
              path: Routes.printSchedulePick,
              builder: (_, state) => PrintSchedulePickPage(source: state.extra as PickSource),
            ),
            GoRoute(
              path: Routes.printSchedule,
              builder: (_, _) => const Scaffold(body: Text('schedule screen')),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tick(WidgetTester tester, int index) async {
    final card = find.byType(OrderCard).at(index);
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await tester.pump();
  }

  testWidgets('the bar counts what is ticked and a second tap unticks', (tester) async {
    // Arrange
    await open(tester);

    // Act
    await tick(tester, 0);
    await tick(tester, 1);

    // Assert
    expect(find.text('2 محددة · 0 كيس'), findsOneWidget);

    await tick(tester, 1);
    expect(find.text('1 محددة · 0 كيس'), findsOneWidget);
  });

  testWidgets('the bar totals the ticked orders bags, and kilos only when there are some', (
    tester,
  ) async {
    // Arrange: one order with bags and kilos, one with bags only.
    when(
      () => candidates(
        statuses: any(named: 'statuses'),
        search: any(named: 'search'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => Right(
        Paginated<Order>(
          items: [
            _order(1, bags: '700.000', kilos: '12.500'),
            _order(2, bags: '550.500'),
          ],
          meta: const PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: 2),
        ),
      ),
    );
    await open(tester);
    expect(find.text('0 محددة · 0 كيس'), findsOneWidget);

    // Act / Assert: bags and kilos.
    await tick(tester, 0);
    expect(find.text('1 محددة · 700 كيس · 12.5 كغ'), findsOneWidget);

    // Bags only: no kilos part once the kilos are zero.
    await tick(tester, 0);
    await tick(tester, 1);
    expect(find.text('1 محددة · 550.5 كيس'), findsOneWidget);

    // Both ticked: summed exactly.
    await tick(tester, 0);
    expect(find.text('2 محددة · 1,250.5 كيس · 12.5 كغ'), findsOneWidget);
  });

  testWidgets('the cards carry no schedule chip, so a tap always ticks', (tester) async {
    // Arrange / Act
    await open(tester);

    // Assert
    final cards = tester.widgetList<OrderCard>(find.byType(OrderCard));
    expect(cards.every((card) => !card.showScheduleTag), isTrue);
  });

  testWidgets('add shows the server wording of its success', (tester) async {
    // Arrange
    when(() => add(any(), any(), any())).thenAnswer((_) async => Right(_schedule()));
    await open(tester, active: _schedule());
    await tick(tester, 0);

    // Act
    await tester.tap(find.text('إضافة إلى الجدول الحالي'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('تمت إضافة الطلبيات إلى الجدول'), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('a failed active read shows its message and a retry that recovers the bar', (
    tester,
  ) async {
    // Arrange
    var calls = 0;
    when(() => getActive()).thenAnswer((_) async {
      calls++;

      return calls == 1
          ? const Left<Failure, PrintSchedule?>(Failure.network(message: 'لا اتصال'))
          : const Right<Failure, PrintSchedule?>(null);
    });
    await open(tester, stubActive: false);
    await tick(tester, 0);

    // Assert
    expect(find.text('لا اتصال'), findsOneWidget);
    expect(find.text('إنشاء جدول الطباعة'), findsNothing);

    // Act
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('إنشاء جدول الطباعة'), findsOneWidget);
    expect(find.text('لا اتصال'), findsNothing);
  });

  testWidgets('bar offers create when none active', (tester) async {
    // Arrange / Act
    await open(tester);
    await tick(tester, 0);

    // Assert
    expect(find.text('إنشاء جدول الطباعة'), findsOneWidget);
    expect(find.text('إضافة إلى الجدول الحالي'), findsNothing);
    expect(find.text('جدول جديد وترحيل المتبقي'), findsNothing);
  });

  testWidgets('bar offers add-or-roll-over when one is active', (tester) async {
    // Arrange / Act
    await open(tester, active: _schedule());
    await tick(tester, 0);

    // Assert
    expect(find.text('إضافة إلى الجدول الحالي'), findsOneWidget);
    expect(find.text('جدول جديد وترحيل المتبقي'), findsOneWidget);
    expect(find.text('إنشاء جدول الطباعة'), findsNothing);
  });

  testWidgets('from the schedule the bar offers only add', (tester) async {
    // Arrange / Act
    await open(tester, active: _schedule(), source: PickSource.schedule);
    await tick(tester, 0);

    // Assert
    expect(find.text('إضافة إلى الجدول'), findsOneWidget);
    expect(find.text('جدول جديد وترحيل المتبقي'), findsNothing);
    expect(find.text('إضافة إلى الجدول الحالي'), findsNothing);
  });

  testWidgets('create replaces the route with the schedule only after the server answers', (
    tester,
  ) async {
    // Arrange
    final answer = Completer<Either<Failure, PrintSchedule>>();
    when(() => create(any())).thenAnswer((_) => answer.future);
    await open(tester);
    await tick(tester, 0);

    // Act
    await tester.tap(find.text('إنشاء جدول الطباعة'));
    await tester.pump();

    // Assert: waiting on the server, still here.
    expect(find.text('schedule screen'), findsNothing);
    expect(find.byType(PrintSchedulePickPage), findsOneWidget);

    answer.complete(Right(_schedule()));
    await tester.pumpAndSettle();

    expect(find.text('schedule screen'), findsOneWidget);
    expect(find.byType(PrintSchedulePickPage), findsNothing);
    expect(find.text('تم إنشاء جدول الطباعة'), findsOneWidget);

    // Let the success toast leave.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('failure keeps the selection and shows the message', (tester) async {
    // Arrange
    when(
      () => create(any()),
    ).thenAnswer((_) async => const Left(Failure.server(message: 'يوجد جدول نشط بالفعل')));
    await open(tester);
    await tick(tester, 0);
    await tick(tester, 1);

    // Act
    await tester.tap(find.text('إنشاء جدول الطباعة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Assert
    expect(find.text('يوجد جدول نشط بالفعل'), findsOneWidget);
    expect(find.byType(PrintSchedulePickPage), findsOneWidget);
    expect(find.text('2 محددة · 0 كيس'), findsOneWidget);

    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('roll over asks first, and cancelling sends nothing', (tester) async {
    // Arrange
    await open(
      tester,
      active: _schedule(
        entries: [
          _entry(1, OrderStatus.readyToPrint),
          _entry(2, OrderStatus.printing),
          for (var id = 3; id <= 9; id++) _entry(id, OrderStatus.designing),
        ],
      ),
    );
    await tick(tester, 0);

    // Act
    await tester.tap(find.text('جدول جديد وترحيل المتبقي'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('جدول جديد وترحيل المتبقي؟'), findsOneWidget);
    expect(
      find.textContaining('ستُرحّل 2 طلبية غير مكتملة إلى الجدول الجديد بنفس ترتيبها.'),
      findsOneWidget,
    );
    // All seven are named, by number when the code is missing.
    expect(
      find.textContaining('7 طلبية خرجت من مسار الطباعة لن تُرحّل:\n#3 — قيد التصميم'),
      findsOneWidget,
    );
    expect(find.textContaining('#9 — قيد التصميم'), findsOneWidget);

    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    verifyNever(() => rollOver(any(), any(), any()));
    expect(find.byType(PrintSchedulePickPage), findsOneWidget);
  });

  testWidgets('the roll-over dialog leaves out the extra line when nothing is left behind', (
    tester,
  ) async {
    // Arrange
    when(() => rollOver(any(), any(), any())).thenAnswer((_) async => Right(_schedule()));
    await open(
      tester,
      active: _schedule(
        entries: [
          _entry(1, OrderStatus.readyToPrint),
          _entry(2, OrderStatus.delivered, completed: true),
        ],
      ),
    );
    await tick(tester, 0);

    // Act
    await tester.tap(find.text('جدول جديد وترحيل المتبقي'));
    await tester.pumpAndSettle();

    // Assert
    expect(
      find.textContaining('ستُرحّل 1 طلبية غير مكتملة إلى الجدول الجديد بنفس ترتيبها.'),
      findsOneWidget,
    );
    expect(find.textContaining('خرجت من مسار الطباعة'), findsNothing);

    await tester.tap(find.text('تأكيد'));
    await tester.pumpAndSettle();
    verify(() => rollOver(5, 3, [1])).called(1);
    expect(find.text('schedule screen'), findsOneWidget);
    expect(find.text('تم إنشاء جدول جديد وترحيل المتبقي'), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  group('the select action on the ready-to-print list', () {
    Future<void> openFiltered(
      WidgetTester tester, {
      required List<String> statuses,
      required List<String> permissions,
    }) async {
      await Injector.reset();
      sl
        ..registerSingleton<Session>(
          Session()..adopt(
            AuthUser(id: 1, name: 'عبدالوهاب', phone: '0911234567', permissions: permissions),
          ),
        )
        ..registerFactoryParam<FilteredOrdersCubit, OrdersFilter, void>(
          (filter, _) => _FixedFilteredCubit(filter),
        );

      await tester.pumpWidget(
        _app(
          GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => FilteredOrdersPage(
                  filter: OrdersFilter(title: 'جاهزة للطباعة', statuses: statuses),
                ),
              ),
              GoRoute(
                path: Routes.printSchedulePick,
                builder: (_, _) => const Scaffold(body: Text('pick page')),
              ),
              GoRoute(
                path: Routes.printSchedule,
                builder: (_, _) => const Scaffold(body: Text('schedule screen')),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('appears only on the ready-to-print list and only for managers', (tester) async {
      // Manager on the ready-to-print list
      await openFiltered(
        tester,
        statuses: const ['ready_to_print'],
        permissions: const ['print_schedule.manage'],
      );
      expect(find.text('تحديد'), findsOneWidget);
      expect(find.byTooltip('جدول الطباعة'), findsOneWidget);

      await tester.tap(find.text('تحديد'));
      await tester.pumpAndSettle();
      expect(find.text('pick page'), findsOneWidget);

      // View-only: the schedule shortcut, no select
      await openFiltered(
        tester,
        statuses: const ['ready_to_print'],
        permissions: const ['print_schedule.view'],
      );
      expect(find.text('تحديد'), findsNothing);
      expect(find.byTooltip('جدول الطباعة'), findsOneWidget);

      // Any other filter: neither
      await openFiltered(
        tester,
        statuses: const ['ready_to_print', 'printing'],
        permissions: const ['print_schedule.manage'],
      );
      expect(find.text('تحديد'), findsNothing);
      expect(find.byTooltip('جدول الطباعة'), findsNothing);

      // No grant at all
      await openFiltered(tester, statuses: const ['ready_to_print'], permissions: const []);
      expect(find.text('تحديد'), findsNothing);
      expect(find.byTooltip('جدول الطباعة'), findsNothing);
    });
  });
}

Widget _app(GoRouter router) => ScreenUtilInit(
  designSize: const Size(430, 932),
  builder: (context, _) => MaterialApp.router(
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    routerConfig: router,
  ),
);
