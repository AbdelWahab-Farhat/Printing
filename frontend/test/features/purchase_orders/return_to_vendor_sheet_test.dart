import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/widgets/app_dropdown.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';
import 'package:dayaa/features/purchase_orders/presentation/widgets/return_to_vendor_sheet.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/usecases/treasury_usecases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../treasury/treasury_fixtures.dart';

/// The sheet that hands goods back to the vendor. Docs/purchase-orders/PURCHASE-ORDER-RETURNS.md §11.
///
/// Arrange - Act - Assert throughout.
void main() {
  const order = PurchaseOrder(
    id: 124,
    vendorId: 3,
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

  const refusal = Failure.server(
    message: 'الكمية المتاحة للإرجاع أقل مما طلبت',
    statusCode: 422,
  );

  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(430, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget host({
    required Future<Failure?> Function(ReturnDraft draft) onConfirm,
    required void Function(bool? result) onClosed,
    PurchaseOrderReturnables data = returnables,
    PurchaseOrder sheetOrder = order,
  }) {
    return ScreenUtilInit(
      designSize: const Size(430, 932),
      builder: (context, _) => MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => onClosed(
                await showReturnToVendorSheet(
                  context: context,
                  order: sheetOrder,
                  returnables: data,
                  onConfirm: onConfirm,
                ),
              ),
              child: const Text('افتح'),
            ),
          ),
        ),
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
      expect(
        ReturnRefundPreview.cashDueAfter(remaining: '0.00', refund: '306.66'),
        '306.66',
      );
      expect(
        ReturnRefundPreview.cashDueAfter(remaining: '100.00', refund: '200.00'),
        '100.00',
      );
      expect(
        ReturnRefundPreview.cashDueAfter(
          remaining: '1000.00',
          refund: '200.00',
        ),
        '0.00',
      );
      expect(
        ReturnRefundPreview.cashDueAfter(remaining: '-50.00', refund: '20.00'),
        '70.00',
      );
      expect(
        ReturnRefundPreview.cashDueAfter(remaining: null, refund: '20.00'),
        isNull,
      );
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
      expect(preview.capBites, isFalse);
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
        lines: const [
          (line: line, quantity: '3'),
          (line: other, quantity: '3'),
        ],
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
      expect(preview.capBites, isTrue);
    });
  });

  testWidgets('«الكل» fills a line with everything it can give back', (
    tester,
  ) async {
    // Arrange
    useTallScreen(tester);
    await tester.pumpWidget(
      host(onConfirm: (_) async => null, onClosed: (_) {}),
    );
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

  testWidgets('a quantity above what is returnable blocks the confirm', (
    tester,
  ) async {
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

  testWidgets(
    'Arabic digits are read, and the spec example previews 200.00 and 220.00',
    (tester) async {
      // Arrange
      useTallScreen(tester);
      await tester.pumpWidget(
        host(onConfirm: (_) async => null, onClosed: (_) {}),
      );
      await open(tester);

      // Act
      await type(tester, 'return-line-41', '٢٠');

      // Assert
      String shown(String mode) =>
          tester
              .widget<Text>(find.byKey(Key('return-mode-amount-$mode')))
              .data ??
          '';

      expect(shown('item_price'), contains('200.00'));
      expect(shown('with_cost_share'), contains('220.00'));
    },
  );

  testWidgets('a funded line has no input and says why', (tester) async {
    // Arrange
    useTallScreen(tester);

    // Act
    await tester.pumpWidget(
      host(onConfirm: (_) async => null, onClosed: (_) {}),
    );
    await open(tester);

    // Assert
    expect(find.byKey(const Key('return-line-42')), findsNothing);
    expect(find.textContaining('ممول — لا يُرجَع'), findsOneWidget);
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

    testWidgets('can go back, and the line says where the money goes', (
      tester,
    ) async {
      // Act
      await openWithFund(tester);

      // Assert
      expect(find.byKey(const Key('return-line-43')), findsOneWidget);
      expect(
        find.text('بضاعة الصندوق — المبلغ المسترد يدخل نقد الصندوق'),
        findsOneWidget,
      );
    });

    testWidgets('who takes the loss is asked only once a fund line is typed', (
      tester,
    ) async {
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

  testWidgets('sends the draft, and closes with true once the server accepts', (
    tester,
  ) async {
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

  testWidgets('a custom amount is sent as typed, in western digits', (
    tester,
  ) async {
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

  testWidgets('a 422 keeps the sheet open and prints the message', (
    tester,
  ) async {
    // Arrange
    useTallScreen(tester);
    var closed = false;
    await tester.pumpWidget(
      host(onConfirm: (_) async => refusal, onClosed: (_) => closed = true),
    );
    await open(tester);

    // Act
    await type(tester, 'return-line-41', '20');
    await type(tester, 'return-reason', 'لون الطباعة خطأ');
    await tester.tap(find.byKey(const Key('return-confirm')));
    await tester.pumpAndSettle();

    // Assert
    expect(closed, isFalse);
    expect(find.text(refusal.message), findsOneWidget);
    expect(find.byKey(const Key('return-confirm')), findsOneWidget);
  });

  testWidgets(
    'a malformed quantity blocks the confirm instead of being left out',
    (tester) async {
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
    },
  );

  testWidgets('opens on the order\'s receiving warehouse, not the first one', (
    tester,
  ) async {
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
        sheetOrder: order.copyWith(warehouseId: 9),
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
        AccountOption(
          id: 1,
          name: 'الدرج الرئيسي',
          kindLabel: 'نقدي',
          isDefault: true,
        ),
        AccountOption(
          id: 5,
          name: 'درج علي',
          kindLabel: 'نقدي',
          isDefault: false,
        ),
      ],
      suggestedId: 1,
    );

    void signIn(List<String> permissions) {
      sl.registerSingleton<Session>(
        Session()..adopt(
          AuthUser(
            id: 1,
            name: 'عبدالوهاب',
            phone: '0911234567',
            permissions: permissions,
          ),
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

    testWidgets('no refund-now choice when the return makes nothing due', (
      tester,
    ) async {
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

    testWidgets('no refund-now choice without the payments permission', (
      tester,
    ) async {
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

    testWidgets('«لاحقاً» is the default and sends no cash refund', (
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

      // Act
      await type(tester, 'return-line-41', '20');
      await type(tester, 'return-reason', 'لون الطباعة خطأ');
      final shown = find.text('المستحق نقداً من المورد: 200.00 د.ل').evaluate().length;
      await confirm(tester);

      // Assert
      expect(shown, 1);
      expect(sent, isNotNull);
      expect(sent?.cashRefund, isNull);
    });

    testWidgets('«الآن» needs a drawer, then sends it', (tester) async {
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

    testWidgets(
      'the amount follows the quantities until typed in, and stops at the due',
      (tester) async {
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
        await choose(
          tester,
          find.byType(AppDropdown<AccountOption>),
          'درج علي',
        );
        await confirm(tester);
        expect(find.text('أكثر من المستحق من المورد'), findsOneWidget);
        expect(sends, 0);
      },
    );

    testWidgets('switching the warehouse moves the amount back to the due', (tester) async {
      // Arrange — 50 already owed back, the same line in two warehouses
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

      // Assert
      expect(before, '250.00');
      expect(cashAmount(tester), '50.00');
    });

    testWidgets('the choice goes away when the due drops to zero', (
      tester,
    ) async {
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
