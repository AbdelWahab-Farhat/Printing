import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_action_sheet.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_request_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'withdrawal_support.dart';

/// «طلب سحب»: how much, how, and where to.
///
/// Arrange - Act - Assert throughout.
void main() {
  late MockWallets wallets;
  late MockRequests requests;
  late MyWalletCubit wallet;
  late WithdrawalAnswer? closedWith;

  /// What reached the repository, in order.
  late List<WithdrawalRequestDraft> drafts;
  late List<String> tokens;
  late Future<Either<Failure, WithdrawalRequestWrite>> Function() answer;

  const written = WithdrawalRequestWrite(request: openRequest, wallet: openWallet);

  setUpAll(registerWithdrawalFallbacks);

  setUp(() {
    wallets = MockWallets();
    requests = MockRequests();
    drafts = [];
    tokens = [];
    closedWith = null;
    answer = () async => const Right(written);
    registerWithdrawalCubits(wallets, requests);
    when(() => requests.submit(any(), clientToken: any(named: 'clientToken'))).thenAnswer((call) {
      drafts.add(call.positionalArguments.single as WithdrawalRequestDraft);
      tokens.add(call.namedArguments[#clientToken] as String);

      return answer();
    });
  });

  tearDown(() async {
    await wallet.close();
    await sl.reset();
  });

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
        open: (context) async {
          closedWith = await showWithdrawalRequestSheet(context: context, wallet: wallet);
        },
      ),
      size: size,
      textScale: textScale,
    );
    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();
  }

  testWidgets('«كامل المتاح» fills the exact figure', (tester) async {
    // Arrange
    await open(
      tester,
      reads: const EmployeeWallet(balance: '1050.75', available: '1050.75'),
    );

    // Act
    await tapOn(tester, find.text('كامل المتاح'));

    // Assert
    expect(typedIn(tester, 'المبلغ'), '1050.75');
  });

  testWidgets('what would be left follows the amount as it is typed', (tester) async {
    // Arrange
    await open(tester);
    expect(find.text('المتاح الآن'), findsOneWidget);
    expect(find.text('1,000 د.ل'), findsOneWidget);

    // Act
    await tester.enterText(field('المبلغ'), '٤٠٠');
    await tester.pump();

    // Assert
    expect(find.text('المتاح بعد الطلب'), findsOneWidget);
    expect(find.text('600 د.ل'), findsOneWidget);
  });

  testWidgets('cash in Arabic digits goes out in Latin ones, with no bank', (tester) async {
    // Arrange
    await open(tester, reads: freeWallet.copyWith(bankAccount: savedAccount));

    // Act
    await tester.enterText(field('المبلغ'), '٤٠٠٫٥');
    await tester.enterText(field('ملاحظة'), 'قبل الخميس');
    await tapOn(tester, button('إرسال الطلب'));

    // Assert
    expect(
      drafts.single,
      const WithdrawalRequestDraft(
        amount: '400.5',
        method: EmployeeWalletMethod.cash,
        note: 'قبل الخميس',
      ),
    );
    expect(closedWith, const Right<Failure, WithdrawalRequestWrite>(written));
  });

  testWidgets('more than what is available is refused in place, naming it', (tester) async {
    // Arrange — the total covers it, what is available does not.
    await open(tester, reads: openWallet.copyWith(pendingRequest: null));

    // Act
    await tester.enterText(field('المبلغ'), '600.01');
    await tapOn(tester, button('إرسال الطلب'));

    // Assert
    expect(find.text('المتاح 600 د.ل فقط'), findsOneWidget);
    expect(drafts, isEmpty);
  });

  testWidgets('a third decimal is refused in place', (tester) async {
    // Arrange
    await open(tester);

    // Act
    await tester.enterText(field('المبلغ'), '10.555');
    await tapOn(tester, button('إرسال الطلب'));

    // Assert
    expect(find.text('المبلغ بخانتين عشريتين على الأكثر'), findsOneWidget);
    expect(drafts, isEmpty);
  });

  testWidgets('a transfer goes to the saved account unless told otherwise', (tester) async {
    // Arrange
    await open(tester, reads: freeWallet.copyWith(bankAccount: savedAccount));
    await tester.enterText(field('المبلغ'), '400');

    // Act
    await tapOn(tester, find.text('حوالة'));

    // Assert
    expect(find.text('LY83 •••• 0361'), findsOneWidget);
    expect(field('رقم الحساب أو الآيبان'), findsNothing);

    // Act
    await tapOn(tester, button('إرسال الطلب'));

    // Assert
    expect(
      drafts.single,
      const WithdrawalRequestDraft(
        amount: '400',
        method: EmployeeWalletMethod.bankTransfer,
        bankName: 'مصرف الجمهورية',
        accountName: 'سالم علي',
        accountNumber: iban,
      ),
    );
  });

  testWidgets('another account is for this request alone, and is asked for in full', (
    tester,
  ) async {
    // Arrange
    await open(tester, reads: freeWallet.copyWith(bankAccount: savedAccount));
    await tester.enterText(field('المبلغ'), '400');
    await tapOn(tester, find.text('حوالة'));

    // Act
    await tapOn(tester, find.text('حساب آخر'));
    await tapOn(tester, button('إرسال الطلب'));

    // Assert
    expect(find.text('اسم المصرف مطلوب للحوالة'), findsOneWidget);
    expect(find.text('اسم صاحب الحساب مطلوب للحوالة'), findsOneWidget);
    expect(find.text('رقم الحساب مطلوب للحوالة'), findsOneWidget);
    expect(drafts, isEmpty);

    // Act
    await tester.enterText(field('اسم المصرف'), 'مصرف الوحدة');
    await tester.enterText(field('اسم صاحب الحساب'), 'علي سالم');
    await tester.enterText(field('رقم الحساب أو الآيبان'), '٠٠١٢٣٤٥٦٧٨');
    await tapOn(tester, button('إرسال الطلب'));

    // Assert
    expect(drafts.single.bankName, 'مصرف الوحدة');
    expect(drafts.single.accountName, 'علي سالم');
    expect(drafts.single.accountNumber, '0012345678');
  });

  testWidgets('with none saved, saving one from here keeps the amount and the note', (
    tester,
  ) async {
    // Arrange
    when(
      () => requests.saveBankAccount(any()),
    ).thenAnswer((_) async => Right(freeWallet.copyWith(bankAccount: savedAccount)));
    await open(tester);
    await tester.enterText(field('المبلغ'), '400');
    await tester.enterText(field('ملاحظة'), 'قبل الخميس');
    await tapOn(tester, find.text('حوالة'));

    // Act
    await tapOn(tester, find.text('حفظ حسابي المصرفي'));
    await tester.enterText(field('اسم صاحب الحساب').last, 'سالم علي');
    await tester.enterText(field('اسم المصرف').last, 'مصرف الجمهورية');
    await tester.enterText(field('رقم الآيبان (IBAN)'), iban);
    await tapOn(tester, button('حفظ الحساب'));

    // Assert
    expect(typedIn(tester, 'المبلغ'), '400');
    expect(typedIn(tester, 'ملاحظة'), 'قبل الخميس');
    expect(find.text('LY83 •••• 0361'), findsOneWidget);

    // Act
    await tapOn(tester, button('إرسال الطلب'));

    // Assert
    expect(drafts.single.accountNumber, iban);
    expect(drafts.single.note, 'قبل الخميس');
  });

  testWidgets('after a lost connection the retry carries the same token', (tester) async {
    // Arrange
    await open(tester);
    await tester.enterText(field('المبلغ'), '400');
    answer = () async => const Left(offline);

    // Act
    await tapOn(tester, button('إرسال الطلب'));

    // Assert
    expect(find.text(FailureMessages.noConnection), findsOneWidget);
    expect(typedIn(tester, 'المبلغ'), '400');
    await letMessageGo(tester);

    // Act
    answer = () async => const Right(written);
    await tapOn(tester, button('إرسال الطلب'));

    // Assert
    expect(tokens, hasLength(2));
    expect(tokens.first, isNotEmpty);
    expect(tokens.last, tokens.first);
    expect(closedWith, const Right<Failure, WithdrawalRequestWrite>(written));
  });

  testWidgets('a changed amount after a lost connection is another request, not the first again', (
    tester,
  ) async {
    // Arrange
    await open(tester);
    answer = () async => const Left(offline);
    await tester.enterText(field('المبلغ'), '400');
    await tapOn(tester, button('إرسال الطلب'));
    await letMessageGo(tester);

    // Act
    await tester.enterText(field('المبلغ'), '250');
    await tapOn(tester, button('إرسال الطلب'));
    await letMessageGo(tester);
    await tester.enterText(field('المبلغ'), '400');
    await tapOn(tester, button('إرسال الطلب'));
    await letMessageGo(tester);

    // Assert — the server answers a known token with its first request, whatever is asked now.
    expect(drafts.map((draft) => draft.amount), ['400', '250', '400']);
    expect(tokens[1], isNot(tokens[0]));
    expect(tokens[2], tokens[0]);
  });

  testWidgets('closed after a lost answer, it says the page may be behind', (tester) async {
    // Arrange
    await open(tester);
    answer = () async => const Left(offline);
    await tester.enterText(field('المبلغ'), '400');
    await tapOn(tester, button('إرسال الطلب'));
    await letMessageGo(tester);

    // Act
    await tapOn(tester, inSheet(button('إلغاء')));

    // Assert — nothing left to say: the sheet has said it.
    expect(closedWith, const Left<Failure?, WithdrawalRequestWrite>(null));
  });

  testWidgets('closed without sending, it answers nothing', (tester) async {
    // Arrange
    await open(tester);

    // Act
    await tapOn(tester, inSheet(button('إلغاء')));

    // Assert
    expect(find.byType(BottomSheet), findsNothing);
    expect(closedWith, isNull);
  });

  testWidgets('a second tap while it is being sent sends nothing more', (tester) async {
    // Arrange
    final sending = Completer<Either<Failure, WithdrawalRequestWrite>>();
    answer = () => sending.future;
    await open(tester);
    await tester.enterText(field('المبلغ'), '400');
    await tester.ensureVisible(button('إرسال الطلب'));

    // Act
    await tester.tap(button('إرسال الطلب'));
    await tester.pump();
    await tester.tap(button('إرسال الطلب'), warnIfMissed: false);
    await tester.pump();
    sending.complete(const Right(written));
    await tester.pumpAndSettle();

    // Assert
    expect(drafts, hasLength(1));
  });

  testWidgets('what the server refuses is said under its own field', (tester) async {
    // Arrange
    await open(tester);
    await tester.enterText(field('المبلغ'), '400');
    answer = () async => const Left(
      Failure.server(
        message: 'بيانات غير صحيحة',
        statusCode: 422,
        fieldErrors: {
          'amount': ['المبلغ أكبر من الحد المسموح'],
        },
      ),
    );

    // Act
    await tapOn(tester, button('إرسال الطلب'));

    // Assert
    expect(find.text('المبلغ أكبر من الحد المسموح'), findsOneWidget);
    expect(closedWith, isNull);
    expect(button('إرسال الطلب'), findsOneWidget);
  });

  testWidgets('fits a narrow phone with enlarged text', (tester) async {
    // Arrange
    await open(
      tester,
      reads: freeWallet.copyWith(bankAccount: savedAccount),
      size: const Size(320, 640),
      textScale: 1.6,
    );

    // Act
    await tapOn(tester, find.text('حوالة'));
    await tapOn(tester, find.text('حساب آخر'));

    // Assert
    expect(tester.takeException(), isNull);
  });
}
