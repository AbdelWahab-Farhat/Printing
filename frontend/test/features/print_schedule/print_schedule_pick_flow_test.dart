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
import 'package:dayaa/features/orders/presentation/widgets/order_card.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_cubit.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_pick_cubit.dart';
import 'package:dayaa/features/print_schedule/presentation/views/print_schedule_page.dart';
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

class _MockGet extends Mock implements GetPrintSchedule {}

class _MockWatch extends Mock implements WatchPrintSchedule {}

class _MockResumed extends Mock implements PrintScheduleLiveResumed {}

class _MockRemove extends Mock implements RemovePrintScheduleEntry {}

class _MockReorder extends Mock implements ReorderPrintSchedule {}

class _MockRollOver extends Mock implements RollOverPrintSchedule {}

class _MockClose extends Mock implements ClosePrintSchedule {}

class _MockCreate extends Mock implements CreatePrintSchedule {}

class _MockAdd extends Mock implements AddOrdersToPrintSchedule {}

Order _order(int id) => Order(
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
);

PrintSchedule _schedule(int orders) => PrintSchedule(
  id: 5,
  number: 12,
  status: PrintScheduleStatus.active,
  version: orders,
  figures: PrintScheduleFigures(
    ordersTotal: orders,
    ordersCompleted: 0,
    ordersRemaining: orders,
    ordersPercent: 0,
    bagsTotal: '${orders * 100}.000',
    bagsPrinted: '0.000',
    bagsRemaining: '${orders * 100}.000',
    bagsPercent: 0,
    kilosTotal: '0.000',
    kilosPrinted: '0.000',
  ),
  entries: [
    for (var id = 1; id <= orders; id++)
      PrintScheduleEntry(id: id, position: id, orderId: id, status: OrderStatus.printing),
  ],
);

/// The schedule screen and the pick page it opens, wired together.
///
/// The pick page leaves a screen its opener is awaiting, so it must pop and let the opener
/// refresh; a replacement would leave the old schedule page under the new one.
///
/// Arrange - Act - Assert throughout.
void main() {
  late _MockActive getActive;
  late _MockCreate create;
  late _MockAdd add;

  Future<void> open(WidgetTester tester, {required PrintSchedule? active}) async {
    await Injector.reset();
    getActive = _MockActive();
    create = _MockCreate();
    add = _MockAdd();
    final candidates = _MockCandidates();
    final watch = _MockWatch();
    final resumed = _MockResumed();
    final signals = StreamController<void>.broadcast();
    addTearDown(signals.close);

    when(() => getActive()).thenAnswer((_) async => Right<Failure, PrintSchedule?>(active));
    when(() => watch()).thenAnswer((_) => signals.stream);
    when(() => resumed()).thenAnswer((_) => const Stream<void>.empty());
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
      ..registerFactoryParam<PrintScheduleCubit, int?, void>(
        (id, _) => PrintScheduleCubit(
          id: id,
          getActive: getActive,
          getSchedule: _MockGet(),
          watch: watch,
          liveResumed: resumed,
          removeEntry: _MockRemove(),
          reorder: _MockReorder(),
          rollOverSchedule: _MockRollOver(),
          closeSchedule: _MockClose(),
        ),
      )
      ..registerFactoryParam<PrintSchedulePickCubit, PickSource, void>(
        (source, _) => PrintSchedulePickCubit(
          source: source,
          getCandidates: candidates,
          getActive: getActive,
          create: create,
          add: add,
          rollOver: _MockRollOver(),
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
            initialLocation: '/start',
            routes: [
              GoRoute(
                path: '/start',
                builder: (context, _) => Scaffold(
                  body: TextButton(
                    onPressed: () => context.push(Routes.printSchedule),
                    child: const Text('start'),
                  ),
                ),
              ),
              GoRoute(path: Routes.printSchedule, builder: (_, _) => const PrintSchedulePage()),
              GoRoute(
                path: Routes.printSchedulePick,
                builder: (_, state) => PrintSchedulePickPage(
                  source: state.extra as PickSource? ?? PickSource.readyToPrint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('start'));
    await tester.pumpAndSettle();
  }

  Future<void> tickFirstAndPress(WidgetTester tester, String button) async {
    final card = find.byType(OrderCard).first;
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await tester.pump();
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  }

  tearDown(Injector.reset);

  testWidgets('creating from the empty schedule screen leaves one fresh schedule page', (
    tester,
  ) async {
    // Arrange
    await open(tester, active: null);
    expect(find.text('لا يوجد جدول نشط'), findsOneWidget);
    // The server holds the new schedule only once the write has gone through.
    when(() => create(any())).thenAnswer((_) async {
      when(() => getActive()).thenAnswer((_) async => Right<Failure, PrintSchedule?>(_schedule(1)));

      return Right(_schedule(1));
    });

    // Act
    await tester.tap(find.text('إنشاء جدول الطباعة'));
    await tester.pumpAndSettle();
    await tickFirstAndPress(tester, 'إنشاء جدول الطباعة');

    // Assert: one schedule page, showing the new data, and back leaves the schedule.
    expect(find.byType(PrintSchedulePage), findsOneWidget);
    expect(find.text('لا يوجد جدول نشط'), findsNothing);
    expect(find.text('1 طلبيات · 100 كيس'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PrintSchedulePage), findsNothing);
    expect(find.text('start'), findsOneWidget);
  });

  testWidgets('adding from the schedule screen leaves one refreshed schedule page', (tester) async {
    // Arrange
    await open(tester, active: _schedule(1));
    expect(find.text('1 طلبيات · 100 كيس'), findsOneWidget);
    when(() => add(any(), any(), any())).thenAnswer((_) async {
      when(() => getActive()).thenAnswer((_) async => Right<Failure, PrintSchedule?>(_schedule(2)));

      return Right(_schedule(2));
    });

    // Act
    await tester.tap(find.text('إضافة طلبات'));
    await tester.pumpAndSettle();
    await tickFirstAndPress(tester, 'إضافة إلى الجدول');

    // Assert
    expect(find.byType(PrintSchedulePage), findsOneWidget);
    expect(find.text('2 طلبيات · 200 كيس'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PrintSchedulePage), findsNothing);
    expect(find.text('start'), findsOneWidget);
  });
}
