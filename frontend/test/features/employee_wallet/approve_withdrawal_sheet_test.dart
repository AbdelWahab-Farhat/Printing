import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/attachment_picker.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/approve_withdrawal_sheet.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/reject_withdrawal_sheet.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_action_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'withdrawal_support.dart';

/// «اعتماد وصرف» and «رفض الطلب»: finance answering one request.
void main() {
  late MockRequests requests;
  WithdrawalAnswer? answered;

  final cash = waiting.copyWith(
    method: 'cash',
    methodLabel: 'كاش',
    bankName: null,
    accountName: null,
    accountNumber: null,
  );
  final paid = WithdrawalRequestWrite(
    request: waiting.copyWith(status: 'approved', statusLabel: 'تم الصرف', canDecide: false),
    wallet: freeWallet,
  );

  setUpAll(registerWithdrawalFallbacks);

  setUp(() async {
    await sl.reset();
    answered = null;
    requests = MockRequests();
    registerWithdrawalCubits(MockWallets(), requests);
    registerTreasury();
    sl.registerSingleton<AttachmentPicker>(const PickedReceipt());
  });

  tearDown(() => sl.reset());

  void answerApproval(Future<Either<Failure, WithdrawalRequestWrite>> Function() answer) => when(
    () => requests.approve(any(), any(), clientToken: any(named: 'clientToken')),
  ).thenAnswer((_) => answer());

  List<WithdrawalApprovalDraft> sent() => verify(
    () => requests.approve(9, captureAny(), clientToken: any(named: 'clientToken')),
  ).captured.cast<WithdrawalApprovalDraft>();

  Future<void> openApproval(
    WidgetTester tester,
    WithdrawalRequest request, {
    Size size = const Size(430, 932),
    double textScale = 1,
  }) async {
    await pumpApp(
      tester,
      SheetHost(
        open: (context) async =>
            answered = await showApproveWithdrawalSheet(context: context, request: request),
      ),
      size: size,
      textScale: textScale,
    );
    await tapOn(tester, find.text('افتح'));
  }

  Future<void> attachReceipt(WidgetTester tester) async {
    await tapOn(tester, find.text('اختيار الواصل'));
    await tapOn(tester, find.text('مستندات'));
  }

  testWidgets('it says who is paid, how much, and to which account', (tester) async {
    // Arrange
    answerApproval(() async => Right(paid));

    // Act
    await openApproval(tester, waiting);

    // Assert
    expect(find.text('سالم علي'), findsOneWidget);
    expect(find.text('400 د.ل'), findsOneWidget);
    expect(find.text('LY83 0020 4800 0020 1001 2036 1'), findsOneWidget);
    expect(find.byTooltip('نسخ رقم الحساب'), findsOneWidget);
  });

  testWidgets("the treasury's own choice is named, and leaving it sends no account", (
    tester,
  ) async {
    // Arrange
    answerApproval(() async => Right(paid));
    await openApproval(tester, cash);
    expect(find.textContaining('مصرف الجمهورية'), findsOneWidget);

    // Act
    await tapOn(tester, button('اعتماد وصرف'));

    // Assert
    expect(sent().single, const WithdrawalApprovalDraft());
    expect(answered, Right<Failure, WithdrawalRequestWrite>(paid));
  });

  testWidgets('another account can be picked, with a reference', (tester) async {
    // Arrange
    answerApproval(() async => Right(paid));
    await openApproval(tester, cash);
    await tapOn(tester, find.textContaining('مصرف الجمهورية'));
    await tapOn(tester, find.text('مصرف الوحدة').last);
    await tester.enterText(field('رقم المرجع'), ' TR-77 ');

    // Act
    await tapOn(tester, button('اعتماد وصرف'));

    // Assert
    expect(sent().single, const WithdrawalApprovalDraft(treasuryAccountId: 2, reference: 'TR-77'));
  });

  testWidgets('a transfer is not sent without its receipt', (tester) async {
    // Arrange
    answerApproval(() async => Right(paid));
    await openApproval(tester, waiting);

    // Act
    await tapOn(tester, button('اعتماد وصرف'));

    // Assert
    verifyNever(() => requests.approve(any(), any(), clientToken: any(named: 'clientToken')));
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(answered, isNull);
  });

  testWidgets('a transfer goes with its receipt', (tester) async {
    // Arrange
    answerApproval(() async => Right(paid));
    await openApproval(tester, waiting);
    await attachReceipt(tester);

    // Act
    await tapOn(tester, button('اعتماد وصرف'));

    // Assert
    expect(
      sent().single,
      WithdrawalApprovalDraft(
        receiptPath: PickedReceipt.file.path,
        receiptFilename: PickedReceipt.file.name,
      ),
    );
  });

  testWidgets('cash asks for no receipt', (tester) async {
    // Arrange
    answerApproval(() async => Right(paid));

    // Act
    await openApproval(tester, cash);

    // Assert
    expect(find.text('اختيار الواصل'), findsNothing);
  });

  testWidgets('a refusal keeps the sheet and what was typed, and a retry is the same payment', (
    tester,
  ) async {
    // Arrange
    const refused = 'لا يكفي رصيد الحساب';
    answerApproval(() async => const Left(Failure.server(message: refused, statusCode: 422)));
    await openApproval(tester, cash);
    await tester.enterText(field('رقم المرجع'), 'TR-77');

    // Act
    await tapOn(tester, button('اعتماد وصرف'));
    expect(find.text(refused), findsOneWidget);
    await letMessageGo(tester);
    await tapOn(tester, button('اعتماد وصرف'));
    await letMessageGo(tester);

    // Assert
    expect(typedIn(tester, 'رقم المرجع'), 'TR-77');
    final tokens = verify(
      () => requests.approve(9, any(), clientToken: captureAny(named: 'clientToken')),
    ).captured;
    expect(tokens, hasLength(2));
    expect(tokens.first, tokens.last);
  });

  testWidgets('another drawer after a lost answer is not the first payment again', (tester) async {
    // Arrange
    answerApproval(() async => const Left(offline));
    await openApproval(tester, cash);
    await tapOn(tester, button('اعتماد وصرف'));
    await letMessageGo(tester);

    // Act
    await tapOn(tester, find.textContaining('مصرف الجمهورية'));
    await tapOn(tester, find.text('مصرف الوحدة').last);
    await tapOn(tester, button('اعتماد وصرف'));
    await letMessageGo(tester);

    // Assert — with the same token the server would answer "paid", from the first drawer.
    final tokens = verify(
      () => requests.approve(9, any(), clientToken: captureAny(named: 'clientToken')),
    ).captured;
    expect(tokens, hasLength(2));
    expect(tokens.last, isNot(tokens.first));
  });

  testWidgets('paid while the receipt chooser is open: both close, and the page is told', (
    tester,
  ) async {
    // Arrange
    final payment = Completer<Either<Failure, WithdrawalRequestWrite>>();
    answerApproval(() => payment.future);
    await openApproval(tester, waiting);
    await attachReceipt(tester);
    await tester.ensureVisible(button('اعتماد وصرف'));
    await tester.tap(button('اعتماد وصرف'));
    await tester.pump();
    await tester.ensureVisible(find.text('تغيير الواصل'));
    await tester.tap(find.text('تغيير الواصل'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('مستندات'), findsOneWidget);

    // Act
    payment.complete(Right(paid));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(BottomSheet), findsNothing);
    expect(answered, Right<Failure, WithdrawalRequestWrite>(paid));
    expect(find.text('افتح'), findsOneWidget);
  });

  testWidgets('the account refused by the server says so under its box', (tester) async {
    // Arrange
    answerApproval(
      () async => const Left(
        Failure.server(
          message: 'الحساب غير موجود',
          statusCode: 422,
          fieldErrors: {
            'treasury_account_id': ['الحساب غير موجود'],
          },
        ),
      ),
    );
    await openApproval(tester, cash);

    // Act
    await tapOn(tester, button('اعتماد وصرف'));

    // Assert
    expect(find.text('الحساب غير موجود'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('already answered: the sheet closes and hands the refusal over', (tester) async {
    // Arrange
    const late = Failure.server(message: 'صُرف هذا الطلب من قبل', statusCode: 409);
    answerApproval(() async => const Left(late));
    await openApproval(tester, cash);

    // Act
    await tapOn(tester, button('اعتماد وصرف'));

    // Assert
    expect(find.byType(BottomSheet), findsNothing);
    expect(answered, const Left<Failure, WithdrawalRequestWrite>(late));
  });

  testWidgets('left while paying: the answer still reaches whoever opened it', (tester) async {
    // Arrange
    final payment = Completer<Either<Failure, WithdrawalRequestWrite>>();
    answerApproval(() => payment.future);
    await openApproval(tester, cash);
    await tester.tap(button('اعتماد وصرف'));
    await tester.pump();

    // Act
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(BottomSheet), findsNothing);
    expect(answered, isNull);
    payment.complete(Right(paid));
    await tester.pumpAndSettle();

    // Assert — the page under the sheet is still there: only the sheet was closed.
    expect(answered, Right<Failure, WithdrawalRequestWrite>(paid));
    expect(find.text('افتح'), findsOneWidget);
  });

  testWidgets('it fits a small phone with large text', (tester) async {
    // Arrange
    answerApproval(() async => Right(paid));

    // Act
    await openApproval(
      tester,
      waiting.copyWith(amount: '12345678.50'),
      size: const Size(320, 640),
      textScale: 1.5,
    );

    // Assert
    expect(tester.takeException(), isNull);
  });

  group('refusing', () {
    Future<void> openRefusal(WidgetTester tester) async {
      await pumpApp(
        tester,
        SheetHost(
          open: (context) async =>
              answered = await showRejectWithdrawalSheet(context: context, request: waiting),
        ),
      );
      await tapOn(tester, find.text('افتح'));
    }

    testWidgets('it says whose request is refused, and for how much', (tester) async {
      // Act
      await openRefusal(tester);

      // Assert
      expect(find.text('سالم علي'), findsOneWidget);
      expect(find.text('400 د.ل'), findsOneWidget);
      expect(find.textContaining('LY83'), findsNothing);
    });

    testWidgets('it needs a reason', (tester) async {
      // Arrange
      await openRefusal(tester);

      // Act
      await tapOn(tester, button('رفض الطلب'));

      // Assert
      expect(find.text('سبب الرفض مطلوب'), findsOneWidget);
      verifyNever(() => requests.reject(any(), reason: any(named: 'reason')));
    });

    testWidgets('a reason past 500 characters is said before it is sent', (tester) async {
      // Arrange
      await openRefusal(tester);
      await tester.enterText(field('سبب الرفض'), 'س' * 501);

      // Act
      await tapOn(tester, button('رفض الطلب'));

      // Assert
      expect(find.text('السبب طويل جداً'), findsOneWidget);
      verifyNever(() => requests.reject(any(), reason: any(named: 'reason')));
    });

    testWidgets('it goes trimmed, and hands the answer over', (tester) async {
      // Arrange
      final refused = WithdrawalRequestWrite(
        request: waiting.copyWith(status: 'rejected', statusLabel: 'مرفوض', canDecide: false),
        wallet: freeWallet,
      );
      when(() => requests.reject(9, reason: 'الرقم ناقص')).thenAnswer((_) async => Right(refused));
      await openRefusal(tester);
      await tester.enterText(field('سبب الرفض'), '  الرقم ناقص ');

      // Act
      await tapOn(tester, button('رفض الطلب'));

      // Assert
      expect(answered, Right<Failure, WithdrawalRequestWrite>(refused));
    });
  });
}
