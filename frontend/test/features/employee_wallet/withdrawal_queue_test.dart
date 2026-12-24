import 'package:dartz/dartz.dart' hide State;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/attachment_picker.dart';
import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_queue.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'withdrawal_support.dart';

/// «طلبات السحب» in «المعاملات المالية»: what waits for finance, and what was answered.
void main() {
  late MockRequests requests;

  final cash = waiting.copyWith(
    id: 12,
    userId: 7,
    amount: '150.00',
    method: 'cash',
    methodLabel: 'كاش',
    bankName: null,
    accountName: null,
    accountNumber: null,
    note: 'لإيجار البيت',
    employee: const WithdrawalRequestPerson(id: 7, name: 'هدى محمود', code: 'E7'),
  );

  setUpAll(registerWithdrawalFallbacks);

  setUp(() async {
    await sl.reset();
    requests = MockRequests();
    registerWithdrawalCubits(MockWallets(), requests);
    sl.registerSingleton<AttachmentPicker>(const PickedReceipt());
  });

  tearDown(() => sl.reset());

  void answerQueue(List<WithdrawalRequest> items, {int? pending}) {
    when(
      () => requests.queue(
        page: any(named: 'page'),
        filter: any(named: 'filter'),
        search: any(named: 'search'),
      ),
    ).thenAnswer(
      (_) async => Right(pageOf(items, extra: {'pending_count': pending ?? items.length})),
    );
  }

  int timesRead() => verify(
    () => requests.queue(
      page: any(named: 'page'),
      filter: any(named: 'filter'),
      search: any(named: 'search'),
    ),
  ).callCount;

  FilterOptionChip chip(WidgetTester tester, String label) =>
      tester.widget<FilterOptionChip>(find.widgetWithText(FilterOptionChip, label));

  Future<void> open(
    WidgetTester tester, {
    List<String> permissions = const ['users.wallet.approve_withdrawal'],
    int reader = 1,
    Size size = const Size(430, 932),
    double textScale = 1,
  }) async {
    signIn(permissions, id: reader);
    await pumpApp(
      tester,
      const Scaffold(body: WithdrawalQueue()),
      size: size,
      textScale: textScale,
    );
  }

  group('reading', () {
    testWidgets('it opens on what waits, with how many wait', (tester) async {
      // Arrange
      answerQueue([waiting, cash], pending: 5);

      // Act
      await open(tester);

      // Assert
      verify(
        () => requests.queue(
          page: 1,
          filter: WithdrawalRequestFilter.pending,
          search: any(named: 'search'),
        ),
      ).called(1);
      expect(chip(tester, 'معلّقة').isSelected, isTrue);
      expect(chip(tester, 'معلّقة').count, 5);
      expect(chip(tester, 'مرفوضة').count, isNull);
      expect(find.text('الكل'), findsNothing);
    });

    testWidgets('a card says who, how much, how, when, why and where to', (tester) async {
      // Arrange
      answerQueue([waiting, cash]);

      // Act
      await open(tester);

      // Assert
      expect(find.text('سالم علي'), findsOneWidget);
      expect(find.textContaining('E4 · أُرسل'), findsOneWidget);
      expect(find.text('حوالة'), findsOneWidget);
      expect(find.text('كاش'), findsOneWidget);
      expect(find.text('400 د.ل'), findsOneWidget);
      expect(find.textContaining('أُرسل'), findsNWidgets(2));
      expect(find.text('مصرف الجمهورية · سالم علي'), findsOneWidget);
      expect(find.text('LY83 0020 4800 0020 1001 2036 1'), findsOneWidget);
      expect(find.text('هدى محمود'), findsOneWidget);
      expect(find.text('لإيجار البيت'), findsOneWidget);
    });

    testWidgets('the account number is copied whole, as the bank takes it', (tester) async {
      // Arrange
      answerQueue([waiting]);
      await open(tester);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
        call,
      ) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }

        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      // Act
      await tapOn(tester, find.byTooltip('نسخ رقم الحساب'));

      // Assert
      expect(copied, iban);
      expect(find.text('نُسخ رقم الحساب'), findsOneWidget);
      await letMessageGo(tester);
    });

    testWidgets('a masked number has nothing to copy', (tester) async {
      // Arrange
      answerQueue([waiting.copyWith(accountNumber: 'LY83 •••• 0361', canDecide: false)]);

      // Act
      await open(tester, permissions: const ['users.wallet.view']);

      // Assert
      expect(find.text('LY83 •••• 0361'), findsOneWidget);
      expect(find.byTooltip('نسخ رقم الحساب'), findsNothing);
    });

    testWidgets('a paid transfer opens its receipt and not the wallet behind it', (tester) async {
      // Arrange — a reader who may open the wallets: the whole card is a button for them.
      answerQueue([paidTransfer.copyWith(employee: waiting.employee), cash]);
      await open(
        tester,
        permissions: const ['users.wallet.approve_withdrawal', 'users.wallet.view'],
      );
      expect(find.text('عرض الواصل'), findsOneWidget);

      // Act
      final receipt = await openReceipt(tester);

      // Assert
      expect(receipt?.url, 'https://example.test/receipts/9.jpg');
      expect(tester.takeException(), isNull);
    });

    testWidgets('a status chip asks for that status alone', (tester) async {
      // Arrange
      answerQueue([waiting]);
      await open(tester);

      // Act
      await tapOn(tester, find.text('مرفوضة'));

      // Assert
      verify(
        () => requests.queue(
          page: 1,
          filter: WithdrawalRequestFilter.rejected,
          search: any(named: 'search'),
        ),
      ).called(1);
    });

    testWidgets('searching keeps the status', (tester) async {
      // Arrange
      answerQueue([waiting]);
      await open(tester);

      // Act
      await tester.enterText(find.byType(TextField), 'سالم');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      // Assert
      verify(
        () => requests.queue(page: 1, filter: WithdrawalRequestFilter.pending, search: 'سالم'),
      ).called(1);
    });

    testWidgets('an answered request says who answered, when and why', (tester) async {
      // Arrange
      answerQueue([
        waiting.copyWith(
          status: 'rejected',
          statusLabel: 'مرفوض',
          rejectionReason: 'الرقم ناقص',
          canDecide: false,
          decider: const WithdrawalRequestPerson(id: 2, name: 'ليلى'),
          decidedAt: DateTime(2026, 12, 21, 9),
        ),
      ]);

      // Act
      await open(tester);

      // Assert
      expect(find.text('مرفوض'), findsOneWidget);
      expect(find.text('سبب الرفض: الرقم ناقص'), findsOneWidget);
      expect(find.textContaining('ليلى'), findsOneWidget);
      expect(button('اعتماد وصرف'), findsNothing);
      // Nothing is left to transfer, so the number is only there to be recognised.
      expect(find.textContaining('LY83 •••• 0361'), findsOneWidget);
      expect(find.byTooltip('نسخ رقم الحساب'), findsNothing);
    });

    testWidgets('a cancelled request, which nobody decided, says when it was sent', (tester) async {
      // Arrange
      answerQueue([waiting.copyWith(status: 'cancelled', statusLabel: 'ملغى', canDecide: false)]);

      // Act
      await open(tester);

      // Assert
      expect(find.text('ملغى'), findsOneWidget);
      expect(find.textContaining('أُرسل'), findsOneWidget);
    });

    testWidgets('nothing waits', (tester) async {
      // Arrange
      answerQueue(const []);

      // Act
      await open(tester);

      // Assert
      expect(find.text('لا طلبات معلّقة'), findsOneWidget);
    });

    testWidgets('it fits a small phone with large text', (tester) async {
      // Arrange
      answerQueue([
        waiting.copyWith(
          amount: '12345678.50',
          employee: const WithdrawalRequestPerson(
            id: 4,
            name: 'عبدالرحمن محمد عبدالسلام المنتصر',
            code: 'E1204',
          ),
        ),
      ]);

      // Act
      await open(tester, size: const Size(320, 640), textScale: 1.5);

      // Assert
      expect(tester.takeException(), isNull);
    });

    testWidgets('and so does an answered one', (tester) async {
      // Arrange
      answerQueue([
        paidTransfer.copyWith(
          amount: '12345678.50',
          employee: const WithdrawalRequestPerson(
            id: 4,
            name: 'عبدالرحمن محمد عبدالسلام المنتصر',
            code: 'E1204',
          ),
          decider: const WithdrawalRequestPerson(id: 2, name: 'عبدالرحمن محمد عبدالسلام'),
        ),
      ]);

      // Act
      await open(tester, size: const Size(320, 640), textScale: 1.5);

      // Assert
      expect(tester.takeException(), isNull);
    });
  });

  group('who may decide', () {
    testWidgets('a reader without the permission sees no buttons', (tester) async {
      // Arrange
      answerQueue([waiting.copyWith(canDecide: false)]);

      // Act
      await open(tester, permissions: const ['users.wallet.view']);

      // Assert
      expect(button('رفض'), findsNothing);
      expect(button('اعتماد وصرف'), findsNothing);
      expect(find.text('طلبك أنت، ويبتّ فيه شخص آخر'), findsNothing);
    });

    testWidgets("one's own request says another person decides it", (tester) async {
      // Arrange
      answerQueue([waiting.copyWith(canDecide: false)]);

      // Act
      await open(tester, reader: 4);

      // Assert
      expect(button('اعتماد وصرف'), findsNothing);
      expect(find.text('طلبك أنت، ويبتّ فيه شخص آخر'), findsOneWidget);
    });
  });

  group('deciding', () {
    testWidgets('paying takes the request off what waits and lowers the count', (tester) async {
      // Arrange
      answerQueue([waiting, cash], pending: 2);
      when(() => requests.approve(12, any(), clientToken: any(named: 'clientToken'))).thenAnswer(
        (_) async => Right(
          WithdrawalRequestWrite(
            request: cash.copyWith(status: 'approved', statusLabel: 'تم الصرف', canDecide: false),
            wallet: freeWallet,
          ),
        ),
      );
      await open(tester);

      // Act
      await tapOn(tester, button('اعتماد وصرف').last);
      await tapOn(tester, inSheet(button('اعتماد وصرف')));

      // Assert
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('هدى محمود'), findsNothing);
      expect(find.text('سالم علي'), findsOneWidget);
      expect(chip(tester, 'معلّقة').count, 1);
      expect(find.text('تم صرف الطلب'), findsOneWidget);
      expect(timesRead(), 1);
      await letMessageGo(tester);
    });

    testWidgets('refusing sends the reason and takes it off too', (tester) async {
      // Arrange
      answerQueue([waiting]);
      when(() => requests.reject(9, reason: 'الرقم ناقص')).thenAnswer(
        (_) async => Right(
          WithdrawalRequestWrite(
            request: waiting.copyWith(
              status: 'rejected',
              statusLabel: 'مرفوض',
              rejectionReason: 'الرقم ناقص',
              canDecide: false,
            ),
            wallet: freeWallet,
          ),
        ),
      );
      await open(tester);

      // Act
      await tapOn(tester, button('رفض'));
      await tester.enterText(field('سبب الرفض'), ' الرقم ناقص ');
      await tapOn(tester, inSheet(button('رفض الطلب')));

      // Assert
      expect(find.text('سالم علي'), findsNothing);
      expect(chip(tester, 'معلّقة').count, 0);
      expect(find.text('رُفض الطلب'), findsOneWidget);
      await letMessageGo(tester);
    });

    testWidgets('a request cancelled meanwhile closes the sheet and reads the queue again', (
      tester,
    ) async {
      // Arrange
      answerQueue([cash]);
      when(() => requests.approve(12, any(), clientToken: any(named: 'clientToken'))).thenAnswer((
        _,
      ) async {
        answerQueue(const []);

        return const Left(Failure.server(message: 'ألغى الموظف هذا الطلب', statusCode: 409));
      });
      await open(tester);

      // Act
      await tapOn(tester, button('اعتماد وصرف'));
      await tapOn(tester, inSheet(button('اعتماد وصرف')));

      // Assert
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('ألغى الموظف هذا الطلب'), findsOneWidget);
      expect(find.text('لا طلبات معلّقة'), findsOneWidget);
      expect(chip(tester, 'معلّقة').count, 0);
      await letMessageGo(tester);
    });

    testWidgets('a payment whose answer was lost is off the list once the sheet is closed', (
      tester,
    ) async {
      // Arrange — it was paid; only the answer did not arrive.
      answerQueue([cash]);
      when(() => requests.approve(12, any(), clientToken: any(named: 'clientToken'))).thenAnswer((
        _,
      ) async {
        answerQueue(const []);

        return const Left(offline);
      });
      await open(tester);
      await tapOn(tester, button('اعتماد وصرف'));
      await tapOn(tester, inSheet(button('اعتماد وصرف')));
      await letMessageGo(tester);

      // Act
      await tapOn(tester, inSheet(button('إلغاء')));

      // Assert
      expect(find.text('لا طلبات معلّقة'), findsOneWidget);
      expect(find.text(FailureMessages.noConnection), findsNothing);
    });
  });
}
