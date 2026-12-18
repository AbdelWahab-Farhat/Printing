import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_card.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule_tag.dart';
import 'package:dayaa/features/print_schedule/presentation/widgets/print_schedule_tag_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// The schedule tag on an order card: "Schedule 024 · #2", drawn only for a tagged order and a
/// reader who may open the schedule.
///
/// Arrange - Act - Assert throughout.
void main() {
  const tag = PrintScheduleTag(id: 5, number: 24, position: 2);

  Order order({PrintScheduleTag? printSchedule}) => Order(
    id: 1,
    code: 'INV-1',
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
    printSchedule: printSchedule,
  );

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    List<String> permissions = const [],
  }) async {
    await Injector.reset();
    sl.registerSingleton<Session>(
      Session()
        ..adopt(AuthUser(id: 1, name: 'عبدالوهاب', phone: '0911234567', permissions: permissions)),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
  }

  tearDown(Injector.reset);

  testWidgets('chip text is جدول 024 · #2', (tester) async {
    // Arrange / Act
    await pump(tester, const PrintScheduleTagChip(tag));

    // Assert
    expect(find.text('جدول 024 · #2'), findsOneWidget);
  });

  testWidgets('OrderCard draws the chip only when tagged and allowed', (tester) async {
    // Tagged and allowed: drawn.
    await pump(
      tester,
      OrderCard(order: order(printSchedule: tag)),
      permissions: const ['print_schedule.view'],
    );
    expect(find.text('جدول 024 · #2'), findsOneWidget);

    // The schedule screen turns it off.
    await pump(
      tester,
      OrderCard(order: order(printSchedule: tag), showScheduleTag: false),
      permissions: const ['print_schedule.view'],
    );
    expect(find.text('جدول 024 · #2'), findsNothing);

    // Tagged, not allowed.
    await pump(tester, OrderCard(order: order(printSchedule: tag)));
    expect(find.text('جدول 024 · #2'), findsNothing);

    // Allowed, not tagged.
    await pump(tester, OrderCard(order: order()), permissions: const ['print_schedule.manage']);
    expect(find.textContaining('جدول'), findsNothing);
  });

  testWidgets('tapping the chip opens the active schedule, not the tagged id', (tester) async {
    // Arrange: tags exist only for the active schedule, so the screen must follow the active one.
    // Opening by id would keep showing a schedule that was rolled over or closed meanwhile.
    final opened = <String>[];
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: PrintScheduleTagChip(tag)),
        ),
        GoRoute(
          path: Routes.printSchedule,
          builder: (_, state) {
            opened.add(state.uri.path);

            return const Scaffold(body: Text('active schedule'));
          },
        ),
        GoRoute(
          path: Routes.printScheduleDetailPath,
          builder: (_, state) {
            opened.add(state.uri.path);

            return const Scaffold(body: Text('schedule by id'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp.router(routerConfig: router),
      ),
    );

    // Act
    await tester.tap(find.text('جدول 024 · #2'));
    await tester.pumpAndSettle();

    // Assert
    expect(opened, [Routes.printSchedule]);
    expect(find.text('active schedule'), findsOneWidget);
  });
}
