import 'dart:async';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/order_bundles/models/bundle_hand_back.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_detail_cubit.dart';
import 'package:dayaa/features/orders/presentation/views/order_detail_page.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/usecases/archive_order.dart';
import 'package:dayaa/features/orders/usecases/confirm_deposit_receipt.dart';
import 'package:dayaa/features/orders/usecases/confirm_ready_message.dart';
import 'package:dayaa/features/orders/usecases/get_order.dart';
import 'package:dayaa/features/orders/usecases/manage_order_designs.dart';
import 'package:dayaa/features/orders/usecases/undo_order_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockOrderRepository extends Mock implements OrderRepository {}

/// List → order → its bundle, and back twice before the order's own re-read has answered: what
/// the order screen tells the list then.
void main() {
  const g7 = OrderBundleRef(id: 7, code: 'G7', ordersCount: 2);

  Order order({OrderStatus status = OrderStatus.ready, OrderBundleRef? bundle = g7}) => Order(
    id: 55,
    code: '55',
    status: status,
    statusLabel: status.label,
    isFinal: false,
    customerId: 10,
    cityId: 1,
    designSource: 'none',
    cityName: 'طرابلس',
    fulfilmentTypeLabel: 'توصيل',
    isOfficePickup: false,
    designSourceLabel: 'بدون تصميم',
    itemsTotal: '110.00',
    designFee: '0.00',
    deliveryPrice: '15.00',
    discount: '0.00',
    grandTotal: '125.00',
    bundle: bundle,
  );

  OrderBundle bundleOf(List<Order> orders) => OrderBundle(
    id: 7,
    code: 'G7',
    customerId: 10,
    ordersCount: orders.length,
    totals: const OrderBundleTotals(
      grandTotal: '0.00',
      paidAmount: '0.00',
      remainingAmount: '0.00',
    ),
    orders: orders,
  );

  tearDown(Injector.reset);

  /// Goes there and back with the bundle page handing over [back], the re-read answering
  /// [reread], and answers with what reached the list.
  Future<Order?> trip(
    WidgetTester tester, {
    required BundleHandBack back,
    Future<Either<Failure, Order>>? reread,
  }) async {
    await Injector.reset();
    final repository = _MockOrderRepository();
    when(() => repository.order(55)).thenAnswer((_) async => Right(order()));
    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          const AuthUser(id: 1, name: 'x', phone: '0911234567', permissions: ['orders.view']),
        ),
      )
      ..registerFactoryParam<OrderDetailCubit, int, void>(
        (orderId, _) => OrderDetailCubit(
          orderId: orderId,
          getOrder: GetOrder(repository),
          addDesign: AddOrderDesign(repository),
          reviewDesign: ReviewOrderDesign(repository),
          previewStatusUndo: PreviewStatusUndo(repository),
          undoOrderStatus: UndoOrderStatus(repository),
          deleteOrder: DeleteOrder(repository),
          restoreOrder: RestoreOrder(repository),
          confirmReadyMessage: ConfirmReadyMessage(repository),
          confirmReturnMessage: ConfirmReturnMessage(repository),
          confirmVendorMessage: ConfirmVendorMessage(repository),
          confirmDepositReceipt: ConfirmDepositReceipt(repository),
        ),
      );

    Order? answer;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async => answer = await context.pushForResult<Order>('/orders/55'),
              child: const Text('list'),
            ),
          ),
        ),
        GoRoute(path: '/orders/:id', builder: (_, _) => const OrderDetailPage(orderId: 55)),
        GoRoute(
          path: '/order-bundles/:id',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context
                ..handBack(back)
                ..pop(),
              child: const Text('bundle page'),
            ),
          ),
        ),
      ],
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
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('list'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('مجموعة G7'));
    await tester.tap(find.text('مجموعة G7'));
    await tester.pumpAndSettle();

    when(
      () => repository.order(55),
    ).thenAnswer((_) => reread ?? Completer<Either<Failure, Order>>().future);
    await tester.tap(find.text('bundle page'));
    await tester.pumpAndSettle();
    // A refusal's own snackbar timer.
    if (reread != null) await tester.pump(const Duration(seconds: 6));
    router.pop();
    await tester.pumpAndSettle();

    return answer;
  }

  testWidgets('the order as the bundle page last had it', (tester) async {
    final delivered = order(status: OrderStatus.delivered);

    expect(await trip(tester, back: BundleHandBack(bundleOf([delivered]))), delivered);
  });

  testWidgets('no bundle once it was taken out, or the bundle deleted', (tester) async {
    expect(await trip(tester, back: BundleHandBack(bundleOf(const []))), order(bundle: null));
    expect(await trip(tester, back: const BundleHandBack(null)), order(bundle: null));
  });

  // Without its bundle the row no longer matches the list's, which is what makes the list ask.
  testWidgets('no bundle when the bundle page itself did not know', (tester) async {
    final answer = await trip(tester, back: BundleHandBack(bundleOf([order()]), stale: true));

    expect(answer, order(bundle: null));
  });

  testWidgets('a refused re-read does not put the old order back over it', (tester) async {
    final delivered = order(status: OrderStatus.delivered);

    final answer = await trip(
      tester,
      back: BundleHandBack(bundleOf([delivered])),
      reread: Future.value(const Left(Failure.server(message: 'تعذّر الاتصال'))),
    );

    expect(answer, delivered);
  });
}
