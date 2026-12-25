import 'package:dartz/dartz.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/presentation/viewmodel/purchase_order_detail_cubit.dart';
import 'package:dayaa/features/purchase_orders/presentation/widgets/purchase_order_returns.dart';
import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository.dart';
import 'package:dayaa/features/purchase_orders/usecases/purchase_order_usecases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// What was handed back, on the order's screen: taking a return back, and the list of returns.
///
/// Arrange - Act - Assert throughout.
class _MockPurchaseOrderRepository extends Mock
    implements PurchaseOrderRepository {}

void main() {
  const order = PurchaseOrder(
    id: 7,
    vendorId: 3,
    status: PurchaseOrderStatus.completed,
    statusLabel: 'مكتمل',
    orderDate: '2026-12-01',
    canReturn: true,
  );

  group('the cubit', () {
    late _MockPurchaseOrderRepository repository;
    late PurchaseOrderDetailCubit cubit;

    setUp(() {
      repository = _MockPurchaseOrderRepository();
      cubit = PurchaseOrderDetailCubit(
        purchaseOrderId: 7,
        getOrder: GetPurchaseOrder(repository),
        changeStatus: ChangePurchaseOrderStatus(repository),
        receiveArrival: ReceivePurchaseOrderArrival(repository),
        reverseReceiptUseCase: ReverseReceipt(repository),
        refundCostUseCase: RefundCost(repository),
        reverseCostRefundUseCase: ReverseCostRefund(repository),
        reverseReturnUseCase: ReverseReturn(repository),
      );
      when(
        () => repository.purchaseOrder(7),
      ).thenAnswer((_) async => const Right(order));
    });

    tearDown(() => cubit.close());

    test('taking a return back re-reads the order', () async {
      // Arrange
      await cubit.load();
      when(
        () => repository.reverseReturn(7, 9, reason: 'سُجّل بالخطأ'),
      ).thenAnswer((_) async => const Right(order));

      // Act
      final failure = await cubit.reverseReturn(9, reason: 'سُجّل بالخطأ');

      // Assert
      expect(failure, isNull);
      verify(() => repository.purchaseOrder(7)).called(2);
    });
  });

  group('the returns list', () {
    Widget host(
      PurchaseOrder order, {
      required void Function(PurchaseOrderReturn) onReverse,
    }) => ScreenUtilInit(
      designSize: const Size(430, 932),
      builder: (_, _) => MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: SingleChildScrollView(
              child: PurchaseOrderReturnsSection(
                order: order,
                canReverse: true,
                onReverse: (r) async => onReverse(r),
              ),
            ),
          ),
        ),
      ),
    );

    const standing = PurchaseOrderReturn(
      id: 9,
      refundMode: 'item_price',
      refundModeLabel: 'سعر الصنف',
      refundAmount: '200.00',
      lostValue: '60.00',
      reason: 'لون الطباعة خطأ',
      recordedByName: 'سالم',
      items: [
        PurchaseOrderReturnLine(
          purchaseOrderItemId: 41,
          stockItemId: 5,
          stockItemName: 'كيس 30×40',
          quantity: '20.000',
          refundAmount: '200.00',
        ),
      ],
    );

    testWidgets('shows a standing return with its refund, loss and reason', (
      tester,
    ) async {
      // Act
      await tester.pumpWidget(
        host(order.copyWith(returns: const [standing]), onReverse: (_) {}),
      );

      // Assert
      expect(find.textContaining('لون الطباعة خطأ'), findsOneWidget);
      expect(find.textContaining('200'), findsWidgets);
      expect(find.textContaining('60'), findsOneWidget);
      expect(find.textContaining('كيس 30×40'), findsOneWidget);
      expect(find.byKey(const ValueKey('return-reverse-9')), findsOneWidget);
    });

    testWidgets('says who took the loss on the fund goods, when there was one', (
      tester,
    ) async {
      // Arrange
      final onCompany = standing.copyWith(
        lossBorneByLabel: 'الشركة',
        fundLostValue: '60.00',
      );

      // Act and assert — a loss the company took
      await tester.pumpWidget(
        host(order.copyWith(returns: [onCompany]), onReverse: (_) {}),
      );
      expect(
        find.textContaining('خسارة بضاعة الصندوق على الشركة'),
        findsOneWidget,
      );

      // Act and assert — the loss was all on the company's own goods
      await tester.pumpWidget(
        host(
          order.copyWith(returns: [onCompany.copyWith(fundLostValue: '0.00')]),
          onReverse: (_) {},
        ),
      );
      expect(find.textContaining('خسارة بضاعة الصندوق'), findsNothing);

      // Act and assert — none of the fund's goods in it
      await tester.pumpWidget(
        host(order.copyWith(returns: const [standing]), onReverse: (_) {}),
      );
      expect(find.textContaining('خسارة بضاعة الصندوق'), findsNothing);
    });

    testWidgets('a reversed return cannot be reversed again', (tester) async {
      // Arrange
      final reversed = standing.copyWith(
        isReversed: true,
        reversalReason: 'خطأ',
      );

      // Act
      await tester.pumpWidget(
        host(order.copyWith(returns: [reversed]), onReverse: (_) {}),
      );

      // Assert
      expect(find.byKey(const ValueKey('return-reverse-9')), findsNothing);
    });

    testWidgets('draws nothing when there are no returns', (tester) async {
      // Act
      await tester.pumpWidget(host(order, onReverse: (_) {}));

      // Assert
      expect(find.byType(Card), findsNothing);
      expect(find.text('المرتجعات'), findsNothing);
    });

    testWidgets('tapping reverse hands the return back', (tester) async {
      // Arrange
      PurchaseOrderReturn? asked;
      await tester.pumpWidget(
        host(
          order.copyWith(returns: const [standing]),
          onReverse: (r) => asked = r,
        ),
      );

      // Act
      await tester.tap(find.byKey(const ValueKey('return-reverse-9')));
      await tester.pump();

      // Assert
      expect(asked?.id, 9);
    });
  });
}
