import 'package:dartz/dartz.dart' hide State;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/views/employee_wallet_page.dart';
import 'package:dayaa/features/investors/presentation/widgets/investor_money_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'withdrawal_support.dart';

/// An employee's wallet page once they may ask for withdrawals: what is reserved is out of reach of
/// its three buttons, and the open request is answered from here too.
void main() {
  late MockWallets wallets;
  late MockRequests requests;

  final decidable = openRequest.copyWith(canCancel: false, canDecide: true, method: 'cash');
  final held = openWallet.copyWith(
    canMove: true,
    bankAccount: null,
    pendingRequest: decidable.copyWith(methodLabel: 'كاش'),
  );

  const everything = [
    'users.wallet.view',
    'users.wallet.deposit',
    'users.wallet.withdraw',
    'users.wallet.adjust',
    'users.wallet.below_zero',
    'users.wallet.approve_withdrawal',
  ];

  const payout = EmployeeWalletEntry(
    id: 80,
    userId: 4,
    type: 'withdrawal',
    typeLabel: 'سحب',
    direction: 'out',
    amount: '100.00',
    methodLabel: 'كاش',
  );

  setUpAll(() {
    registerWithdrawalFallbacks();
    registerFallbackValue(const EmployeeMoneyDraft(amount: '1', method: EmployeeWalletMethod.cash));
  });

  setUp(() async {
    await sl.reset();
    wallets = MockWallets();
    requests = MockRequests();
    registerWithdrawalCubits(wallets, requests);
    arrangeEmptyLists(wallets, requests);
  });

  tearDown(() => sl.reset());

  Future<void> open(
    WidgetTester tester, {
    EmployeeWallet? wallet,
    List<String> permissions = everything,
    int reader = 1,
    Size size = const Size(430, 932),
    double textScale = 1,
  }) async {
    when(() => wallets.wallet(4)).thenAnswer((_) async => Right(wallet ?? held));
    signIn(permissions, id: reader);
    await pumpApp(
      tester,
      const EmployeeWalletPage(userId: 4, employeeName: 'سالم علي'),
      size: size,
      textScale: textScale,
    );
  }

  String figure(WidgetTester tester) =>
      tester.widget<InvestorMoneyTile>(find.byType(InvestorMoneyTile)).amount;

  int timesEntriesRead() => verify(
    () => wallets.entries(
      any(),
      page: any(named: 'page'),
      filter: any(named: 'filter'),
      search: any(named: 'search'),
      from: any(named: 'from'),
      to: any(named: 'to'),
    ),
  ).callCount;

  testWidgets('available is the large figure, over the total and the reserved', (tester) async {
    // Arrange & Act
    await open(tester);

    // Assert
    expect(figure(tester), '600.00');
    expect(find.text('الرصيد المتاح'), findsOneWidget);
    expect(find.text('الرصيد الكلي'), findsOneWidget);
    expect(find.text('1,000 د.ل'), findsOneWidget);
    expect(find.text('محجوز'), findsOneWidget);
  });

  testWidgets('the open request is there with both buttons, beside the three of the card', (
    tester,
  ) async {
    // Arrange & Act
    await open(tester);

    // Assert
    expect(find.text('طلب سحب · كاش'), findsOneWidget);
    for (final label in ['رفض', 'اعتماد وصرف', 'إيداع', 'سحب', 'تعديل']) {
      expect(button(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('no request, no card', (tester) async {
    // Arrange & Act
    await open(tester, wallet: freeWallet);

    // Assert
    expect(find.textContaining('طلب سحب'), findsNothing);
    expect(button('اعتماد وصرف'), findsNothing);
  });

  testWidgets('who may not decide reads the request without buttons', (tester) async {
    // Arrange & Act
    await open(
      tester,
      wallet: held.copyWith(pendingRequest: decidable.copyWith(canDecide: false)),
      permissions: const ['users.wallet.view'],
    );

    // Assert
    expect(find.textContaining('طلب سحب'), findsOneWidget);
    expect(button('رفض'), findsNothing);
    expect(find.text('طلبك أنت، ويبتّ فيه شخص آخر'), findsNothing);
  });

  testWidgets("one's own request says another person decides it", (tester) async {
    // Arrange & Act
    await open(
      tester,
      wallet: held.copyWith(canMove: false, pendingRequest: decidable.copyWith(canDecide: false)),
      reader: 4,
    );

    // Assert
    expect(find.text('طلبك أنت، ويبتّ فيه شخص آخر'), findsOneWidget);
    expect(button('اعتماد وصرف'), findsNothing);
  });

  testWidgets('paying draws the wallet it answered with, and reads the ledger again', (
    tester,
  ) async {
    // Arrange
    await open(tester);
    when(() => requests.approve(9, any(), clientToken: any(named: 'clientToken'))).thenAnswer(
      (_) async => Right(
        WithdrawalRequestWrite(
          request: decidable.copyWith(status: 'approved', canDecide: false),
          wallet: const EmployeeWallet(balance: '600.00', available: '600.00'),
        ),
      ),
    );

    // Act
    await tapOn(tester, button('اعتماد وصرف'));
    await tapOn(tester, inSheet(button('اعتماد وصرف')));

    // Assert
    expect(find.text('طلب سحب · كاش'), findsNothing);
    expect(find.text('600 د.ل'), findsWidgets);
    expect(find.text('0 د.ل'), findsOneWidget);
    expect(find.text('تم صرف الطلب'), findsOneWidget);
    expect(timesEntriesRead(), 2);
    // What the answer does not carry is kept: this reader still moves the wallet.
    expect(button('إيداع'), findsOneWidget);
    await letMessageGo(tester);
  });

  testWidgets('answered meanwhile: the wallet is read again', (tester) async {
    // Arrange
    await open(tester);
    when(() => requests.approve(9, any(), clientToken: any(named: 'clientToken'))).thenAnswer((
      _,
    ) async {
      when(
        () => wallets.wallet(4),
      ).thenAnswer((_) async => Right(freeWallet.copyWith(canMove: true)));

      return const Left(Failure.server(message: 'ألغى الموظف هذا الطلب', statusCode: 409));
    });

    // Act
    await tapOn(tester, button('اعتماد وصرف'));
    await tapOn(tester, inSheet(button('اعتماد وصرف')));

    // Assert
    expect(find.text('ألغى الموظف هذا الطلب'), findsOneWidget);
    expect(find.text('طلب سحب · كاش'), findsNothing);
    expect(figure(tester), '1000.00');
    await letMessageGo(tester);
  });

  testWidgets('a payment whose answer was lost: the wallet is read again on closing', (
    tester,
  ) async {
    // Arrange
    await open(tester);
    when(() => requests.approve(9, any(), clientToken: any(named: 'clientToken'))).thenAnswer((
      _,
    ) async {
      when(
        () => wallets.wallet(4),
      ).thenAnswer((_) async => Right(freeWallet.copyWith(canMove: true)));

      return const Left(offline);
    });
    await tapOn(tester, button('اعتماد وصرف'));
    await tapOn(tester, inSheet(button('اعتماد وصرف')));
    await letMessageGo(tester);

    // Act
    await tapOn(tester, inSheet(button('إلغاء')));

    // Assert
    expect(find.text('طلب سحب · كاش'), findsNothing);
    expect(find.text(FailureMessages.noConnection), findsNothing);
  });

  group('the three buttons keep off what is reserved', () {
    testWidgets('a withdrawal past what is available is stopped before it is sent', (tester) async {
      // Arrange — `below_zero` does not reach reserved money.
      await open(tester);
      await tapOn(tester, button('سحب'));
      expect(find.text('المتاح الآن'), findsOneWidget);
      await tester.enterText(field('المبلغ'), '700');

      // Act
      await tapOn(tester, inSheet(button('سحب')));

      // Assert
      expect(find.text('المتاح 600 د.ل فقط'), findsOneWidget);
      verifyNever(() => wallets.withdraw(any(), any(), clientToken: any(named: 'clientToken')));
    });

    testWidgets('a deduction past what is available is stopped too', (tester) async {
      // Arrange
      await open(tester);
      await tapOn(tester, button('تعديل'));
      await tapOn(tester, find.text('نقص'));
      await tester.enterText(field('المبلغ'), '700');
      await tester.enterText(field('السبب'), 'تصحيح');

      // Act
      await tapOn(tester, button('خصم من الرصيد'));

      // Assert
      expect(find.text('المتاح 600 د.ل فقط'), findsOneWidget);
    });

    testWidgets('with nothing reserved, `below_zero` asks and goes as before', (tester) async {
      // Arrange
      when(() => wallets.withdraw(4, any(), clientToken: any(named: 'clientToken'))).thenAnswer(
        (_) async => const Right(
          EmployeeWalletWrite(
            entry: payout,
            balance: '-200.00',
            held: '0.00',
            available: '-200.00',
          ),
        ),
      );
      await open(tester, wallet: freeWallet.copyWith(canMove: true));
      await tapOn(tester, button('سحب'));
      expect(find.text('الرصيد الحالي'), findsOneWidget);
      await tester.enterText(field('المبلغ'), '1200');

      // Act
      await tapOn(tester, inSheet(button('سحب')));
      expect(find.text('الرصيد سيصبح تحت الصفر'), findsOneWidget);
      await tapOn(tester, find.text('متابعة'));

      // Assert
      expect(figure(tester), '-200.00');
      await letMessageGo(tester);
    });

    testWidgets('a write draws all three figures', (tester) async {
      // Arrange
      when(() => wallets.withdraw(4, any(), clientToken: any(named: 'clientToken'))).thenAnswer(
        (_) async => const Right(
          EmployeeWalletWrite(
            entry: payout,
            balance: '900.00',
            held: '400.00',
            available: '500.00',
          ),
        ),
      );
      await open(tester);
      await tapOn(tester, button('سحب'));
      await tester.enterText(field('المبلغ'), '100');

      // Act
      await tapOn(tester, inSheet(button('سحب')));

      // Assert
      expect(figure(tester), '500.00');
      expect(find.text('900 د.ل'), findsOneWidget);
      expect(find.text('طلب سحب · كاش'), findsOneWidget);
      verify(() => wallets.wallet(4)).called(1);
      await letMessageGo(tester);
    });

    testWidgets('a write that finds other money reserved reads the wallet again', (tester) async {
      // Arrange — the employee asked for a withdrawal while this page was open.
      when(() => wallets.withdraw(4, any(), clientToken: any(named: 'clientToken'))).thenAnswer((
        _,
      ) async {
        when(
          () => wallets.wallet(4),
        ).thenAnswer((_) async => Right(held.copyWith(balance: '900.00', available: '500.00')));

        return const Right(
          EmployeeWalletWrite(
            entry: payout,
            balance: '900.00',
            held: '400.00',
            available: '500.00',
          ),
        );
      });
      await open(tester, wallet: freeWallet.copyWith(canMove: true));
      await tapOn(tester, button('سحب'));
      await tester.enterText(field('المبلغ'), '100');

      // Act
      await tapOn(tester, inSheet(button('سحب')));

      // Assert
      expect(find.text('طلب سحب · كاش'), findsOneWidget);
      await letMessageGo(tester);
    });
  });

  testWidgets('it fits a small phone with large text', (tester) async {
    // Arrange & Act
    await open(tester, size: const Size(320, 640), textScale: 1.5);

    // Assert
    expect(tester.takeException(), isNull);
  });
}
