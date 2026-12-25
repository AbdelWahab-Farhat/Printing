import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dropdown.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';
import 'package:dayaa/features/purchase_orders/models/return_draft.dart';
import 'package:dayaa/features/purchase_orders/models/return_refund_preview.dart';
import 'package:dayaa/features/purchase_orders/presentation/viewmodel/return_to_vendor_cubit.dart';
import 'package:dayaa/features/purchase_orders/presentation/views/return_to_vendor_page.dart';
import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository.dart';
import 'package:dayaa/features/purchase_orders/usecases/purchase_order_usecases.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/usecases/treasury_usecases.dart';
import 'package:dayaa/features/vendors/models/stock_arrival.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../treasury/treasury_fixtures.dart';

/// Answers the page's read with [answer].
class _Reads implements GetReturnables {
  const _Reads(this.answer);

  final Future<Either<Failure, PurchaseOrderReturnables>> Function() answer;

  @override
  Future<Either<Failure, PurchaseOrderReturnables>> call(int purchaseOrderId) => answer();
}

/// Stands where the server does: hands each return to [onConfirm] and refuses with what it says.
class _Sends implements ReturnToVendor {
  const _Sends(this.onConfirm);

  final Future<Failure?> Function(ReturnDraft draft) onConfirm;

  @override
  Future<Either<Failure, PurchaseOrder>> call(
    int purchaseOrderId, {
    required int warehouseId,
    required Map<int, String> quantities,
    required String refundMode,
    String? amount,
    required String reason,
    required String clientToken,
    ReturnCashRefund? cashRefund,
    String? lossBorneBy,
  }) async {
    final refused = await onConfirm(
      ReturnDraft(
        warehouseId: warehouseId,
        quantities: quantities,
        refundMode: refundMode,
        amount: amount,
        reason: reason,
        clientToken: clientToken,
        cashRefund: cashRefund,
        lossBorneBy: lossBorneBy,
      ),
    );

    return refused == null
        ? Right(
            PurchaseOrder(
              id: purchaseOrderId,
              vendorId: 3,
              status: PurchaseOrderStatus.completed,
              statusLabel: 'مكتمل',
              orderDate: '2026-12-01',
            ),
          )
        : Left(refused);
  }
}

