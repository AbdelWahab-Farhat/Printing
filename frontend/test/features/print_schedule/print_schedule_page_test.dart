import 'dart:async';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_card.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_cubit.dart';
import 'package:dayaa/features/print_schedule/presentation/views/print_schedule_page.dart';
import 'package:dayaa/features/print_schedule/usecases/print_schedule.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetActive extends Mock implements GetActivePrintSchedule {}

class _MockGet extends Mock implements GetPrintSchedule {}

class _MockWatch extends Mock implements WatchPrintSchedule {}

class _MockResumed extends Mock implements PrintScheduleLiveResumed {}

class _MockRemove extends Mock implements RemovePrintScheduleEntry {}

class _MockReorder extends Mock implements ReorderPrintSchedule {}

class _MockRollOver extends Mock implements RollOverPrintSchedule {}

class _MockClose extends Mock implements ClosePrintSchedule {}

/// The schedule screen: header, the one summary card, and the foldable entries.
///
/// Arrange - Act - Assert throughout.
void main() {
  Order order(int id) => Order(
    id: id,
    code: 'INV-$id',
    status: OrderStatus.printing,
    statusLabel: 'قيد الطباعة',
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
  );

  PrintScheduleEntry entry(
    int id, {
    bool withOrder = true,
    String kilos = '0.000',
    bool completed = false,
    OrderStatus status = OrderStatus.printing,
  }) => PrintScheduleEntry(
    id: id,
    position: id,
    orderId: id * 10,
    orderCode: 'INV-$id',
    customerCode: 'C-$id',
    status: status,
    completed: completed,
    bags: '500.000',
    kilos: kilos,
    order: withOrder ? order(id) : null,
  );

  PrintSchedule schedule({
    PrintScheduleStatus status = PrintScheduleStatus.active,
    List<PrintScheduleEntry>? entries,
    int total = 2,
    String kilosTotal = '0.000',
    int ordersPercent = 50,
    int bagsPercent = 40,
    int id = 5,
    int number = 12,
  }) => PrintSchedule(
    id: id,
    number: number,
    status: status,
    version: 1,
    openedAt: DateTime(2026, 12, 16, 9, 15),
    figures: PrintScheduleFigures(
      ordersTotal: total,
      ordersCompleted: 1,
      ordersRemaining: 1,
      ordersPercent: ordersPercent,
      bagsTotal: '2000.000',
      bagsPrinted: '800.000',
      bagsRemaining: '1200.000',
      bagsPercent: bagsPercent,
      kilosTotal: kilosTotal,
      kilosPrinted: '5.000',
    ),
    entries: entries ?? [entry(1), entry(2)],
  );

  late _MockRemove remove;
  late _MockReorder reorder;
  late _MockRollOver rollOver;
  late _MockClose closeUc;
  late StreamController<void> signals;
  late _MockGetActive getActive;

  Future<void> open(
    WidgetTester tester, {
    PrintSchedule? active,
    List<String> permissions = const ['print_schedule.view'],
    int? id,
  }) async {
    await Injector.reset();
    remove = _MockRemove();
    reorder = _MockReorder();
    rollOver = _MockRollOver();
    closeUc = _MockClose();

    getActive = _MockGetActive();
    final get = _MockGet();
    final watch = _MockWatch();
    final resumed = _MockResumed();
    when(() => getActive()).thenAnswer((_) async => Right<Failure, PrintSchedule?>(active));
    when(() => get(any())).thenAnswer((_) async => Right(active!));
    signals = StreamController<void>.broadcast();
    addTearDown(signals.close);
    when(() => watch()).thenAnswer((_) => signals.stream);
    when(() => resumed()).thenAnswer((_) => const Stream<void>.empty());

    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          AuthUser(id: 1, name: 'عبدالوهاب', phone: '0911234567', permissions: permissions),
        ),
      )
      ..registerFactoryParam<PrintScheduleCubit, int?, void>(
        (id, _) => PrintScheduleCubit(
          id: id,
          getActive: getActive,
          getSchedule: get,
          watch: watch,
          liveResumed: resumed,
          removeEntry: remove,
          reorder: reorder,
          rollOverSchedule: rollOver,
          closeSchedule: closeUc,
        ),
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
              GoRoute(
                path: '/',
                builder: (_, _) => PrintSchedulePage(scheduleId: id),
              ),
              GoRoute(
                path: Routes.printSchedulePick,
                builder: (_, state) => Scaffold(body: Text('pick page ${state.extra}')),
              ),
              GoRoute(
                path: Routes.printScheduleHistory,
                builder: (_, _) => const Scaffold(body: Text('history page')),
              ),
              GoRoute(
                path: Routes.orderDetailPath,
                builder: (_, state) => Scaffold(body: Text('order ${state.pathParameters['id']}')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  tearDown(Injector.reset);

  testWidgets('the header and the summary card show the figures', (tester) async {
    // Arrange / Act
    await open(tester, active: schedule(kilosTotal: '15.000'));

    // Assert
    expect(find.text('جدول الطباعة #012'), findsOneWidget);
    expect(find.text('نشط'), findsOneWidget);
    expect(find.textContaining('بدأ'), findsOneWidget);
    expect(find.text('2 طلبيات · 2,000 كيس'), findsOneWidget);
    expect(find.text('الطلبات 50%'), findsOneWidget);
    expect(find.text('1 مكتملة · 1 متبقية'), findsOneWidget);
    expect(find.text('الأكياس 40%'), findsOneWidget);
    expect(find.text('800 مطبوع · 1,200 متبقٍ'), findsOneWidget);
    expect(find.text('+ 15 كغ (5 كغ مطبوع)'), findsOneWidget);
  });

  testWidgets('kilo line hidden when zero', (tester) async {
    // Arrange / Act
    await open(tester, active: schedule());

    // Assert
    expect(find.textContaining('كغ'), findsNothing);
  });

  testWidgets('0 entries shows 0% bars', (tester) async {
    // Arrange / Act
    await open(
      tester,
      active: schedule(entries: const [], total: 0, ordersPercent: 0, bagsPercent: 0),
    );

    // Assert
    expect(find.text('الطلبات 0%'), findsOneWidget);
    expect(find.text('الأكياس 0%'), findsOneWidget);
    expect(find.byType(OrderCard), findsNothing);
  });

  testWidgets('folded entries show the position, codes, bags and status', (tester) async {
    // Arrange / Act
    await open(
      tester,
      active: schedule(entries: [entry(1, kilos: '3.000')]),
    );

    // Assert
    expect(find.text('#1'), findsOneWidget);
    expect(find.textContaining('INV-1'), findsOneWidget);
    expect(find.textContaining('C-1'), findsOneWidget);
    expect(find.textContaining('500 كيس'), findsOneWidget);
    expect(find.textContaining('3 كغ'), findsOneWidget);
    expect(find.text('قيد الطباعة'), findsOneWidget);
    expect(find.byType(OrderCard), findsNothing);
  });

  testWidgets('unfolding shows OrderCard', (tester) async {
    // Arrange
    await open(tester, active: schedule());

    // Act
    await tester.tap(find.text('#1'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(OrderCard), findsOneWidget);
  });

  testWidgets('tapping the unfolded card opens the order', (tester) async {
    // Arrange
    await open(tester, active: schedule());
    await tester.tap(find.text('#1'));
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.byType(OrderCard));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('order 10'), findsOneWidget);
  });

  testWidgets('closed schedule entries do not unfold', (tester) async {
    // Arrange
    await open(
      tester,
      id: 5,
      active: schedule(
        status: PrintScheduleStatus.closed,
        entries: [entry(1, withOrder: false), entry(2, withOrder: false)],
      ),
    );

    // Act
    await tester.tap(find.text('#1'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('مغلق'), findsOneWidget);
    expect(find.byType(OrderCard), findsNothing);
  });

  testWidgets('no active schedule shows the empty state, and a manager can create one', (
    tester,
  ) async {
    // Arrange
    await open(tester, permissions: const ['print_schedule.manage']);

    // Act
    expect(find.text('لا يوجد جدول نشط'), findsOneWidget);
    await tester.tap(find.text('إنشاء جدول الطباعة'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.textContaining('pick page'), findsOneWidget);
  });

  testWidgets('a viewer is not offered the create button', (tester) async {
    // Arrange / Act
    await open(tester);

    // Assert
    expect(find.text('لا يوجد جدول نشط'), findsOneWidget);
    expect(find.text('إنشاء جدول الطباعة'), findsNothing);
  });

  testWidgets('a manager on the empty state can open the past schedules', (tester) async {
    // Arrange
    await open(tester, permissions: const ['print_schedule.manage']);

    // Act
    await tester.tap(find.text('الجداول السابقة'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('history page'), findsOneWidget);
  });

  testWidgets('a viewer on the empty state is not offered the past schedules', (tester) async {
    // Arrange / Act
    await open(tester);

    // Assert
    expect(find.text('لا يوجد جدول نشط'), findsOneWidget);
    expect(find.text('الجداول السابقة'), findsNothing);
  });

  group('manage mode', () {
    const manager = ['print_schedule.manage'];

    /// Lets the success toast leave so no timer is pending at the end of the test.
    Future<void> drainToast(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
    }

    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('schedule-menu')));
      await tester.pumpAndSettle();
    }

    testWidgets('engineer sees no admin bar, no menu, no handles', (tester) async {
      // Arrange / Act
      await open(tester, active: schedule());

      // Assert
      expect(find.text('إضافة طلبات'), findsNothing);
      expect(find.text('إدارة الجدول'), findsNothing);
      expect(find.byKey(const ValueKey('schedule-menu')), findsNothing);
      expect(find.byType(ReorderableDragStartListener), findsNothing);
    });

    testWidgets('a manager sees the admin bar and the menu', (tester) async {
      // Arrange / Act
      await open(tester, active: schedule(), permissions: manager);
      await openMenu(tester);

      // Assert
      expect(find.text('إضافة طلبات'), findsOneWidget);
      expect(find.text('إدارة الجدول'), findsOneWidget);
      expect(find.text('جدول جديد وترحيل المتبقي'), findsOneWidget);
      expect(find.text('إغلاق الجدول'), findsOneWidget);
      expect(find.text('الجداول السابقة'), findsOneWidget);
    });

    testWidgets('a closed schedule has no admin bar even for a manager', (tester) async {
      // Arrange / Act
      await open(
        tester,
        id: 5,
        permissions: manager,
        active: schedule(status: PrintScheduleStatus.closed, entries: [entry(1, withOrder: false)]),
      );

      // Assert
      expect(find.text('إضافة طلبات'), findsNothing);
      expect(find.text('إدارة الجدول'), findsNothing);
      expect(find.byKey(const ValueKey('schedule-menu')), findsNothing);
    });

    testWidgets('add orders opens the pick page from the schedule', (tester) async {
      // Arrange
      await open(tester, active: schedule(), permissions: manager);

      // Act
      await tester.tap(find.text('إضافة طلبات'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('pick page PickSource.schedule'), findsOneWidget);
    });

    testWidgets('the previous schedules item opens the history', (tester) async {
      // Arrange
      await open(tester, active: schedule(), permissions: manager);
      await openMenu(tester);

      // Act
      await tester.tap(find.text('الجداول السابقة'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('history page'), findsOneWidget);
    });

    testWidgets('manage mode shows handles and remove only on incomplete entries', (tester) async {
      // Arrange
      await open(
        tester,
        permissions: manager,
        active: schedule(entries: [entry(1, completed: true), entry(2), entry(3)]),
      );

      // Act
      await tester.tap(find.text('إدارة الجدول'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('تم'), findsOneWidget);
      expect(find.byType(ReorderableListView), findsOneWidget);
      expect(find.byKey(const ValueKey('remove-entry-1')), findsNothing);
      expect(find.byKey(const ValueKey('remove-entry-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('remove-entry-3')), findsOneWidget);
      expect(find.byKey(const ValueKey('drag-handle-1')), findsNothing);
      expect(find.byKey(const ValueKey('drag-handle-2')), findsOneWidget);

      await tester.tap(find.text('تم'));
      await tester.pumpAndSettle();
      expect(find.byType(ReorderableListView), findsNothing);
      expect(find.text('إدارة الجدول'), findsOneWidget);
    });

    testWidgets('remove confirms then calls the server', (tester) async {
      // Arrange
      await open(tester, permissions: manager, active: schedule());
      when(() => remove(5, 1, 2)).thenAnswer((_) async => Right(schedule(entries: [entry(1)])));
      await tester.tap(find.text('إدارة الجدول'));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byKey(const ValueKey('remove-entry-2')));
      await tester.pumpAndSettle();

      // Assert: the dialog first, nothing sent yet
      expect(find.text('إزالة الطلبية INV-2 من الجدول؟'), findsOneWidget);
      expect(find.text('تبقى على حالتها ويمكن إضافتها مجدداً.'), findsOneWidget);
      verifyNever(() => remove(any(), any(), any()));

      await tester.tap(find.text('تأكيد'));
      await tester.pumpAndSettle();
      verify(() => remove(5, 1, 2)).called(1);
      expect(find.text('تمت إزالة الطلبية من الجدول'), findsOneWidget);
      expect(find.byKey(const ValueKey('remove-entry-2')), findsNothing);
      await drainToast(tester);
    });

    testWidgets('cancelling the remove dialog sends nothing', (tester) async {
      // Arrange
      await open(tester, permissions: manager, active: schedule());
      await tester.tap(find.text('إدارة الجدول'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('remove-entry-2')));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();

      // Assert
      verifyNever(() => remove(any(), any(), any()));
    });

    testWidgets('a refused remove shows the server message and no success toast', (tester) async {
      // Arrange
      await open(tester, permissions: manager, active: schedule());
      when(() => remove(5, 1, 2)).thenAnswer(
        (_) async => const Left(Failure.server(message: 'الطلبية غير موجودة', statusCode: 422)),
      );
      await tester.tap(find.text('إدارة الجدول'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('remove-entry-2')));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('تأكيد'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('الطلبية غير موجودة'), findsOneWidget);
      expect(find.text('تمت إزالة الطلبية من الجدول'), findsNothing);
      await drainToast(tester);
    });

    testWidgets('a successful drag shows no toast', (tester) async {
      // Arrange
      await open(tester, permissions: manager, active: schedule());
      when(
        () => reorder(5, 1, [2, 1]),
      ).thenAnswer((_) async => Right(schedule(entries: [entry(2), entry(1)])));
      await tester.tap(find.text('إدارة الجدول'));
      await tester.pumpAndSettle();

      // Act
      final list = tester.widget<ReorderableListView>(find.byType(ReorderableListView));
      list.onReorderItem!(0, 1);
      await tester.pumpAndSettle();

      // Assert
      verify(() => reorder(5, 1, [2, 1])).called(1);
      expect(find.text('تم حفظ الترتيب'), findsNothing);
    });

    testWidgets('close dialog shows the incomplete count', (tester) async {
      // Arrange
      await open(
        tester,
        permissions: manager,
        active: schedule(entries: [entry(1, completed: true), entry(2), entry(3)]),
      );
      await openMenu(tester);

      // Act
      await tester.tap(find.text('إغلاق الجدول'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('إغلاق الجدول #012؟'), findsOneWidget);
      expect(find.text('2 طلبية غير مكتملة ستخرج من الجدول وتبقى على حالتها.'), findsOneWidget);
      verifyNever(() => closeUc(any(), any()));
    });

    testWidgets('close dialog says all complete when none is left', (tester) async {
      // Arrange
      await open(
        tester,
        permissions: manager,
        active: schedule(entries: [entry(1, completed: true)]),
      );
      await openMenu(tester);

      // Act
      await tester.tap(find.text('إغلاق الجدول'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('كل الطلبيات مكتملة.'), findsOneWidget);
    });

    testWidgets('confirming close shows the toast and the no-active screen', (tester) async {
      // Arrange
      await open(tester, permissions: manager, active: schedule());
      when(
        () => closeUc(5, 1),
      ).thenAnswer((_) async => Right(schedule(status: PrintScheduleStatus.closed)));
      await openMenu(tester);
      await tester.tap(find.text('إغلاق الجدول'));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('تأكيد'));
      await tester.pumpAndSettle();

      // Assert
      verify(() => closeUc(5, 1)).called(1);
      expect(find.text('تم إغلاق الجدول'), findsOneWidget);
      expect(find.text('لا يوجد جدول نشط'), findsOneWidget);
      await drainToast(tester);
    });

    testWidgets('the close toast survives the menu being unmounted before the answer lands', (
      tester,
    ) async {
      // Arrange: a close is in flight when a live signal finds no active schedule
      await open(tester, permissions: manager, active: schedule());
      final answer = Completer<Either<Failure, PrintSchedule>>();
      when(() => closeUc(5, 1)).thenAnswer((_) => answer.future);
      await openMenu(tester);
      await tester.tap(find.text('إغلاق الجدول'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تأكيد'));
      await tester.pump();
      when(() => getActive()).thenAnswer((_) async => const Right<Failure, PrintSchedule?>(null));

      // Act: the screen empties and its menu goes, then the answer lands
      signals.add(null);
      await tester.pump();
      answer.complete(Right(schedule(status: PrintScheduleStatus.closed)));
      await tester.pump();

      // Assert
      expect(find.byKey(const ValueKey('schedule-menu')), findsNothing);
      expect(find.text('تم إغلاق الجدول'), findsOneWidget);
      await drainToast(tester);
    });

    testWidgets('roll-over replaces the screen with the new schedule', (tester) async {
      // Arrange: one carried, one that left the press road
      await open(
        tester,
        permissions: manager,
        active: schedule(
          entries: [
            entry(1),
            entry(2, status: OrderStatus.designing),
          ],
        ),
      );
      when(
        () => rollOver(5, 1, <int>[]),
      ).thenAnswer((_) async => Right(schedule(id: 6, number: 13, entries: [entry(1)])));
      await openMenu(tester);

      // Act
      await tester.tap(find.text('جدول جديد وترحيل المتبقي'));
      await tester.pumpAndSettle();

      // Assert: the shared dialog, with its two counts
      expect(
        find.textContaining('ستُرحّل 1 طلبية غير مكتملة إلى الجدول الجديد بنفس ترتيبها.'),
        findsOneWidget,
      );
      expect(find.textContaining('1 طلبية خرجت من مسار الطباعة لن تُرحّل.'), findsOneWidget);

      await tester.tap(find.text('تأكيد'));
      await tester.pumpAndSettle();
      verify(() => rollOver(5, 1, <int>[])).called(1);
      expect(find.text('جدول الطباعة #013'), findsOneWidget);
      expect(find.text('تم إنشاء جدول جديد وترحيل المتبقي'), findsOneWidget);
      await drainToast(tester);
    });
  });
}
