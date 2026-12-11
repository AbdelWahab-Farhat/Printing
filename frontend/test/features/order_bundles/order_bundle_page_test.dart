import 'dart:async';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/carrier/repositories/carrier_repository.dart';
import 'package:dayaa/features/carrier/usecases/lodge_order.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundle_cubit.dart';
import 'package:dayaa/features/order_bundles/presentation/views/order_bundle_page.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/usecases/get_orders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockBundleRepository extends Mock implements OrderBundleRepository {}

class _MockCarrierRepository extends Mock implements CarrierRepository {}

class _MockOrderRepository extends Mock implements OrderRepository {}

/// The bundle page: its totals, and when «إرسال معاً للنورس» is offered.
///
/// Arrange - Act - Assert throughout.
void main() {
  Order order(int id, {OrderStatus status = OrderStatus.ready}) => Order(
    id: id,
    code: '$id',
    status: status,
    statusLabel: status.label,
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

  /// The page alone, or under a router whose new-order screen is a stub to go back from when
  /// [routed].
  Future<_MockBundleRepository> open(
    WidgetTester tester,
    List<String> permissions,
    List<Order> orders, {
    bool routed = false,
  }) async {
    await Injector.reset();

    final repository = _MockBundleRepository();
    when(() => repository.getBundle(4)).thenAnswer(
      (_) async => Right(
        OrderBundle(
          id: 4,
          code: 'G4',
          customerId: 10,
          ordersCount: orders.length,
          totals: const OrderBundleTotals(
            grandTotal: '250.00',
            paidAmount: '50.00',
            remainingAmount: '200.00',
          ),
          orders: orders,
        ),
      ),
    );

    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          AuthUser(id: 1, name: 'عبدالوهاب', phone: '0911234567', permissions: permissions),
        ),
      )
      ..registerFactoryParam<OrderBundleCubit, int, void>(
        (bundleId, _) => OrderBundleCubit(
          bundleId: bundleId,
          getBundle: GetOrderBundle(repository),
          attachOrders: AttachOrdersToBundle(repository),
          detachOrder: DetachOrderFromBundle(repository),
          updateNotes: UpdateOrderBundleNotes(repository),
          deleteBundle: DeleteOrderBundle(repository),
          lodgeTogether: LodgeOrdersTogether(_MockCarrierRepository()),
          getOrders: GetOrders(_MockOrderRepository()),
        ),
      );

    const delegates = [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => routed
            ? MaterialApp.router(
                locale: const Locale('ar'),
                supportedLocales: const [Locale('ar')],
                localizationsDelegates: delegates,
                routerConfig: GoRouter(
                  routes: [
                    GoRoute(path: '/', builder: (_, _) => const OrderBundlePage(bundleId: 4)),
                    GoRoute(
                      path: Routes.newCustomerOrder(10),
                      builder: (context, state) => Scaffold(
                        body: TextButton(
                          onPressed: () => context.pop(),
                          child: Text('طلبية جديدة ${state.uri.queryParameters['bundle']}'),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : const MaterialApp(
                locale: Locale('ar'),
                supportedLocales: [Locale('ar')],
                localizationsDelegates: delegates,
                home: OrderBundlePage(bundleId: 4),
              ),
      ),
    );
    await tester.pumpAndSettle();

    return repository;
  }

  tearDown(Injector.reset);

  testWidgets('the totals render the three figures the server summed', (tester) async {
    // Arrange / Act
    await open(tester, ['orders.view'], [order(1)]);

    // Assert
    expect(find.text('250.00'.grouped), findsOneWidget);
    expect(find.text('50.00'.grouped), findsOneWidget);
    expect(find.text('200.00'.grouped), findsOneWidget);
  });

  testWidgets('without the carrier grant there is no ship button', (tester) async {
    // Arrange / Act
    await open(tester, ['orders.view'], [order(1), order(2)]);

    // Assert
    expect(find.text('إرسال معاً للنورس'), findsNothing);
  });

  testWidgets('a single ready order leaves the ship button disabled', (tester) async {
    // Arrange / Act
    await open(tester, ['orders.view', 'carrier.manage'], [order(1)]);

    // Assert
    final button = tester.widget<AppButton>(find.widgetWithText(AppButton, 'إرسال معاً للنورس'));
    expect(button.onPressed, isNull);
  });

  testWidgets('two ready orders enable it, and a printing one is named under it', (tester) async {
    // Arrange / Act
    await open(
      tester,
      ['orders.view', 'carrier.manage'],
      [order(1), order(2), order(3, status: OrderStatus.printing)],
    );

    // Assert
    final button = tester.widget<AppButton>(find.widgetWithText(AppButton, 'إرسال معاً للنورس'));
    expect(button.onPressed, isNotNull);
    expect(find.text('طلبية #3: لم تجهز بعد'), findsOneWidget);
  });

  testWidgets('without orders.manage the order-changing actions are hidden', (tester) async {
    // Arrange / Act
    await open(tester, ['orders.view'], [order(1)]);

    // Assert
    expect(find.text('إضافة طلبية جديدة'), findsNothing);
    expect(find.text('إضافة طلبيات موجودة'), findsNothing);
    expect(find.text('إزالة من المجموعة', skipOffstage: false), findsNothing);
    expect(find.byTooltip('تعديل الملاحظات'), findsNothing);
    expect(find.byTooltip('حذف المجموعة'), findsNothing);
  });

  testWidgets('with orders.manage they are offered', (tester) async {
    // Arrange / Act
    await open(tester, ['orders.view', 'orders.manage'], [order(1)]);

    // Assert
    expect(find.text('إضافة طلبية جديدة'), findsOneWidget);
    expect(find.text('إضافة طلبيات موجودة'), findsOneWidget);
    expect(find.text('إزالة من المجموعة', skipOffstage: false), findsOneWidget);
    expect(find.byTooltip('تعديل الملاحظات'), findsOneWidget);
    expect(find.byTooltip('حذف المجموعة'), findsOneWidget);
  });

  testWidgets('an order in an open parcel cannot be taken out of the bundle', (tester) async {
    // Arrange / Act — the carrier holds it with the others.
    await open(
      tester,
      ['orders.view', 'orders.manage'],
      [order(1).copyWith(nawrisParcel: const NawrisParcelRef(code: 'NW3', isOpen: true))],
    );

    // Assert
    expect(find.text('إزالة من المجموعة', skipOffstage: false), findsNothing);
  });

  testWidgets('«إزالة من المجموعة» asks first, and only a yes takes the order out', (tester) async {
    // Arrange
    final repository = await open(tester, ['orders.view', 'orders.manage'], [order(1)]);
    when(
      () => repository.detach(4, 1),
    ).thenAnswer((_) async => Completer<Either<Failure, OrderBundle>>().future);

    // Act — asked, then declined.
    final detach = find.text('إزالة من المجموعة', skipOffstage: false);
    await tester.ensureVisible(detach);
    await tester.pumpAndSettle();
    await tester.tap(detach);
    await tester.pumpAndSettle();
    expect(find.text('إزالة الطلبية من المجموعة؟'), findsOneWidget);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    // Assert
    verifyNever(() => repository.detach(any(), any()));

    // Act — asked again, then confirmed.
    await tester.tap(detach);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إزالة'));
    await tester.pump();

    // Assert
    verify(() => repository.detach(4, 1)).called(1);
  });

  testWidgets('the notes are typed in the app’s own text field', (tester) async {
    // Arrange
    await open(tester, ['orders.view', 'orders.manage'], [order(1)]);

    // Act
    await tester.tap(find.byTooltip('تعديل الملاحظات'));
    await tester.pumpAndSettle();

    // Assert
    expect(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(AppTextField)),
      findsOneWidget,
    );
  });

  testWidgets('the ship button does not spin while another move is under way', (tester) async {
    // Arrange — the notes save is left hanging, so the bundle stays busy.
    final repository = await open(
      tester,
      ['orders.view', 'orders.manage', 'carrier.manage'],
      [order(1), order(2)],
    );
    when(
      () => repository.updateNotes(4, any()),
    ).thenAnswer((_) => Completer<Either<Failure, OrderBundle>>().future);

    // Act
    await tester.tap(find.byTooltip('تعديل الملاحظات'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ملاحظة');
    await tester.tap(find.text('حفظ'));
    await tester.pump();

    // Assert — unavailable, but not claiming to ship.
    final button = tester.widget<AppButton>(find.widgetWithText(AppButton, 'إرسال معاً للنورس'));
    expect(button.isLoading, isFalse);
    expect(button.onPressed, isNull);
  });

  testWidgets('back from «إضافة طلبية جديدة» the bundle is read again, whatever came back', (
    tester,
  ) async {
    // Arrange
    final repository = await open(
      tester,
      ['orders.view', 'orders.manage'],
      [order(1)],
      routed: true,
    );

    // Act — the new-order screen is opened for this bundle, then left with no result.
    await tester.tap(find.text('إضافة طلبية جديدة'));
    await tester.pumpAndSettle();
    expect(find.text('طلبية جديدة 4'), findsOneWidget);
    await tester.tap(find.text('طلبية جديدة 4'));
    await tester.pumpAndSettle();

    // Assert — once on opening, once on coming back.
    verify(() => repository.getBundle(4)).called(2);
  });
}
