import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/past_print_schedules_cubit.dart';
import 'package:dayaa/features/print_schedule/presentation/views/past_print_schedules_page.dart';
import 'package:dayaa/features/print_schedule/presentation/widgets/print_schedule_entry_tile.dart';
import 'package:dayaa/features/print_schedule/usecases/print_schedule.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetPast extends Mock implements GetPastPrintSchedules {}

/// The list of closed schedules and the frozen rows inside one.
///
/// Arrange - Act - Assert throughout.
void main() {
  PrintSchedule closed(
    int id, {
    int carriedOver = 0,
    double ordersPercent = 75,
    double bagsPercent = 60,
  }) => PrintSchedule(
    id: id,
    number: id,
    status: PrintScheduleStatus.closed,
    version: 3,
    openedAt: DateTime(2026, 12, 10, 9),
    closedAt: DateTime(2026, 12, 14, 18),
    figures: PrintScheduleFigures(
      ordersTotal: 8,
      ordersCompleted: 6,
      ordersRemaining: 2,
      ordersPercent: ordersPercent,
      bagsTotal: '12500.000',
      bagsPrinted: '7500.000',
      bagsRemaining: '5000.000',
      bagsPercent: bagsPercent,
      kilosTotal: '0.000',
      kilosPrinted: '0.000',
      carriedOver: carriedOver,
    ),
  );

  Paginated<PrintSchedule> page(List<PrintSchedule> items) => Paginated<PrintSchedule>(
    items: items,
    meta: PageMeta(currentPage: 1, perPage: 15, lastPage: 1, total: items.length),
  );

  late _MockGetPast getPast;

  Future<void> open(WidgetTester tester, List<PrintSchedule> items) async {
    await Injector.reset();
    getPast = _MockGetPast();
    when(() => getPast(page: any(named: 'page'))).thenAnswer((_) async => Right(page(items)));

    sl.registerFactory<PastPrintSchedulesCubit>(() => PastPrintSchedulesCubit(getPast: getPast));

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
              GoRoute(path: '/', builder: (_, _) => const PastPrintSchedulesPage()),
              GoRoute(
                path: Routes.printScheduleDetailPath,
                builder: (_, state) => Scaffold(body: Text('detail ${state.pathParameters['id']}')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  tearDown(Injector.reset);

  testWidgets('lists newest first with both percents', (tester) async {
    // Arrange / Act
    await open(tester, [
      closed(24, ordersPercent: 28.6, bagsPercent: 60),
      closed(23, ordersPercent: 100, bagsPercent: 98),
    ]);

    // Assert
    expect(find.text('#024'), findsOneWidget);
    expect(find.text('#023'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('#024')).dy,
      lessThan(tester.getTopLeft(find.text('#023')).dy),
    );
    expect(find.text('8 طلبيات · 12,500 كيس'), findsWidgets);
    expect(find.text('الطلبات 28.6% · الأكياس 60%'), findsOneWidget);
    expect(find.textContaining('10 ديسمبر 2026'), findsWidgets);
    expect(find.textContaining('14 ديسمبر 2026'), findsWidgets);
  });

  testWidgets('carried count hidden when 0', (tester) async {
    // Arrange / Act
    await open(tester, [closed(24, carriedOver: 3), closed(23)]);

    // Assert
    expect(find.text('رُحّل 3'), findsOneWidget);
    expect(find.textContaining('رُحّل'), findsOneWidget);
  });

  testWidgets('tapping a row opens that schedule', (tester) async {
    // Arrange
    await open(tester, [closed(24)]);

    // Act
    await tester.tap(find.text('#024'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('detail 24'), findsOneWidget);
  });

  testWidgets('shows an empty message when nothing was closed', (tester) async {
    // Arrange / Act
    await open(tester, const []);

    // Assert
    expect(find.text('لا توجد جداول سابقة'), findsOneWidget);
  });

  group('a closed schedule\'s entry', () {
    Future<void> pumpTile(WidgetTester tester, PrintScheduleEntry entry) => tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp(
          home: Scaffold(
            body: PrintScheduleEntryTile(
              entry: entry,
              unfolded: false,
              onToggle: () {},
              onOpenOrder: () {},
            ),
          ),
        ),
      ),
    );

    PrintScheduleEntry entry({required bool carriedOver}) => PrintScheduleEntry(
      id: 1,
      position: 1,
      orderId: 10,
      orderCode: 'INV-1',
      status: OrderStatus.printing,
      bags: '500.000',
      carriedOver: carriedOver,
    );

    testWidgets('opening one shows frozen statuses and no admin tools', (tester) async {
      // Arrange / Act
      await pumpTile(tester, entry(carriedOver: true));

      // Assert
      expect(find.text(OrderStatus.printing.label), findsOneWidget);
      expect(find.text('رُحّلت'), findsOneWidget);
      expect(find.byKey(const ValueKey('remove-entry-1')), findsNothing);
      expect(find.byKey(const ValueKey('drag-handle-1')), findsNothing);
    });

    testWidgets('an entry that was not carried says nothing about it', (tester) async {
      // Arrange / Act
      await pumpTile(tester, entry(carriedOver: false));

      // Assert
      expect(find.text('رُحّلت'), findsNothing);
    });
  });
}
