import 'dart:async';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/presentation/widgets/print_schedule_home_card.dart';
import 'package:dayaa/features/print_schedule/usecases/print_schedule.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetActive extends Mock implements GetActivePrintSchedule {}

class _MockWatch extends Mock implements WatchPrintSchedule {}

class _MockResumed extends Mock implements PrintScheduleLiveResumed {}

/// The home card: the active schedule's number and two mini bars, or the empty line.
///
/// Arrange - Act - Assert throughout.
void main() {
  PrintSchedule schedule({double ordersPercent = 50, double bagsPercent = 40}) => PrintSchedule(
    id: 5,
    number: 12,
    status: PrintScheduleStatus.active,
    version: 1,
    figures: PrintScheduleFigures(
      ordersTotal: 2,
      ordersCompleted: 1,
      ordersRemaining: 1,
      ordersPercent: ordersPercent,
      bagsTotal: '2000.000',
      bagsPrinted: '800.000',
      bagsRemaining: '1200.000',
      bagsPercent: bagsPercent,
      kilosTotal: '0.000',
      kilosPrinted: '0.000',
    ),
  );

  late _MockGetActive getActive;
  late StreamController<void> signals;
  late StreamController<void> resumed;
  final cardKey = GlobalKey<PrintScheduleHomeCardState>();

  Future<void> open(
    WidgetTester tester, {
    PrintSchedule? active,
    List<String> permissions = const ['print_schedule.view'],
  }) async {
    await Injector.reset();

    getActive = _MockGetActive();
    final watch = _MockWatch();
    final live = _MockResumed();
    signals = StreamController<void>.broadcast();
    resumed = StreamController<void>.broadcast();
    when(() => live()).thenAnswer((_) => resumed.stream);
    when(() => getActive()).thenAnswer((_) async => Right<Failure, PrintSchedule?>(active));
    when(() => watch()).thenAnswer((_) => signals.stream);

    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          AuthUser(id: 1, name: 'عبدالوهاب', phone: '0911234567', permissions: permissions),
        ),
      )
      ..registerSingleton<GetActivePrintSchedule>(getActive)
      ..registerSingleton<WatchPrintSchedule>(watch)
      ..registerSingleton<PrintScheduleLiveResumed>(live);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp.router(
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => Scaffold(body: PrintScheduleHomeCard(key: cardKey)),
              ),
              GoRoute(
                path: Routes.printSchedule,
                builder: (_, _) => const Scaffold(body: Text('schedule page')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  tearDown(() async {
    await signals.close();
    await resumed.close();
    await Injector.reset();
  });

  testWidgets('hidden without either permission', (tester) async {
    // Arrange / Act
    await open(tester, active: schedule(), permissions: const []);

    // Assert
    expect(find.textContaining('جدول الطباعة'), findsNothing);
    verifyNever(() => getActive());
  });

  testWidgets('shows the number and both percents', (tester) async {
    // Arrange / Act
    await open(tester, active: schedule());

    // Assert
    expect(find.text('جدول الطباعة #012'), findsOneWidget);
    expect(find.text('نشط'), findsOneWidget);
    expect(find.text('الطلبات 50%'), findsOneWidget);
    expect(find.text('الأكياس 40%'), findsOneWidget);
  });

  testWidgets('empty state text', (tester) async {
    // Arrange / Act
    await open(tester);

    // Assert
    expect(find.text('لا يوجد جدول نشط'), findsOneWidget);
  });

  testWidgets('tap opens the schedule', (tester) async {
    // Arrange
    await open(tester, active: schedule());

    // Act
    await tester.tap(find.text('جدول الطباعة #012'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('schedule page'), findsOneWidget);
  });

  testWidgets('a signal refreshes the figures without a loading flash', (tester) async {
    // Arrange
    await open(tester, active: schedule());
    when(
      () => getActive(),
    ).thenAnswer((_) async => Right<Failure, PrintSchedule?>(schedule(ordersPercent: 75)));

    // Act
    signals.add(null);
    await tester.pump();

    // Assert: the old figures stay up until the new ones land.
    expect(find.text('الطلبات 50%'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('الطلبات 75%'), findsOneWidget);
  });

  testWidgets('a resume event refetches without a loading flash', (tester) async {
    // Arrange
    await open(tester, active: schedule());
    when(
      () => getActive(),
    ).thenAnswer((_) async => Right<Failure, PrintSchedule?>(schedule(bagsPercent: 90)));

    // Act
    resumed.add(null);
    await tester.pump();

    // Assert
    expect(find.text('الأكياس 40%'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('الأكياس 90%'), findsOneWidget);
  });

  testWidgets('refresh() reads again, as the home pull-to-refresh does', (tester) async {
    // Arrange
    await open(tester, active: schedule());
    when(
      () => getActive(),
    ).thenAnswer((_) async => Right<Failure, PrintSchedule?>(schedule(ordersPercent: 60)));

    // Act
    await cardKey.currentState!.refresh();
    await tester.pump();

    // Assert
    expect(find.text('الطلبات 60%'), findsOneWidget);
  });

  testWidgets('coming back from another page reads the figures again', (tester) async {
    // Arrange: no signal arrives, as when the live connection is down.
    await open(tester, active: schedule());
    await tester.tap(find.text('جدول الطباعة #012'));
    await tester.pumpAndSettle();
    when(
      () => getActive(),
    ).thenAnswer((_) async => Right<Failure, PrintSchedule?>(schedule(ordersPercent: 75)));

    // Act
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('الطلبات 75%'), findsOneWidget);
  });

  testWidgets('coming back to the home tab reads the figures again', (tester) async {
    // Arrange: a hidden tab stays mounted with its tickers off, which is what go_router does.
    await open(tester, active: schedule());
    final onTab = ValueNotifier<bool>(true);
    addTearDown(onTab.dispose);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp(
          home: ValueListenableBuilder<bool>(
            valueListenable: onTab,
            builder: (_, on, child) => TickerMode(enabled: on, child: child!),
            child: const Scaffold(body: PrintScheduleHomeCard()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    clearInteractions(getActive);

    // Act / Assert: leaving asks nothing, returning asks once.
    onTab.value = false;
    await tester.pumpAndSettle();
    verifyNever(() => getActive());

    onTab.value = true;
    await tester.pumpAndSettle();
    verify(() => getActive()).called(1);
  });

  testWidgets('the first showing reads once', (tester) async {
    // Arrange / Act
    await open(tester, active: schedule());

    // Assert
    verify(() => getActive()).called(1);
  });

  testWidgets('both subscriptions are cancelled on dispose', (tester) async {
    // Arrange
    await open(tester, active: schedule());
    expect(signals.hasListener, isTrue);
    expect(resumed.hasListener, isTrue);

    // Act
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    // Assert
    expect(signals.hasListener, isFalse);
    expect(resumed.hasListener, isFalse);
  });
}
