import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dropdown.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/orders/models/order_payment.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/models/vendor_payment.dart';
import 'package:dayaa/features/treasury/presentation/widgets/purchase_order_payments_section.dart';
import 'package:dayaa/features/treasury/usecases/treasury_usecases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'treasury_fixtures.dart';

/// «المدفوع للمورد» على أمر الشراء — TREASURY-DESIGN §٨.
///
/// Arrange - Act - Assert throughout.
void main() {
  late MockTreasuryRepository repository;

  const paid = VendorPayment(
    id: 5,
    type: 'payment',
    typeLabel: 'دفعة',
    amount: '400.00',
    isReversed: false,
    isReversible: true,
    methodLabel: 'حوالة',
    accountName: 'المصرف',
  );

  const summary = PurchaseOrderPayments(
    total: '1000.00',
    paid: '400.00',
    remaining: '600.00',
    predatesTreasury: true,
    payments: [paid],
  );

  const options = AccountOptions(
    accounts: [
      AccountOption(id: 2, name: 'المصرف', kindLabel: 'مصرف', isDefault: true),
      AccountOption(id: 5, name: 'مصرف علي', kindLabel: 'مصرف', isDefault: false),
    ],
    suggestedId: 2,
    suggestedName: 'المصرف',
  );

  const recorded = VendorPayment(
    id: 6,
    type: 'payment',
    typeLabel: 'دفعة',
    amount: '600.00',
    isReversed: false,
    isReversible: true,
  );

  // أمرٌ من بعد الخزينة: له متبقٍّ، والخصمُ يُنقصه.
  const current = PurchaseOrderPayments(
    total: '1000.00',
    paid: '400.00',
    remaining: '600.00',
    payableUpTo: '600.00',
    predatesTreasury: false,
    payments: [paid],
  );

  // أمرٌ من قبل الخزينة: لا متبقّي عليه، ويُدفع عليه حتى إجماليه ناقصاً ما دُفع منذ النظام.
  const old = PurchaseOrderPayments(
    total: '1000.00',
    paid: '400.00',
    payableUpTo: '600.00',
    predatesTreasury: true,
    payments: [paid],
  );

  const credit = VendorPayment(
    id: 8,
    type: 'credit',
    typeLabel: 'خصم من المورد',
    amount: '100.00',
    isReversed: false,
    isReversible: true,
  );

  setUp(() async {
    await sl.reset();
    repository = MockTreasuryRepository();

    when(() => repository.purchaseOrderPayments(4)).thenAnswer((_) async => const Right(summary));
    when(
      () => repository.accountOptions(
        method: any(named: 'method'),
        incoming: any(named: 'incoming'),
      ),
    ).thenAnswer((_) async => const Right(options));

    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          const AuthUser(
            id: 1,
            name: 'عبدالوهاب',
            phone: '0911234567',
            permissions: [
              'vendors.payments.view',
              'vendors.payments.record',
              'vendors.payments.reverse',
            ],
          ),
        ),
      )
      ..registerLazySingleton(() => GetPurchaseOrderPayments(repository))
      ..registerLazySingleton(() => PayVendor(repository))
      ..registerLazySingleton(() => ReverseVendorPayment(repository))
      ..registerLazySingleton(() => CreditVendor(repository))
      ..registerLazySingleton(() => RefundFromVendor(repository))
      ..registerLazySingleton(() => CountOldOrderAsDebt(repository))
      ..registerLazySingleton(() => GetAccountOptions(repository))
      ..registerLazySingleton(() => GetTreasuryAccounts(repository));
  });

  tearDown(() => sl.reset());

  Widget host() => ScreenUtilInit(
    designSize: const Size(430, 932),
    builder: (context, _) => const MaterialApp(
      locale: Locale('ar'),
      supportedLocales: [Locale('ar')],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: SingleChildScrollView(
          child: PurchaseOrderPaymentsSection(purchaseOrderId: 4, vendorId: 9),
        ),
      ),
    ),
  );

  void answerPayment(Either<Failure, VendorPayment> answer) => when(
    () => repository.payVendor(
      vendorId: any(named: 'vendorId'),
      purchaseOrderId: any(named: 'purchaseOrderId'),
      amount: any(named: 'amount'),
      method: any(named: 'method'),
      accountId: any(named: 'accountId'),
      clientToken: any(named: 'clientToken'),
    ),
  ).thenAnswer((_) async => answer);

  List<Object?> sentPayments({required String field}) => verify(
    () => repository.payVendor(
      vendorId: any(named: 'vendorId'),
      purchaseOrderId: any(named: 'purchaseOrderId'),
      amount: any(named: 'amount'),
      method: any(named: 'method'),
      accountId: field == 'accountId' ? captureAny(named: 'accountId') : any(named: 'accountId'),
      clientToken: field == 'clientToken'
          ? captureAny(named: 'clientToken')
          : any(named: 'clientToken'),
    ),
  ).captured;

  Future<void> choose(WidgetTester tester, Finder field, String label) async {
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> openPayForm(WidgetTester tester) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.text('دفعة للمورد'));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    final button = find.text('تسجيل الدفعة');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  // A return took more off the bill than was paid: the vendor owes 100 back.
  const refundOwed = PurchaseOrderPayments(
    total: '1000.00',
    paid: '400.00',
    returned: '500.00',
    remaining: '-100.00',
    refundDue: '100.00',
    payableUpTo: '0.00',
    predatesTreasury: false,
    payments: [
      paid,
      VendorPayment(
        id: 9,
        type: 'return',
        typeLabel: 'مرتجع',
        amount: '500.00',
        isReversed: false,
        isReversible: false,
      ),
    ],
  );

  const refundRow = VendorPayment(
    id: 10,
    type: 'refund',
    typeLabel: 'استرداد',
    amount: '100.00',
    isReversed: false,
    isReversible: true,
  );

  void answerRefund(Either<Failure, VendorPayment> answer) => when(
    () => repository.refundFromVendor(
      vendorId: any(named: 'vendorId'),
      purchaseOrderId: any(named: 'purchaseOrderId'),
      amount: any(named: 'amount'),
      method: any(named: 'method'),
      accountId: any(named: 'accountId'),
      clientToken: any(named: 'clientToken'),
    ),
  ).thenAnswer((_) async => answer);

  group('history signs', () {
    Future<void> showRows(WidgetTester tester, List<VendorPayment> rows) async {
      when(() => repository.purchaseOrderPayments(4)).thenAnswer(
        (_) async => Right(
          PurchaseOrderPayments(
            total: '1000.00',
            paid: '0.00',
            remaining: '1000.00',
            predatesTreasury: false,
            payments: rows,
          ),
        ),
      );
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
    }

    Color? colorOf(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(text)).style?.color;

    testWidgets('a return moved no money: unsigned and muted', (tester) async {
      // Act
      await showRows(tester, const [
        VendorPayment(
          id: 1,
          type: 'return',
          typeLabel: 'مرتجع',
          amount: '70.00',
          isReversed: false,
          isReversible: false,
        ),
      ]);

      // Assert
      expect(find.text('70 د.ل'), findsOneWidget);
      expect(find.text('−70 د.ل'), findsNothing);
      final scheme = Theme.of(tester.element(find.text('70 د.ل'))).colorScheme;
      expect(colorOf(tester, '70 د.ل'), scheme.onSurfaceVariant);
    });

    testWidgets('a refund is money in: plus, primary tone', (tester) async {
      // Act
      await showRows(tester, const [refundRow]);

      // Assert
      expect(find.text('+100 د.ل'), findsOneWidget);
      final scheme = Theme.of(tester.element(find.text('+100 د.ل'))).colorScheme;
      expect(colorOf(tester, '+100 د.ل'), scheme.primary);
    });

    testWidgets('a reversed refund is money out: minus, error tone', (tester) async {
      // Act
      await showRows(tester, const [
        VendorPayment(
          id: 11,
          type: 'reversal',
          typeLabel: 'عكس استرداد',
          amount: '100.00',
          isReversed: false,
          isReversible: false,
          reversesPaymentId: 10,
        ),
        VendorPayment(
          id: 10,
          type: 'refund',
          typeLabel: 'استرداد',
          amount: '100.00',
          isReversed: true,
          isReversible: false,
        ),
      ]);

      // Assert
      expect(find.text('−100 د.ل'), findsOneWidget);
      final scheme = Theme.of(tester.element(find.text('−100 د.ل'))).colorScheme;
      expect(colorOf(tester, '−100 د.ل'), scheme.error);
    });

    testWidgets('a payment is still money out', (tester) async {
      // Act
      await showRows(tester, const [paid]);

      // Assert
      expect(find.text('−400 د.ل'), findsOneWidget);
    });
  });

  group('refund due', () {
    setUp(() {
      when(
        () => repository.purchaseOrderPayments(4),
      ).thenAnswer((_) async => const Right(refundOwed));
    });

    testWidgets('shows the refund emphasis and the button, and hides pay and credit', (
      tester,
    ) async {
      // Act
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('للاسترداد من المورد'), findsOneWidget);
      expect(find.text('المتبقي للمورد'), findsNothing);
      expect(find.text('المرتجع'), findsOneWidget);
      expect(find.text('المسترد'), findsNothing);
      expect(find.text('تسجيل استرداد'), findsOneWidget);
      expect(find.text('دفعة للمورد'), findsNothing);
      expect(find.text('خصم من المورد'), findsNothing);
    });

    testWidgets('shows «المسترد» once a refund was taken', (tester) async {
      // Arrange — 40 of the 100 came back
      when(() => repository.purchaseOrderPayments(4)).thenAnswer(
        (_) async => const Right(
          PurchaseOrderPayments(
            total: '1000.00',
            paid: '400.00',
            returned: '500.00',
            refunded: '40.00',
            remaining: '-60.00',
            refundDue: '60.00',
            payableUpTo: '0.00',
            predatesTreasury: false,
            payments: [],
          ),
        ),
      );

      // Act
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('المسترد'), findsOneWidget);
      expect(find.text('المرتجع'), findsOneWidget);
    });

    testWidgets('a return row has a label and no reverse action', (tester) async {
      // Act
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Assert — only the plain payment row carries «...».
      expect(find.text('مرتجع'), findsOneWidget);
      expect(find.byTooltip('خيارات الدفعة'), findsOneWidget);
    });

    testWidgets('the form is pre-filled, posts the drawer, and reloads', (
      tester,
    ) async {
      // Arrange
      answerRefund(const Right(refundRow));
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await tester.tap(find.text('تسجيل استرداد'));
      await tester.pumpAndSettle();

      // Act
      final amount = tester.widget<TextField>(find.byType(TextField).first);
      final prefilled = amount.controller?.text;
      await choose(tester, find.byType(AppDropdown<AccountOption>), 'مصرف علي');
      final button = find.text('تسجيل الاسترداد');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      // Assert
      expect(prefilled, '100.00');
      final sent = verify(
        () => repository.refundFromVendor(
          vendorId: 9,
          purchaseOrderId: 4,
          amount: '100.00',
          method: any(named: 'method'),
          accountId: captureAny(named: 'accountId'),
          clientToken: any(named: 'clientToken'),
        ),
      ).captured;
      expect(sent, [5]);
      // The section reloads (the server moves refund due), and the sheet closed.
      verify(() => repository.purchaseOrderPayments(4)).called(2);
      expect(find.text('تسجيل الاسترداد'), findsNothing);
    });

    testWidgets('a 422 on the amount shows under the field', (tester) async {
      // Arrange
      answerRefund(
        const Left(
          Failure.server(
            message: 'x',
            statusCode: 422,
            fieldErrors: {
              'amount': ['المبلغ أكبر من المستحق'],
            },
          ),
        ),
      );
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await tester.tap(find.text('تسجيل استرداد'));
      await tester.pumpAndSettle();

      // Act
      await choose(tester, find.byType(AppDropdown<AccountOption>), 'مصرف علي');
      final button = find.text('تسجيل الاسترداد');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('المبلغ أكبر من المستحق'), findsOneWidget);
    });
  });

  testWidgets('switching the method clears the drawer picked for the old one', (tester) async {
    // Arrange
    answerPayment(const Right(recorded));
    await openPayForm(tester);
    await choose(tester, find.byType(AppDropdown<AccountOption>), 'مصرف علي');

    // Act
    await choose(tester, find.byType(AppDropdown<PaymentMethod>), PaymentMethod.cash.label);
    await submit(tester);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert
    expect(sentPayments(field: 'accountId'), [null]);
  });

  testWidgets('a retry after a dropped connection carries the same client token', (
    tester,
  ) async {
    // Arrange
    answerPayment(const Left(Failure.network(message: FailureMessages.timeout)));
    await openPayForm(tester);
    await submit(tester);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Act
    answerPayment(const Right(recorded));
    await submit(tester);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert — ورقةٌ واحدة، مفتاحٌ واحد، ومحاولتان.
    final tokens = sentPayments(field: 'clientToken');
    expect(tokens, hasLength(2));
    expect(tokens.first, isNotEmpty);
    expect(tokens.first, tokens.last);
  });

  testWidgets('a recorded payment lands on top, and the remainder follows it', (tester) async {
    // Arrange
    answerPayment(const Right(recorded));
    await openPayForm(tester);

    // Act
    await submit(tester);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert — بلا قراءةٍ ثانية للقسم.
    expect(find.text('−600 د.ل'), findsOneWidget);
    expect(find.text('0 د.ل'), findsOneWidget);
    verify(() => repository.purchaseOrderPayments(4)).called(1);
  });

  testWidgets('reversing lives behind «...», asks a reason, and strikes the row', (tester) async {
    // Arrange
    when(
      () => repository.reverseVendorPayment(vendorId: 9, paymentId: 5, reason: 'سُجّلت مرتين'),
    ).thenAnswer(
      (_) async => const Right(
        VendorPayment(
          id: 7,
          type: 'reversal',
          typeLabel: 'عكس دفعة',
          amount: '400.00',
          isReversed: false,
          isReversible: false,
          reversesPaymentId: 5,
        ),
      ),
    );
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.byTooltip('خيارات الدفعة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('عكس الدفعة').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(AppTextField), 'سُجّلت مرتين');
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, 'عكس الدفعة'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert
    final original = tester.widget<Text>(find.text('دفعة'));
    expect(find.text('عكس دفعة'), findsOneWidget);
    expect(original.style?.decoration, TextDecoration.lineThrough);
    expect(find.byTooltip('خيارات الدفعة'), findsNothing);
  });

  testWidgets('an order from before the treasury carries no sentence about it', (tester) async {
    // Arrange
    final section = host();

    // Act
    await tester.pumpWidget(section);
    await tester.pumpAndSettle();

    // Assert
    expect(find.textContaining('سابق لنظام الحسابات'), findsNothing);
  });

  testWidgets('a credit lands on top, lowers what is left, and carries a client token', (
    tester,
  ) async {
    // Arrange
    when(() => repository.purchaseOrderPayments(4)).thenAnswer((_) async => const Right(current));
    when(
      () => repository.creditVendor(
        vendorId: 9,
        purchaseOrderId: 4,
        amount: '100',
        notes: any(named: 'notes'),
        clientToken: any(named: 'clientToken'),
      ),
    ).thenAnswer((_) async => const Right(credit));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.text('خصم من المورد'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(AppTextField).first, '100');
    await tester.pump();

    // Act
    await tester.tap(find.text('تسجيل الخصم'));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert — الصفُّ بلا إشارة لأنه لم يحرّك مالاً، والمتبقي 500، بلا قراءةٍ ثانية.
    final token = verify(
      () => repository.creditVendor(
        vendorId: 9,
        purchaseOrderId: 4,
        amount: '100',
        notes: any(named: 'notes'),
        clientToken: captureAny(named: 'clientToken'),
      ),
    ).captured.single;
    expect(token, isNotEmpty);
    expect(find.text('100 د.ل'), findsWidgets);
    expect(find.text('−100 د.ل'), findsNothing);
    expect(find.text('500 د.ل'), findsOneWidget);
    verify(() => repository.purchaseOrderPayments(4)).called(1);
  });

  testWidgets('«دفعة للمورد» and «خصم من المورد» share one row, half the width each', (
    tester,
  ) async {
    // Arrange
    when(() => repository.purchaseOrderPayments(4)).thenAnswer((_) async => const Right(current));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    final pay = tester.getRect(find.widgetWithText(AppButton, 'دفعة للمورد'));
    final credit = tester.getRect(find.widgetWithText(AppButton, 'خصم من المورد'));
    expect(pay.center.dy, credit.center.dy);
    expect(pay.width, closeTo(credit.width, 0.5));
    expect(pay.overlaps(credit), isFalse);
  });

  testWidgets('a payment with no credit beside it takes the whole row', (tester) async {
    // Arrange
    when(() => repository.purchaseOrderPayments(4)).thenAnswer((_) async => const Right(old));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    final pay = tester.getRect(find.widgetWithText(AppButton, 'دفعة للمورد'));
    final debt = tester.getRect(find.widgetWithText(AppButton, 'يُحسب عليه دين للمورد'));
    expect(pay.width, closeTo(debt.width, 0.5));
  });

  testWidgets('no credit is offered on an order from before the treasury', (tester) async {
    // Arrange
    when(() => repository.purchaseOrderPayments(4)).thenAnswer((_) async => const Right(old));

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('خصم من المورد'), findsNothing);
    expect(find.text('يُحسب عليه دين للمورد'), findsOneWidget);
  });

  testWidgets('an old order opens the payment on what it can still take', (tester) async {
    // Arrange
    when(() => repository.purchaseOrderPayments(4)).thenAnswer((_) async => const Right(old));

    // Act
    await openPayForm(tester);

    // Assert
    expect(find.widgetWithText(AppTextField, '600.00'), findsOneWidget);
  });

  testWidgets('an old order is counted as owed only after a confirmation, then re-read', (
    tester,
  ) async {
    // Arrange
    when(() => repository.purchaseOrderPayments(4)).thenAnswer((_) async => const Right(old));
    when(() => repository.countOldOrderAsDebt(4)).thenAnswer((_) async => const Right(unit));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.text('يُحسب عليه دين للمورد'));
    await tester.pumpAndSettle();
    verifyNever(() => repository.countOldOrderAsDebt(any()));

    // Act
    await tester.tap(find.text('احسبه ديناً'));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Assert — الخادم وحده يعرف ما صار عليه الأمر، فيُقرأ مرةً ثانية.
    verify(() => repository.countOldOrderAsDebt(4)).called(1);
    verify(() => repository.purchaseOrderPayments(4)).called(2);
  });
}
