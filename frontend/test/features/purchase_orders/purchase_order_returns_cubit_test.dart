import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';
import 'package:dayaa/features/purchase_orders/presentation/viewmodel/purchase_order_detail_cubit.dart';
import 'package:dayaa/features/purchase_orders/presentation/widgets/purchase_order_returns.dart';
import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository.dart';
import 'package:dayaa/features/purchase_orders/usecases/purchase_order_usecases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// Handing goods back from the order's screen: the cubit's writes and the list of what was returned.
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
  const refusal = Failure.server(
    message: 'لا يوجد ما يكفي للإرجاع',
    statusCode: 422,
  );

  group('the cubit', () {
    late _MockPurchaseOrderRepository repository;
    late PurchaseOrderDetailCubit cubit;

    setUpAll(() => registerFallbackValue(<ReturnedLine>[]));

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
        getReturnables: GetReturnables(repository),
        returnToVendorUseCase: ReturnToVendor(repository),
        reverseReturnUseCase: ReverseReturn(repository),
      );
      when(
        () => repository.purchaseOrder(7),
      ).thenAnswer((_) async => const Right(order));
    });

    tearDown(() => cubit.close());

    void stubReturn(Either<Failure, PurchaseOrder> answer) {
      when(
        () => repository.createReturn(
          7,
          warehouseId: 3,
          lines: any(named: 'lines'),
          refundMode: 'item_price',
          amount: any(named: 'amount'),
          reason: 'لون خطأ',
          clientToken: 'token-1',
        ),
      ).thenAnswer((_) async => answer);
    }

    Future<Failure?> giveBack() => cubit.returnToVendor(
      warehouseId: 3,
      quantities: const {41: '20'},
      refundMode: 'item_price',
      reason: 'لون خطأ',
      clientToken: 'token-1',
    );

    test('a return re-reads the order', () async {
      // Arrange
      await cubit.load();
      stubReturn(const Right(order));

      // Act
      final failure = await giveBack();

      // Assert
      expect(failure, isNull);
      verify(() => repository.purchaseOrder(7)).called(2);
    });

    test('a refusal is handed back and the order stays on screen', () async {
      // Arrange
      await cubit.load();
      stubReturn(const Left(refusal));

      // Act
      final failure = await giveBack();

      // Assert
      expect(failure, refusal);
      expect(cubit.state.isWorking, isFalse);
      expect(cubit.state.order, order);
      verify(() => repository.purchaseOrder(7)).called(1);
    });

    test('reading what is returnable changes nothing on screen', () async {
      // Arrange
      await cubit.load();
      when(() => repository.returnables(7)).thenAnswer(
        (_) async => const Right(PurchaseOrderReturnables(refundCap: '10.00')),
      );

      // Act
      final result = await cubit.returnables();

      // Assert
      expect(result.getOrElse(() => throw StateError('no')).refundCap, '10.00');
      verify(() => repository.purchaseOrder(7)).called(1);
    });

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
