import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';
import 'package:dayaa/features/purchase_orders/models/return_draft.dart';
import 'package:dayaa/features/purchase_orders/presentation/viewmodel/return_to_vendor_cubit.dart';
import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository.dart';
import 'package:dayaa/features/purchase_orders/usecases/purchase_order_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// What the «إرجاع للمورد» page reads and sends.
///
/// Arrange - Act - Assert throughout.
class _MockPurchaseOrderRepository extends Mock implements PurchaseOrderRepository {}

void main() {
  const order = PurchaseOrder(
    id: 7,
    vendorId: 3,
    status: PurchaseOrderStatus.completed,
    statusLabel: 'مكتمل',
    orderDate: '2026-12-01',
    canReturn: true,
  );
  const returnables = PurchaseOrderReturnables(refundCap: '10.00');
  const refusal = Failure.server(message: 'لا يوجد ما يكفي للإرجاع', statusCode: 422);
  const draft = ReturnDraft(
    warehouseId: 3,
    quantities: {41: '20'},
    refundMode: 'item_price',
    reason: 'لون خطأ',
    clientToken: 'token-1',
    lossBorneBy: 'company',
  );

  late _MockPurchaseOrderRepository repository;
  late ReturnToVendorCubit cubit;

  setUpAll(() => registerFallbackValue(<ReturnedLine>[]));

  setUp(() {
    repository = _MockPurchaseOrderRepository();
    cubit = ReturnToVendorCubit(
      purchaseOrderId: 7,
      getReturnables: GetReturnables(repository),
      returnToVendor: ReturnToVendor(repository),
    );
    when(() => repository.returnables(7)).thenAnswer((_) async => const Right(returnables));
  });

  tearDown(() => cubit.close());

  void stubReturn(Future<Either<Failure, PurchaseOrder>> Function() answer) {
    when(
      () => repository.createReturn(
        7,
        warehouseId: 3,
        lines: any(named: 'lines'),
        refundMode: 'item_price',
        amount: any(named: 'amount'),
        reason: 'لون خطأ',
        clientToken: 'token-1',
        lossBorneBy: 'company',
      ),
    ).thenAnswer((_) => answer());
  }

  int sends() => verify(
    () => repository.createReturn(
      7,
      warehouseId: 3,
      lines: any(named: 'lines'),
      refundMode: 'item_price',
      amount: any(named: 'amount'),
      reason: 'لون خطأ',
      clientToken: 'token-1',
      lossBorneBy: 'company',
    ),
  ).callCount;

  test('opens on what may still go back', () async {
    // Act
    await cubit.load();

    // Assert
    expect(cubit.state, const ReturnToVendorState.ready(returnables));
  });

  test('a read that failed can be tried again', () async {
    // Arrange
    final answers = <Either<Failure, PurchaseOrderReturnables>>[
      const Left(refusal),
      const Right(returnables),
    ];
    when(() => repository.returnables(7)).thenAnswer((_) async => answers.removeAt(0));

    // Act / Assert
    await cubit.load();
    expect(cubit.state, const ReturnToVendorState.unavailable(refusal));
    await cubit.load();
    expect(cubit.state, const ReturnToVendorState.ready(returnables));
  });

  test('an accepted return ends the page', () async {
    // Arrange
    await cubit.load();
    stubReturn(() async => const Right(order));

    // Act
    await cubit.submit(draft);

    // Assert
    expect(cubit.state, const ReturnToVendorState.returned(returnables));
    expect(sends(), 1);
  });

  test('a refusal comes back on the same form, and a second try clears it', () async {
    // Arrange
    await cubit.load();
    stubReturn(() async => const Left(refusal));

    // Act / Assert
    await cubit.submit(draft);
    expect(cubit.state, const ReturnToVendorState.ready(returnables, refusal: refusal));

    stubReturn(() async => const Right(order));
    final states = expectLater(
      cubit.stream,
      emitsInOrder(const [
        ReturnToVendorState.sending(returnables),
        ReturnToVendorState.returned(returnables),
      ]),
    );
    await cubit.submit(draft);
    await states;
  });

  test('a second press while the first is on its way sends nothing', () async {
    // Arrange
    await cubit.load();
    final answer = Completer<Either<Failure, PurchaseOrder>>();
    stubReturn(() => answer.future);

    // Act
    final first = cubit.submit(draft);
    await cubit.submit(draft);
    answer.complete(const Right(order));
    await first;

    // Assert
    expect(sends(), 1);
  });
}