/// The page that hands goods back to the vendor. Docs/purchase-orders/PURCHASE-ORDER-RETURNS.md §11.
///
/// Arrange - Act - Assert throughout.
void main() {
  tearDown(() => sl.reset());

  const order = PurchaseOrder(
    id: 124,
    vendorId: 3,
    vendor: ArrivalRef(id: 3, name: 'مطبعة النور'),
    status: PurchaseOrderStatus.completed,
    statusLabel: 'مكتمل',
    orderDate: '2026-12-01',
    canReturn: true,
  );

  /// The spec's worked example: 80 bags left at 10.000 each plus 1.00000000 of the bill's costs.
  const returnables = PurchaseOrderReturnables(
    refundCap: '1100.00',
    warehouses: [
      ReturnableWarehouse(
        id: 3,
        name: 'المخزن الرئيسي',
        lines: [
          ReturnableLine(
            purchaseOrderItemId: 41,
            stockItemId: 5,
            returnableQuantity: '80.000',
            unitPrice: '10.000',
            unitCostShare: '1.00000000',
          ),
          ReturnableLine(
            purchaseOrderItemId: 42,
            stockItemId: 6,
            returnableQuantity: '10.000',
            unitPrice: '5.000',
            unitCostShare: '0.50000000',
            isFunded: true,
          ),
        ],
      ),
    ],
  );

  const refusal = Failure.server(message: 'الكمية المتاحة للإرجاع أقل مما طلبت', statusCode: 422);

  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(430, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget host({
    required Future<Failure?> Function(ReturnDraft draft) onConfirm,
    required void Function(bool? result) onClosed,
    PurchaseOrderReturnables data = returnables,
    PurchaseOrder forOrder = order,
    Future<Either<Failure, PurchaseOrderReturnables>> Function()? onRead,
  }) {
    sl.registerFactoryParam<ReturnToVendorCubit, int, void>(
      (id, _) => ReturnToVendorCubit(
        purchaseOrderId: id,
        getReturnables: _Reads(onRead ?? () async => Right(data)),
        returnToVendor: _Sends(onConfirm),
      ),
    );

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async => onClosed(await context.push<bool>('/return')),
              child: const Text('افتح'),
            ),
          ),
        ),
        GoRoute(
          path: '/return',
          builder: (_, _) => ReturnToVendorPage(order: forOrder),
        ),
      ],
    );
    addTearDown(router.dispose);

    return ScreenUtilInit(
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
    );
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pump();
  }

  group('the refund preview', () {
    test('cashDueAfter is what the return leaves the vendor owing back', () {
      // Assert — paid in full; partly paid; unpaid; a refund already due; an order that does not count
      expect(ReturnRefundPreview.cashDueAfter(remaining: '0.00', refund: '306.66'), '306.66');
      expect(ReturnRefundPreview.cashDueAfter(remaining: '100.00', refund: '200.00'), '100.00');
      expect(ReturnRefundPreview.cashDueAfter(remaining: '1000.00', refund: '200.00'), '0.00');
      expect(ReturnRefundPreview.cashDueAfter(remaining: '-50.00', refund: '20.00'), '70.00');
      expect(ReturnRefundPreview.cashDueAfter(remaining: null, refund: '20.00'), isNull);
    });

    test('offDebtOf is the part of the refund that only lowers what is owed', () {
      String? offDebt(String? remaining, String refund) =>
          ReturnRefundPreview.offDebtOf(remaining: remaining, refund: refund);

      // Assert: unpaid; partly paid; paid in full; a refund already due; an order that does not count
      expect(offDebt('1000.00', '200.00'), '200.00');
      expect(offDebt('100.00', '200.00'), '100.00');
      expect(offDebt('0.00', '200.00'), '0.00');
      expect(offDebt('-50.00', '20.00'), '0.00');
      expect(offDebt(null, '20.00'), isNull);
    });

    test('uses the server rounding: per line, to two places', () {
      // Arrange — 20 × 10.000 and 20 × (10.000 + 1.00000000), the spec's example.
      const line = ReturnableLine(
        purchaseOrderItemId: 41,
        stockItemId: 5,
        returnableQuantity: '80.000',
        unitPrice: '10.000',
        unitCostShare: '1.00000000',
      );

      // Act
      final preview = ReturnRefundPreview.of(
        lines: const [(line: line, quantity: '20')],
        refundCap: '1100.00',
      );

      // Assert
      expect(preview.itemPrice, '200.00');
      expect(preview.withCostShare, '220.00');
      expect(preview.costShare, '20.00');
      expect(preview.itemPriceCapped, isFalse);
      expect(preview.withCostShareCapped, isFalse);
    });

    test('rounds each line on its own, half up, not the sum', () {
      // Arrange — 3 × 0.335 = 1.005 → 1.01 per line, two lines → 2.02 (a sum-then-round gives 2.01).
      const line = ReturnableLine(
        purchaseOrderItemId: 1,
        stockItemId: 1,
        returnableQuantity: '9.000',
        unitPrice: '0.335',
        unitCostShare: '0.00000000',
      );
      const other = ReturnableLine(
        purchaseOrderItemId: 2,
        stockItemId: 2,
        returnableQuantity: '9.000',
        unitPrice: '0.335',
        unitCostShare: '0.00000000',
      );

      // Act
      final preview = ReturnRefundPreview.of(
        lines: const [(line: line, quantity: '3'), (line: other, quantity: '3')],
        refundCap: '100.00',
      );

      // Assert
      expect(preview.itemPrice, '2.02');
    });

    test('stops at the vendor bill cap and says so', () {
      // Arrange
      const line = ReturnableLine(
        purchaseOrderItemId: 41,
        stockItemId: 5,
        returnableQuantity: '80.000',
        unitPrice: '10.000',
        unitCostShare: '1.00000000',
      );

      // Act
      final preview = ReturnRefundPreview.of(
        lines: const [(line: line, quantity: '20')],
        refundCap: '210.00',
      );

      // Assert
      expect(preview.itemPrice, '200.00');
      expect(preview.withCostShare, '210.00');
      expect(preview.itemPriceCapped, isFalse);
      expect(preview.withCostShareCapped, isTrue);
    });

    group('units the vendor sent beyond the bill', () {
      /// 100 ordered for 1,000 and 120 received.
      const surplus = ReturnableLine(
        purchaseOrderItemId: 41,
        stockItemId: 5,
        returnableQuantity: '120.000',
        unbilledQuantity: '20.000',
        unitPrice: '10.00000000',
        unitCostShare: '1.00000000',
      );
      const billed = ReturnableLine(
        purchaseOrderItemId: 42,
        stockItemId: 6,
        returnableQuantity: '50.000',
        unitPrice: '10.00000000',
        unitCostShare: '0.00000000',
      );

      ReturnRefundPreview preview(
        List<({ReturnableLine line, String quantity})> lines, {
        String unbilledValue = '200.00',
      }) =>
          ReturnRefundPreview.of(lines: lines, refundCap: '5000.00', unbilledValue: unbilledValue);

      test('bring nothing back on their own', () {
        // Act
        final result = preview(const [(line: surplus, quantity: '20')]);

        // Assert
        expect(result.itemPrice, '0.00');
        expect(result.withCostShare, '20.00');
        expect(result.unbilled, '200.00');
        expect(result.itemPriceCapped, isFalse);
      });

      test('go back first, and the rest is paid for', () {
        // Act
        final result = preview(const [(line: surplus, quantity: '50')]);

        // Assert
        expect(result.itemPrice, '300.00');
        expect(result.unbilled, '200.00');
      });

      test('are paid for when they make up for a line that came short', () {
        // Act — the order as a whole has nothing beyond its bill.
        final result = preview(const [(line: surplus, quantity: '20')], unbilledValue: '0.00');

        // Assert
        expect(result.itemPrice, '200.00');
        expect(result.unbilled, '0.00');
      });

      test('take no more off than the order has beyond its bill', () {
        // Act
        final result = preview(const [(line: surplus, quantity: '20')], unbilledValue: '150.00');

        // Assert
        expect(result.itemPrice, '50.00');
        expect(result.unbilled, '150.00');
      });

      test('do not touch the refund of another line', () {
        // Act
        final result = preview(const [(line: billed, quantity: '20')]);

        // Assert
        expect(result.itemPrice, '200.00');
        expect(result.unbilled, '0.00');
      });
    });

    test('a price of eight decimals brings the whole bill back', () {
      // Arrange — 3,000 units billed 1,000 in all.
      const line = ReturnableLine(
        purchaseOrderItemId: 1,
        stockItemId: 1,
        returnableQuantity: '3000.000',
        unitPrice: '0.33333333',
        unitCostShare: '0.00000000',
      );

      // Act
      final preview = ReturnRefundPreview.of(
        lines: const [(line: line, quantity: '3000')],
        refundCap: '1000.00',
      );

      // Assert
      expect(preview.itemPrice, '1000.00');
    });
  });

  testWidgets('«الكل» fills a line with everything it can give back', (tester) async {
    // Arrange
    useTallScreen(tester);
    await tester.pumpWidget(host(onConfirm: (_) async => null, onClosed: (_) {}));
    await open(tester);

    // Act
    await tester.tap(find.byKey(const Key('return-all-41')));
    await tester.pump();

    // Assert
    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('return-line-41')),
        matching: find.byType(TextField),
      ),
    );
    expect(field.controller?.text, '80');
  });

  testWidgets('a quantity above what is returnable blocks the confirm', (tester) async {
    // Arrange
    useTallScreen(tester);
    var sent = 0;
    await tester.pumpWidget(
      host(
        onConfirm: (_) async {
          sent++;

          return null;
        },
        onClosed: (_) {},
      ),
    );
    await open(tester);

    // Act
    await type(tester, 'return-line-41', '81');
    await type(tester, 'return-reason', 'لون الطباعة خطأ');
    await tester.tap(find.byKey(const Key('return-confirm')));
    await tester.pumpAndSettle();

    // Assert
    expect(sent, 0);
    expect(find.textContaining('أكثر من المتاح'), findsOneWidget);
  });

  String refund(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('return-refund'))).data ?? '';

  testWidgets('Arabic digits are read, and the spec example comes to 200.00, then 220.00', (
    tester,
  ) async {
    // Arrange
    useTallScreen(tester);
    await tester.pumpWidget(host(onConfirm: (_) async => null, onClosed: (_) {}));
    await open(tester);

    // Act / Assert: the purchase price first
    await type(tester, 'return-line-41', '٢٠');
    expect(refund(tester), contains('200.00'));

    // Act / Assert: with its share of the bill's costs
    await tester.tap(find.byKey(const Key('return-mode-with_cost_share')));
    await tester.pump();
    expect(refund(tester), contains('220.00'));
  });

  group('only what the return needs is asked', () {
    /// The bill carries no extra costs, so both computed figures are the same.
    final noCosts = returnables.copyWith(
      warehouses: [
        returnables.warehouses.single.copyWith(
          lines: [returnables.warehouses.single.lines.first.copyWith(unitCostShare: '0.00000000')],
        ),
      ],
    );

    Future<List<ReturnDraft>> openWith(
      WidgetTester tester,
      PurchaseOrderReturnables data, {
      PurchaseOrder forOrder = order,
    }) async {
      final sent = <ReturnDraft>[];
      useTallScreen(tester);
      await tester.pumpWidget(
        host(
          data: data,
          forOrder: forOrder,
          onConfirm: (draft) async {
            sent.add(draft);

            return null;
          },
          onClosed: (_) {},
        ),
      );
      await open(tester);

      return sent;
    }

    testWidgets('no money is shown before a quantity is typed', (tester) async {
      // Arrange
      await openWith(tester, returnables);
      expect(find.byKey(const Key('return-refund')), findsNothing);

      // Act
      await type(tester, 'return-line-41', '20');

      // Assert
      expect(find.byKey(const Key('return-refund')), findsOneWidget);
    });

    testWidgets('the cost share is not offered on a bill without costs', (tester) async {
      // Arrange
      final sent = await openWith(tester, noCosts);

      // Act
      await type(tester, 'return-line-41', '20');

      // Assert
      expect(find.byKey(const Key('return-mode-with_cost_share')), findsNothing);
      await type(tester, 'return-reason', 'لون الطباعة خطأ');
      await tester.tap(find.byKey(const Key('return-confirm')));
      await tester.pumpAndSettle();
      expect(sent.single.refundMode, 'item_price');
    });

    testWidgets('another amount can be given up for the purchase price', (tester) async {
      // Arrange
      final sent = await openWith(tester, returnables);
      await type(tester, 'return-line-41', '20');
      await tester.tap(find.byKey(const Key('return-mode-custom')));
      await tester.pump();
      await type(tester, 'return-amount', '150');
      expect(find.byKey(const Key('return-refund')), findsNothing);

      // Act
      await tester.tap(find.byKey(const Key('return-mode-custom')));
      await tester.pump();

      // Assert
      expect(find.byKey(const Key('return-amount')), findsNothing);
      expect(refund(tester), contains('200.00'));
      await type(tester, 'return-reason', 'لون الطباعة خطأ');
      await tester.tap(find.byKey(const Key('return-confirm')));
      await tester.pumpAndSettle();
      expect(sent.single.refundMode, 'item_price');
      expect(sent.single.amount, isNull);
    });

    testWidgets('the cap is said only when it lowers the figure on screen', (tester) async {
      // Arrange: 200 fits under 210, 220 does not
      await openWith(tester, returnables.copyWith(refundCap: '210.00'));
      final note = find.byKey(const Key('return-cap-note'));

      // Act / Assert
      await type(tester, 'return-line-41', '20');
      expect(note, findsNothing);
      await tester.tap(find.byKey(const Key('return-mode-with_cost_share')));
      await tester.pump();
      expect(note, findsOneWidget);
      expect(refund(tester), contains('210.00'));
    });

    testWidgets('units that were never billed show no refund, and say why', (tester) async {
      // Arrange — 20 of the 80 bags came beyond the bill.
      final line = returnables.warehouses.single.lines.first;
      await openWith(
        tester,
        returnables.copyWith(
          unbilledValue: '200.00',
          warehouses: [
            returnables.warehouses.single.copyWith(
              lines: [line.copyWith(unbilledQuantity: '20.000', unitCostShare: '0.00000000')],
            ),
          ],
        ),
      );
      final note = find.byKey(const Key('return-unbilled-note'));

      // Act / Assert
      await type(tester, 'return-line-41', '20');
      expect(refund(tester), startsWith('0.00'));
      expect(note, findsOneWidget);
      await type(tester, 'return-line-41', '50');
      expect(refund(tester), contains('300.00'));
      expect(note, findsOneWidget);
    });

    testWidgets('nothing is said about unbilled units when there are none', (tester) async {
      // Arrange
      await openWith(tester, returnables);

      // Act
      await type(tester, 'return-line-41', '20');

      // Assert
      expect(find.byKey(const Key('return-unbilled-note')), findsNothing);
    });

    testWidgets('«إرجاع الكل» fills every line that can go back', (tester) async {
      // Arrange: line 42 is an older deal's and has no box
      final first = returnables.warehouses.single.lines.first;
      final sent = await openWith(
        tester,
        returnables.copyWith(
          warehouses: [
            returnables.warehouses.single.copyWith(
              lines: [
                ...returnables.warehouses.single.lines,
                first.copyWith(
                  purchaseOrderItemId: 43,
                  stockItemId: 7,
                  returnableQuantity: '12.500',
                ),
              ],
            ),
          ],
        ),
      );

      // Act
      await tester.tap(find.byKey(const Key('return-all')));
      await tester.pump();
      await type(tester, 'return-reason', 'لون الطباعة خطأ');
      await tester.tap(find.byKey(const Key('return-confirm')));
      await tester.pumpAndSettle();

      // Assert
      expect(sent.single.quantities, {41: '80', 43: '12.5'});
    });

    PurchaseOrderItem item(int id, int stockItemId, String unit) => PurchaseOrderItem(
      id: id,
      stockItemId: stockItemId,
      quantityOrdered: '80.000',
      quantityReceived: '80.000',
      quantityRemaining: '0.000',
      unitLabel: unit,
    );

    PurchaseOrderReturnables twoLines() {
      final first = returnables.warehouses.single.lines.first;

      return returnables.copyWith(
        warehouses: [
          returnables.warehouses.single.copyWith(
            lines: [first, first.copyWith(purchaseOrderItemId: 43, stockItemId: 7)],
          ),
        ],
      );
    }

    testWidgets('the button names what goes back', (tester) async {
      // Arrange
      await openWith(
        tester,
        twoLines(),
        forOrder: order.copyWith(items: [item(41, 5, 'كجم'), item(43, 7, 'كجم')]),
      );
      expect(find.widgetWithText(AppButton, 'إرجاع للمورد'), findsOneWidget);

      // Act
      await type(tester, 'return-line-41', '20');
      await type(tester, 'return-line-43', '2.5');

      // Assert
      expect(find.widgetWithText(AppButton, 'إرجاع 22.5 كجم للمورد'), findsOneWidget);
    });

    testWidgets('the button adds no kilos to pieces', (tester) async {
      // Arrange
      await openWith(
        tester,
        twoLines(),
        forOrder: order.copyWith(items: [item(41, 5, 'كجم'), item(43, 7, 'قطعة')]),
      );

      // Act
      await type(tester, 'return-line-41', '20');
      await type(tester, 'return-line-43', '3');

      // Assert
      expect(find.widgetWithText(AppButton, 'إرجاع للمورد'), findsOneWidget);
    });

    testWidgets('an unpaid order says the refund comes off what is owed', (tester) async {
      // Arrange
      await openWith(tester, returnables.copyWith(remaining: '1000.00'));

      // Act
      await type(tester, 'return-line-41', '20');

      // Assert
      expect(find.text('يُخصم 200.00 د.ل من المستحق للمورد'), findsOneWidget);
    });
  });

  testWidgets('going back sends nothing', (tester) async {
    // Arrange
    useTallScreen(tester);
    var sent = 0;
    var closed = false;
    bool? closedWith;
    await tester.pumpWidget(
      host(
        onConfirm: (_) async {
          sent++;

          return null;
        },
        onClosed: (result) {
          closed = true;
          closedWith = result;
        },
      ),
    );
    await open(tester);

    // Act
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Assert
    expect(closed, isTrue);
    expect(closedWith, isNull);
    expect(sent, 0);
  });

  testWidgets('says whose order it is', (tester) async {
    // Arrange
    useTallScreen(tester);
    await tester.pumpWidget(host(onConfirm: (_) async => null, onClosed: (_) {}));

    // Act
    await open(tester);

    // Assert
    expect(find.widgetWithText(AppBar, 'إرجاع للمورد'), findsOneWidget);
    expect(find.text('مطبعة النور، أمر الشراء 124'), findsOneWidget);
  });

  testWidgets('a read that failed says why and can be tried again', (tester) async {
    // Arrange
    useTallScreen(tester);
    final answers = <Either<Failure, PurchaseOrderReturnables>>[
      const Left(Failure.network(message: 'تعذّر الاتصال')),
      const Right(returnables),
    ];
    await tester.pumpWidget(
      host(onRead: () async => answers.removeAt(0), onConfirm: (_) async => null, onClosed: (_) {}),
    );
    await open(tester);
    expect(find.text('تعذّر الاتصال'), findsOneWidget);
    expect(find.byKey(const Key('return-confirm')), findsNothing);

    // Act
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byKey(const Key('return-line-41')), findsOneWidget);
  });

  testWidgets('nobody leaves while the return is on its way', (tester) async {
    // Arrange
    useTallScreen(tester);
    final answer = Completer<Failure?>();
    var closed = false;
    await tester.pumpWidget(host(onConfirm: (_) => answer.future, onClosed: (_) => closed = true));
    await open(tester);
    await type(tester, 'return-line-41', '20');
    await type(tester, 'return-reason', 'لون الطباعة خطأ');
    await tester.tap(find.byKey(const Key('return-confirm')));
    await tester.pump();

    // Act: the busy button never settles, so the frames are counted out
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final leftEarly = closed;
    answer.complete(null);
    await tester.pumpAndSettle();

    // Assert
    expect(leftEarly, isFalse);
    expect(closed, isTrue);
  });

  testWidgets('on a phone the button is always in reach, and brings a missing answer into view', (
    tester,
  ) async {
    // Arrange: a screen too short for the whole form
    tester.view.physicalSize = const Size(430, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final first = returnables.warehouses.single.lines.first;
    await tester.pumpWidget(
      host(
        data: returnables.copyWith(
          warehouses: [
            returnables.warehouses.single.copyWith(
              lines: [
                for (var id = 41; id < 47; id++)
                  first.copyWith(purchaseOrderItemId: id, stockItemId: id),
              ],
            ),
          ],
        ),
        onConfirm: (_) async => null,
        onClosed: (_) {},
      ),
    );
    await open(tester);
    final button = find.byKey(const Key('return-confirm'));
    expect(tester.getRect(button).bottom, lessThanOrEqualTo(600));
    await type(tester, 'return-line-41', '20');

    // Act: the reason is below the fold, and empty
    await tester.tap(button);
    await tester.pumpAndSettle();

    // Assert
    final error = tester.getRect(find.text('سبب الإرجاع مطلوب'));
    expect(error.bottom, lessThanOrEqualTo(tester.getRect(button).top));
    expect(error.top, greaterThanOrEqualTo(0));
  });

  testWidgets('a funded line has no input and says why', (tester) async {
    // Arrange
    useTallScreen(tester);

    // Act
    await tester.pumpWidget(host(onConfirm: (_) async => null, onClosed: (_) {}));
    await open(tester);

    // Assert
    expect(find.byKey(const Key('return-line-42')), findsNothing);
    expect(find.text('ممول من صفقة مستثمر، لا يُرجَع'), findsOneWidget);
  });

  group('the fund goods', () {
    /// Line 41 is the company's, line 43 the fund's.
    final withFund = returnables.copyWith(
      warehouses: [
        returnables.warehouses.single.copyWith(
          lines: [
            returnables.warehouses.single.lines.first,
            returnables.warehouses.single.lines.first.copyWith(
              purchaseOrderItemId: 43,
              stockItemId: 7,
              isFundLine: true,
            ),
          ],
        ),
      ],
    );
    final loss = find.byKey(const Key('return-loss-company'));

    Future<List<ReturnDraft>> openWithFund(WidgetTester tester) async {
      final sent = <ReturnDraft>[];
      useTallScreen(tester);
      await tester.pumpWidget(
        host(
          data: withFund,
          onConfirm: (draft) async {
            sent.add(draft);

            return null;
          },
          onClosed: (_) {},
        ),
      );
      await open(tester);

      return sent;
    }

    Future<void> confirm(WidgetTester tester) async {
      await type(tester, 'return-reason', 'لون الطباعة خطأ');
      await tester.tap(find.byKey(const Key('return-confirm')));
      await tester.pumpAndSettle();
    }

    testWidgets('can go back, and the line says where the money goes', (tester) async {
      // Act
      await openWithFund(tester);

      // Assert
      expect(find.byKey(const Key('return-line-43')), findsOneWidget);
      expect(find.text('بضاعة الصندوق، والمبلغ يعود له'), findsOneWidget);
    });

    testWidgets('who takes the loss is asked only once a fund line is typed', (tester) async {
      // Arrange
      final sent = await openWithFund(tester);

      // Act — the company's own line
      await type(tester, 'return-line-41', '20');

      // Assert
      expect(loss, findsNothing);
      await confirm(tester);
      expect(sent.single.lossBorneBy, isNull);
    });

    testWidgets('the loss is on the fund unless changed', (tester) async {
      // Arrange
      final sent = await openWithFund(tester);

      // Act
      await type(tester, 'return-line-43', '20');
      expect(loss, findsOneWidget);
      await confirm(tester);

      // Assert
      expect(sent.single.lossBorneBy, 'fund');
    });

    testWidgets('the loss can be put on the company', (tester) async {
      // Arrange
      final sent = await openWithFund(tester);

      // Act
      await type(tester, 'return-line-43', '20');
      await tester.tap(loss);
      await tester.pump();
      await confirm(tester);

      // Assert
      expect(sent.single.lossBorneBy, 'company');
    });
  });

  testWidgets('an empty reason blocks the confirm', (tester) async {
    // Arrange
    useTallScreen(tester);
    var sent = 0;
    await tester.pumpWidget(
      host(
        onConfirm: (_) async {
          sent++;

          return null;
        },
        onClosed: (_) {},
      ),
    );
    await open(tester);
    await type(tester, 'return-line-41', '20');

    // Act
    await tester.tap(find.byKey(const Key('return-confirm')));
    await tester.pumpAndSettle();

    // Assert
    expect(sent, 0);
    expect(find.text('سبب الإرجاع مطلوب'), findsOneWidget);
  });

  testWidgets('sends the draft, and closes with true once the server accepts', (tester) async {
    // Arrange
    useTallScreen(tester);
    ReturnDraft? sent;
    bool? closedWith;
    await tester.pumpWidget(
      host(
        onConfirm: (draft) async {
          sent = draft;

          return null;
        },
        onClosed: (result) => closedWith = result,
      ),
    );
    await open(tester);

    // Act
    await type(tester, 'return-line-41', '٢٠');
    await tester.tap(find.byKey(const Key('return-mode-with_cost_share')));
    await tester.pump();
    await type(tester, 'return-reason', '  لون الطباعة خطأ  ');
    await tester.tap(find.byKey(const Key('return-confirm')));
    await tester.pumpAndSettle();

    // Assert
    expect(closedWith, isTrue);
    expect(sent?.warehouseId, 3);
    expect(sent?.quantities, {41: '20'});
    expect(sent?.refundMode, 'with_cost_share');
    expect(sent?.amount, isNull);
    expect(sent?.reason, 'لون الطباعة خطأ');
    expect(sent?.clientToken, isNotEmpty);
  });

  testWidgets('a custom amount is sent as typed, in western digits', (tester) async {
    // Arrange
    useTallScreen(tester);
    ReturnDraft? sent;
    await tester.pumpWidget(
      host(
        onConfirm: (draft) async {
          sent = draft;

          return null;
        },
        onClosed: (_) {},
      ),
    );
    await open(tester);

    // Act
    await type(tester, 'return-line-41', '20');
    await tester.tap(find.byKey(const Key('return-mode-custom')));
    await tester.pump();
    await type(tester, 'return-amount', '١٥٠٫٥');
    await type(tester, 'return-reason', 'اتفاق مع المورد');
    await tester.tap(find.byKey(const Key('return-confirm')));
    await tester.pumpAndSettle();

    // Assert
    expect(sent?.refundMode, 'custom');
    expect(sent?.amount, '150.5');
  });

  testWidgets('a 422 keeps the page open and prints the message', (tester) async {
    // Arrange
    useTallScreen(tester);
    var closed = false;
    await tester.pumpWidget(host(onConfirm: (_) async => refusal, onClosed: (_) => closed = true));
    await open(tester);

    // Act
    await type(tester, 'return-line-41', '20');
    await type(tester, 'return-reason', 'لون الطباعة خطأ');
    await tester.tap(find.byKey(const Key('return-confirm')));
    await tester.pumpAndSettle();

    // Assert
    expect(closed, isFalse);
    expect(find.text(refusal.message), findsOneWidget);
    expect(find.widgetWithText(TextField, '20'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'لون الطباعة خطأ'), findsOneWidget);
    expect(find.byKey(const Key('return-confirm')), findsOneWidget);
  });

  testWidgets('a malformed quantity blocks the confirm instead of being left out', (tester) async {
    // Arrange — one valid line and one that is not a number
    useTallScreen(tester);
    var sent = 0;
    const twoLines = PurchaseOrderReturnables(
      refundCap: '1100.00',
      warehouses: [
        ReturnableWarehouse(
          id: 3,
          name: 'المخزن الرئيسي',
          lines: [
            ReturnableLine(
              purchaseOrderItemId: 41,
              stockItemId: 5,
              returnableQuantity: '80.000',
              unitPrice: '10.000',
              unitCostShare: '1.00000000',
            ),
            ReturnableLine(
              purchaseOrderItemId: 43,
              stockItemId: 7,
              returnableQuantity: '10.000',
              unitPrice: '5.000',
              unitCostShare: '0.50000000',
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      host(
        data: twoLines,
        onConfirm: (_) async {
          sent++;

          return null;
        },
        onClosed: (_) {},
      ),
    );
    await open(tester);

    // Act
    await type(tester, 'return-line-41', '20');
    await type(tester, 'return-line-43', '2.5.1');
    await type(tester, 'return-reason', 'لون الطباعة خطأ');
    await tester.tap(find.byKey(const Key('return-confirm')));
    await tester.pumpAndSettle();

    // Assert
    expect(sent, 0);
    expect(find.text('الكمية غير صحيحة'), findsOneWidget);
  });

  testWidgets('opens on the order\'s receiving warehouse, not the first one', (tester) async {
    // Arrange — the receiving warehouse (9) is second in the list
    useTallScreen(tester);
    ReturnDraft? sent;
    const line = ReturnableLine(
      purchaseOrderItemId: 41,
      stockItemId: 5,
      returnableQuantity: '80.000',
      unitPrice: '10.000',
      unitCostShare: '1.00000000',
    );
    const twoWarehouses = PurchaseOrderReturnables(
      refundCap: '1100.00',
      warehouses: [
        ReturnableWarehouse(id: 3, name: 'الأول', lines: [line]),
        ReturnableWarehouse(id: 9, name: 'الثاني', lines: [line]),
      ],
    );
    await tester.pumpWidget(
      host(
        data: twoWarehouses,
        forOrder: order.copyWith(warehouseId: 9),
        onConfirm: (draft) async {
          sent = draft;

          return null;
        },
        onClosed: (_) {},
      ),
    );
    await open(tester);

    // Act
    await type(tester, 'return-line-41', '5');
    await type(tester, 'return-reason', 'لون الطباعة خطأ');
    await tester.tap(find.byKey(const Key('return-confirm')));
    await tester.pumpAndSettle();

    // Assert
    expect(sent?.warehouseId, 9);
  });

  group('the cash refund in the same step', () {
    late MockTreasuryRepository treasury;

    const paidInFull = PurchaseOrderReturnables(
      refundCap: '1100.00',
      remaining: '0.00',
      warehouses: [
        ReturnableWarehouse(
          id: 3,
          name: 'المخزن الرئيسي',
          lines: [
            ReturnableLine(
              purchaseOrderItemId: 41,
              stockItemId: 5,
              returnableQuantity: '80.000',
              unitPrice: '10.000',
              unitCostShare: '1.00000000',
            ),
          ],
        ),
      ],
    );

    const drawers = AccountOptions(
      accounts: [
        AccountOption(id: 1, name: 'الدرج الرئيسي', kindLabel: 'نقدي', isDefault: true),
        AccountOption(id: 5, name: 'درج علي', kindLabel: 'نقدي', isDefault: false),
      ],
      suggestedId: 1,
    );

    void signIn(List<String> permissions) {
      sl.registerSingleton<Session>(
        Session()..adopt(
          AuthUser(id: 1, name: 'عبدالوهاب', phone: '0911234567', permissions: permissions),
        ),
      );
    }

    setUp(() async {
      await sl.reset();
      treasury = MockTreasuryRepository();
      when(
        () => treasury.accountOptions(
          method: any(named: 'method'),
          incoming: any(named: 'incoming'),
        ),
      ).thenAnswer((_) async => const Right(drawers));
      sl
        ..registerLazySingleton(() => GetAccountOptions(treasury))
        ..registerLazySingleton(() => GetTreasuryAccounts(treasury));
    });

    tearDown(() => sl.reset());

    Future<void> choose(WidgetTester tester, Finder field, String label) async {
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    Future<void> confirm(WidgetTester tester) async {
      final button = find.byKey(const Key('return-confirm'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    String cashAmount(WidgetTester tester) => tester
        .widget<TextField>(
          find.descendant(
            of: find.byKey(const Key('return-cash-amount')),
            matching: find.byType(TextField),
          ),
        )
        .controller!
        .text;

    testWidgets('no refund-now choice when the return makes nothing due', (tester) async {
      // Arrange — nothing paid yet: the return only lowers the debt
      useTallScreen(tester);
      signIn(['vendors.payments.record']);
      await tester.pumpWidget(
        host(
          data: paidInFull.copyWith(remaining: '1000.00'),
          onConfirm: (_) async => null,
          onClosed: (_) {},
        ),
      );
      await open(tester);

      // Act
      await type(tester, 'return-line-41', '20');

      // Assert
      expect(find.byKey(const Key('return-cash-now')), findsNothing);
    });

    testWidgets('no refund-now choice without the payments permission', (tester) async {
      // Arrange
      useTallScreen(tester);
      signIn(['purchase_orders.return']);
      await tester.pumpWidget(
        host(data: paidInFull, onConfirm: (_) async => null, onClosed: (_) {}),
      );
      await open(tester);

      // Act
      await type(tester, 'return-line-41', '20');

      // Assert
      expect(find.byKey(const Key('return-cash-now')), findsNothing);
    });

    testWidgets('«ليس بعد» is the default and sends no cash refund', (tester) async {
      // Arrange
      useTallScreen(tester);
      signIn(['vendors.payments.record']);
      ReturnDraft? sent;
      await tester.pumpWidget(
        host(
          data: paidInFull,
          onConfirm: (draft) async {
            sent = draft;

            return null;
          },
          onClosed: (_) {},
        ),
      );
      await open(tester);

      // Act
      await type(tester, 'return-line-41', '20');
      await type(tester, 'return-reason', 'لون الطباعة خطأ');
      final shown = find.text('هل استلمت المبلغ؟').evaluate().length;
      await confirm(tester);

      // Assert
      expect(shown, 1);
      expect(sent, isNotNull);
      expect(sent?.cashRefund, isNull);
    });

    testWidgets('«استلمته الآن» needs a drawer, then sends it', (tester) async {
      // Arrange
      useTallScreen(tester);
      signIn(['vendors.payments.record']);
      ReturnDraft? sent;
      await tester.pumpWidget(
        host(
          data: paidInFull,
          onConfirm: (draft) async {
            sent = draft;

            return null;
          },
          onClosed: (_) {},
        ),
      );
      await open(tester);
      await type(tester, 'return-line-41', '20');
      await type(tester, 'return-reason', 'لون الطباعة خطأ');
      await tester.tap(find.byKey(const Key('return-cash-now')));
      await tester.pumpAndSettle();
      final opensOn = cashAmount(tester);

      // Act — first without a drawer
      await confirm(tester);
      final blocked = sent;
      await choose(tester, find.byType(AppDropdown<AccountOption>), 'درج علي');
      await confirm(tester);

      // Assert
      expect(blocked, isNull);
      expect(opensOn, '200.00');
      expect(sent?.cashRefund?.accountId, 5);
      expect(sent?.cashRefund?.amount, '200.00');
      expect(sent?.cashRefund?.method, 'cash');
    });

    testWidgets('a confirm without a drawer says so', (tester) async {
      // Arrange
      useTallScreen(tester);
      signIn(['vendors.payments.record']);
      await tester.pumpWidget(
        host(data: paidInFull, onConfirm: (_) async => null, onClosed: (_) {}),
      );
      await open(tester);
      await type(tester, 'return-line-41', '20');
      await type(tester, 'return-reason', 'لون الطباعة خطأ');
      await tester.tap(find.byKey(const Key('return-cash-now')));
      await tester.pumpAndSettle();

      // Act
      await confirm(tester);

      // Assert
      expect(find.text('اختر الدرج الذي دخل إليه المبلغ'), findsOneWidget);
    });

    testWidgets('the amount follows the quantities until typed in, and stops at the due', (
      tester,
    ) async {
      // Arrange
      useTallScreen(tester);
      signIn(['vendors.payments.record']);
      var sends = 0;
      await tester.pumpWidget(
        host(
          data: paidInFull,
          onConfirm: (_) async {
            sends++;

            return null;
          },
          onClosed: (_) {},
        ),
      );
      await open(tester);
      await type(tester, 'return-line-41', '20');
      await tester.tap(find.byKey(const Key('return-cash-now')));
      await tester.pumpAndSettle();

      // Act / Assert — it follows
      expect(cashAmount(tester), '200.00');
      await type(tester, 'return-line-41', '10');
      expect(cashAmount(tester), '100.00');

      // Act / Assert — typed in, it stays
      await type(tester, 'return-cash-amount', '80');
      await type(tester, 'return-line-41', '20');
      expect(cashAmount(tester), '80');

      // Act / Assert — above the due blocks the confirm
      await type(tester, 'return-cash-amount', '250');
      await type(tester, 'return-reason', 'لون الطباعة خطأ');
      await choose(tester, find.byType(AppDropdown<AccountOption>), 'درج علي');
      await confirm(tester);
      expect(find.text('أكثر من المستحق من المورد'), findsOneWidget);
      expect(sends, 0);
    });

    testWidgets('switching the warehouse starts the quantities and the amount again', (
      tester,
    ) async {
      // Arrange: 50 already owed back, the same line in two warehouses
      useTallScreen(tester);
      signIn(['vendors.payments.record']);
      final line = paidInFull.warehouses.single.lines.single;
      await tester.pumpWidget(
        host(
          data: paidInFull.copyWith(
            remaining: '-50.00',
            warehouses: [
              ReturnableWarehouse(id: 3, name: 'الأول', lines: [line]),
              ReturnableWarehouse(id: 9, name: 'الثاني', lines: [line]),
            ],
          ),
          onConfirm: (_) async => null,
          onClosed: (_) {},
        ),
      );
      await open(tester);
      await type(tester, 'return-line-41', '20');
      await tester.tap(find.byKey(const Key('return-cash-now')));
      await tester.pumpAndSettle();
      final before = cashAmount(tester);

      // Act
      await choose(tester, find.byKey(const Key('return-warehouse')), 'الثاني');
      final asked = find.byKey(const Key('return-cash-amount')).evaluate().length;
      await type(tester, 'return-line-41', '10');

      // Assert: nothing goes back yet, so nothing is asked; then it follows the new quantity
      expect(before, '250.00');
      expect(asked, 0);
      expect(cashAmount(tester), '150.00');
    });

    testWidgets('a partly paid order asks about the cash part alone', (tester) async {
      // Arrange: 100 still owed, so returning 200 leaves 100 to hand back
      useTallScreen(tester);
      signIn(['vendors.payments.record']);
      await tester.pumpWidget(
        host(
          data: paidInFull.copyWith(remaining: '100.00'),
          onConfirm: (_) async => null,
          onClosed: (_) {},
        ),
      );
      await open(tester);

      // Act
      await type(tester, 'return-line-41', '20');

      // Assert
      expect(find.text('يُخصم 100.00 د.ل من المستحق للمورد'), findsOneWidget);
      expect(find.text('هل استلمت 100.00 د.ل؟'), findsOneWidget);
    });

    testWidgets('a reference is asked for a transfer alone, and not sent with cash', (
      tester,
    ) async {
      // Arrange
      useTallScreen(tester);
      signIn(['vendors.payments.record']);
      ReturnDraft? sent;
      await tester.pumpWidget(
        host(
          data: paidInFull,
          onConfirm: (draft) async {
            sent = draft;

            return null;
          },
          onClosed: (_) {},
        ),
      );
      await open(tester);
      await type(tester, 'return-line-41', '20');
      await type(tester, 'return-reason', 'لون الطباعة خطأ');
      await tester.tap(find.byKey(const Key('return-cash-now')));
      await tester.pumpAndSettle();
      final reference = find.byKey(const Key('return-cash-reference'));
      expect(reference, findsNothing);

      // Act: a transfer, its reference, then back to cash
      await choose(tester, find.byKey(const Key('return-cash-method')), 'حوالة');
      expect(reference, findsOneWidget);
      await type(tester, 'return-cash-reference', 'TR-77');
      await choose(tester, find.byKey(const Key('return-cash-method')), 'كاش');
      await choose(tester, find.byType(AppDropdown<AccountOption>), 'درج علي');
      await confirm(tester);

      // Assert
      expect(sent?.cashRefund?.method, 'cash');
      expect(sent?.cashRefund?.reference, isNull);
    });

    testWidgets('the choice goes away when the due drops to zero', (tester) async {
      // Arrange — 100 still owed: returning 20 (200) makes 100 due, returning 10 makes nothing
      useTallScreen(tester);
      signIn(['vendors.payments.record']);
      await tester.pumpWidget(
        host(
          data: paidInFull.copyWith(remaining: '100.00'),
          onConfirm: (_) async => null,
          onClosed: (_) {},
        ),
      );
      await open(tester);
      await type(tester, 'return-line-41', '20');
      expect(find.byKey(const Key('return-cash-now')), findsOneWidget);

      // Act
      await type(tester, 'return-line-41', '10');

      // Assert
      expect(find.byKey(const Key('return-cash-now')), findsNothing);
    });
  });
}
