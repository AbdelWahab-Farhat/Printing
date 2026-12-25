import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/widgets/app_speed_dial.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/presentation/viewmodel/purchase_order_detail_cubit.dart';
import 'package:dayaa/features/purchase_orders/presentation/views/purchase_order_detail_page.dart';
import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository.dart';
import 'package:dayaa/features/purchase_orders/usecases/purchase_order_usecases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockPurchaseOrderRepository extends Mock implements PurchaseOrderRepository {}

/// «التراجع عن الاستلام» and «إرجاع للمورد» stand next to each other on a received order and
/// both take goods off the shelf. What is pinned here is that a person can tell them apart
/// before pressing either: a line under each name, and a different icon.
///
/// Arrange - Act - Assert.
void main() {
  tearDown(Injector.reset);

  /// A received order that may still be undone and may also be returned.
  const order = PurchaseOrder(
    id: 16,
    vendorId: 3,
    status: PurchaseOrderStatus.completed,
    statusLabel: 'مكتمل',
    orderDate: '2026-12-25',
    canReverseReceipt: true,
    canReturn: true,
  );

  late _MockPurchaseOrderRepository repository;

  /// The order's page, with its buttons fanned out. [returnPage] stands behind «إرجاع للمورد».
  Future<void> openActions(WidgetTester tester, {GoRouterWidgetBuilder? returnPage}) async {
    tester.view
      ..physicalSize = const Size(430 * 3, 932 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await Injector.reset();
    repository = _MockPurchaseOrderRepository();

    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          const AuthUser(
            id: 1,
            name: 'مدير',
            phone: '0910000000',
            permissions: ['inventory.manage', 'purchase_orders.return'],
          ),
        ),
      )
      ..registerFactoryParam<PurchaseOrderDetailCubit, int, void>(
        (id, _) => PurchaseOrderDetailCubit(
          purchaseOrderId: id,
          getOrder: GetPurchaseOrder(repository),
          changeStatus: ChangePurchaseOrderStatus(repository),
          receiveArrival: ReceivePurchaseOrderArrival(repository),
          reverseReceiptUseCase: ReverseReceipt(repository),
          refundCostUseCase: RefundCost(repository),
          reverseCostRefundUseCase: ReverseCostRefund(repository),
          reverseReturnUseCase: ReverseReturn(repository),
        ),
      );
    when(() => repository.purchaseOrder(16)).thenAnswer((_) async => const Right(order));

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const PurchaseOrderDetailPage(purchaseOrderId: 16)),
        GoRoute(
          path: Routes.purchaseOrderReturn,
          builder: returnPage ?? (_, _) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(router.dispose);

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
    await tester.tap(
      find.descendant(of: find.byType(AppSpeedDial), matching: find.byType(FloatingActionButton)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('undoing a receipt and returning goods say when to use each', (tester) async {
    // Act
    await openActions(tester);

    // Assert
    expect(find.text('التراجع عن الاستلام'), findsOneWidget);
    expect(find.text('الاستلام سُجّل بالخطأ'), findsOneWidget);
    expect(find.text('إرجاع للمورد'), findsOneWidget);
    expect(find.text('البضاعة وصلت ثم أُعيدت'), findsOneWidget);
    expect(find.byIcon(AppIcons.returnToVendor), findsOneWidget);
    expect(AppIcons.returnToVendor, isNot(AppIcons.undo));
  });

  /// Stands where the return page does: says which order it was handed, and leaves with [result].
  GoRouterWidgetBuilder leavesWith(bool? result) =>
      (context, state) => Scaffold(
        body: TextButton(
          onPressed: () => context.pop(result),
          child: Text('مرتجع ${(state.payload! as PurchaseOrder).id}'),
        ),
      );

  testWidgets('a recorded return comes back to the order, read again', (tester) async {
    // Arrange
    await openActions(tester, returnPage: leavesWith(true));

    // Act
    await tester.tap(find.text('إرجاع للمورد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مرتجع 16'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('تم تسجيل المرتجع'), findsOneWidget);
    verify(() => repository.purchaseOrder(16)).called(2);

    // The message leaves by itself; its timer must not outlive the test.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('backing out of the return page leaves the order as it was', (tester) async {
    // Arrange
    await openActions(tester, returnPage: leavesWith(null));

    // Act
    await tester.tap(find.text('إرجاع للمورد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مرتجع 16'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('تم تسجيل المرتجع'), findsNothing);
    verify(() => repository.purchaseOrder(16)).called(1);
  });
}
