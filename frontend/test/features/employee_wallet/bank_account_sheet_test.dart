import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/bank_account_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'withdrawal_support.dart';

/// The employee's one bank account: saved, changed and removed by its owner alone.
///
/// Arrange - Act - Assert throughout.
void main() {
  late MockWallets wallets;
  late MockRequests requests;
  late MyWalletCubit wallet;

  setUpAll(registerWithdrawalFallbacks);

  setUp(() {
    wallets = MockWallets();
    requests = MockRequests();
    registerWithdrawalCubits(wallets, requests);
  });

  tearDown(() async {
    await wallet.close();
    await sl.reset();
  });

  EmployeeWallet shown() => switch (wallet.state) {
    MyWalletLoaded(:final wallet) => wallet,
    _ => fail('no wallet is shown'),
  };

  Future<void> open(
    WidgetTester tester, {
    EmployeeWallet reads = freeWallet,
    Size size = const Size(430, 932),
    double textScale = 1,
  }) async {
    wallet = sl<MyWalletCubit>()..show(reads);
    await pumpApp(
      tester,
      SheetHost(
        open: (context) => showBankAccountSheet(context: context, wallet: wallet),
      ),
      size: size,
      textScale: textScale,
    );
    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, {required String number}) async {
    await tester.enterText(field('اسم صاحب الحساب'), 'سالم علي');
    await tester.enterText(field('اسم المصرف'), 'مصرف الجمهورية');
    await tester.enterText(field('رقم الآيبان (IBAN)'), number);
    await tapOn(tester, button('حفظ الحساب'));
  }

  testWidgets('a wrong IBAN is said here, before anything is sent', (tester) async {
    // Arrange
    await open(tester);

    // Act
    await fill(tester, number: 'LY83002048000020100120362');

    // Assert
    expect(find.text('رقم الآيبان غير صحيح، راجعه رقماً رقماً'), findsOneWidget);
    verifyNever(() => requests.saveBankAccount(any()));
  });

  testWidgets('one copied with spaces is saved cleaned, and the wallet carries it', (tester) async {
    // Arrange
    when(
      () => requests.saveBankAccount(any()),
    ).thenAnswer((_) async => Right(freeWallet.copyWith(bankAccount: savedAccount)));
    await open(tester);

    // Act
    await fill(tester, number: 'ly83 0020 4800 0020 1001 2036 1');

    // Assert
    final sent =
        verify(() => requests.saveBankAccount(captureAny())).captured.single as EmployeeBankAccount;
    expect(sent.iban, iban);
    expect(shown().bankAccount, savedAccount);
    expect(button('حفظ الحساب'), findsNothing);
  });

  testWidgets('a saved one opens filled in', (tester) async {
    // Act
    await open(tester, reads: freeWallet.copyWith(bankAccount: savedAccount));

    // Assert
    expect(typedIn(tester, 'اسم صاحب الحساب'), 'سالم علي');
    expect(typedIn(tester, 'اسم المصرف'), 'مصرف الجمهورية');
    expect(typedIn(tester, 'رقم الآيبان (IBAN)'), 'LY83 0020 4800 0020 1001 2036 1');
  });

  testWidgets('removing asks first', (tester) async {
    // Arrange
    when(requests.removeBankAccount).thenAnswer((_) async => const Right(freeWallet));
    await open(tester, reads: freeWallet.copyWith(bankAccount: savedAccount));

    // Act
    await tapOn(tester, find.text('إزالة'));

    // Assert
    verifyNever(requests.removeBankAccount);

    // Act
    await tester.tap(find.widgetWithText(FilledButton, 'إزالة'));
    await tester.pumpAndSettle();

    // Assert
    expect(shown().bankAccount, isNull);
    expect(button('حفظ الحساب'), findsNothing);
  });

  testWidgets('there is nothing to remove before one is saved', (tester) async {
    // Act
    await open(tester);

    // Assert
    expect(find.text('إزالة'), findsNothing);
  });

  testWidgets('the IBAN is ticked once it is right, and not before', (tester) async {
    // Arrange
    await open(tester);

    // Act
    await tester.enterText(field('رقم الآيبان (IBAN)'), 'LY83002048000020100120362');
    await tester.pump();

    // Assert
    expect(find.byIcon(AppIcons.numberIsRight), findsNothing);

    // Act
    await tester.enterText(field('رقم الآيبان (IBAN)'), 'ly83 0020 4800 0020 1001 2036 1');
    await tester.pump();

    // Assert
    expect(find.byIcon(AppIcons.numberIsRight), findsOneWidget);
  });

  testWidgets('it fits a small phone with large text', (tester) async {
    // Act
    await open(
      tester,
      reads: freeWallet.copyWith(bankAccount: savedAccount),
      size: const Size(320, 640),
      textScale: 1.6,
    );

    // Assert
    expect(tester.takeException(), isNull);
  });

  testWidgets('a refusal from the server stays on the sheet, under its field', (tester) async {
    // Arrange
    when(() => requests.saveBankAccount(any())).thenAnswer(
      (_) async => const Left(
        Failure.server(
          message: 'بيانات غير صحيحة',
          statusCode: 422,
          fieldErrors: {
            'iban': ['رقم الآيبان غير صحيح'],
          },
        ),
      ),
    );
    await open(tester);

    // Act
    await fill(tester, number: iban);

    // Assert
    expect(find.text('رقم الآيبان غير صحيح'), findsOneWidget);
    expect(button('حفظ الحساب'), findsOneWidget);
  });

  group('left before the answer', () {
    Future<void> swipeAway(WidgetTester tester) async {
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pump();
    }

    Future<Completer<Either<Failure, EmployeeWallet>>> saving(WidgetTester tester) async {
      final answer = Completer<Either<Failure, EmployeeWallet>>();
      when(() => requests.saveBankAccount(any())).thenAnswer((_) => answer.future);
      await open(tester);
      await tester.enterText(field('اسم صاحب الحساب'), 'سالم علي');
      await tester.enterText(field('اسم المصرف'), 'مصرف الجمهورية');
      await tester.enterText(field('رقم الآيبان (IBAN)'), iban);
      await tester.ensureVisible(button('حفظ الحساب'));
      await tester.tap(button('حفظ الحساب'));
      await tester.pump();

      return answer;
    }

    testWidgets('a saved account still reaches the wallet', (tester) async {
      // Arrange
      final answer = await saving(tester);
      await swipeAway(tester);
      await tester.pump(const Duration(seconds: 1));

      // Act
      answer.complete(Right(freeWallet.copyWith(bankAccount: savedAccount)));
      await tester.pumpAndSettle();

      // Assert — otherwise the next transfer would go to the account it replaced.
      expect(shown().bankAccount, savedAccount);
    });

    testWidgets('an answer while it is closing does not close the page under it', (tester) async {
      // Arrange
      final answer = await saving(tester);
      await swipeAway(tester);

      // Act
      answer.complete(Right(freeWallet.copyWith(bankAccount: savedAccount)));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('افتح'), findsOneWidget);
      expect(shown().bankAccount, savedAccount);
    });

    testWidgets('a failure is said on the page, and the wallet is read again', (tester) async {
      // Arrange
      final answer = await saving(tester);
      await swipeAway(tester);
      await tester.pump(const Duration(seconds: 1));
      when(
        wallets.myWallet,
      ).thenAnswer((_) async => Right(freeWallet.copyWith(bankAccount: savedAccount)));

      // Act — the answer was lost, not the save.
      answer.complete(const Left(offline));
      await tester.pump();
      await tester.pump();

      // Assert
      expect(find.text(FailureMessages.noConnection), findsOneWidget);
      expect(shown().bankAccount, savedAccount);
      await letMessageGo(tester);
    });
  });

  testWidgets('closed after a lost answer, the wallet is read again', (tester) async {
    // Arrange
    when(() => requests.saveBankAccount(any())).thenAnswer((_) async => const Left(offline));
    when(
      wallets.myWallet,
    ).thenAnswer((_) async => Right(freeWallet.copyWith(bankAccount: savedAccount)));
    await open(tester);
    await fill(tester, number: iban);
    await letMessageGo(tester);

    // Act
    await tapOn(tester, button('رجوع'));

    // Assert
    expect(shown().bankAccount, savedAccount);
  });
}
