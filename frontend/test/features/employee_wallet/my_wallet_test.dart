import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_tab_bar.dart';
import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/views/my_wallet_page.dart';
import 'package:dayaa/features/investors/presentation/widgets/investor_money_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'withdrawal_support.dart';

/// «محفظتي»: what is available, the open request, the bank account, and the two histories.
///
/// Arrange - Act - Assert throughout.
void main() {
  late MockWallets wallets;
  late MockRequests requests;

  const credit = EmployeeWalletEntry(
    id: 4,
    type: 'credit',
    typeLabel: 'مستحق',
    direction: 'in',
    amount: '2500.00',
    categoryName: 'رواتب',
  );

  setUpAll(registerWithdrawalFallbacks);

  setUp(() {
    wallets = MockWallets();
    requests = MockRequests();
    arrangeEmptyLists(wallets, requests);
    registerWithdrawalCubits(wallets, requests);
  });

  tearDown(() => sl.reset());

  void walletReads(EmployeeWallet wallet) =>
      when(wallets.myWallet).thenAnswer((_) async => Right(wallet));

  bool isOn(WidgetTester tester, String label) =>
      tester.widget<AppButton>(button(label)).onPressed != null;

  /// No button to press, but its name is still where it was, with why beside it.
  void expectLocked(WidgetTester tester, String reason) {
    expect(button('طلب سحب'), findsNothing);
    expect(find.text('طلب سحب'), findsOneWidget);
    expect(find.text(reason), findsOneWidget);
    expect(
      tester.getSemantics(find.text('طلب سحب')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
  }

  group('the card', () {
    testWidgets('available is the large figure, with the total and the reserved under it', (
      tester,
    ) async {
      // Arrange
      walletReads(openWallet);

      // Act
      await pumpApp(tester, const MyWalletPage());

      // Assert
      final hero = tester.widget<InvestorMoneyTile>(find.byType(InvestorMoneyTile));
      expect(hero.label, 'الرصيد المتاح');
      expect(hero.amount, '600.00');
      expect(find.text('الرصيد الكلي'), findsOneWidget);
      expect(find.text('1,000 د.ل'), findsOneWidget);
      expect(find.text('محجوز'), findsOneWidget);
      // The card's reserved figure, and the open request's own.
      expect(find.text('400 د.ل'), findsNWidgets(2));
    });

    testWidgets('«طلب سحب» is off, with its reason, while a request is open', (tester) async {
      // Arrange
      walletReads(openWallet);

      // Act
      await pumpApp(tester, const MyWalletPage());

      // Assert
      expectLocked(tester, 'متاح بعد البتّ في طلبك المفتوح');
    });

    testWidgets('off when nothing is available', (tester) async {
      // Arrange
      walletReads(const EmployeeWallet(balance: '0.00', available: '0.00'));

      // Act
      await pumpApp(tester, const MyWalletPage());

      // Assert
      expectLocked(tester, 'لا رصيد متاح للسحب الآن');
    });

    testWidgets('off for a debt, and it says why', (tester) async {
      // Arrange
      walletReads(const EmployeeWallet(balance: '-75.00', available: '-75.00'));

      // Act
      await pumpApp(tester, const MyWalletPage());

      // Assert
      expectLocked(tester, 'رصيدك مدين، ويعود السحب بعد سداده');
    });

    testWidgets('on with money available, and no reason under it', (tester) async {
      // Arrange
      walletReads(freeWallet);

      // Act
      await pumpApp(tester, const MyWalletPage());

      // Assert
      expect(isOn(tester, 'طلب سحب'), isTrue);
      expect(find.textContaining('متاح بعد'), findsNothing);
    });

    testWidgets('a server from before the requests shows the balance and its movements alone', (
      tester,
    ) async {
      // Arrange
      walletReads(const EmployeeWallet(balance: '1500.00'));

      // Act
      await pumpApp(tester, const MyWalletPage());

      // Assert
      expect(tester.widget<InvestorMoneyTile>(find.byType(InvestorMoneyTile)).amount, '1500.00');
      expect(button('طلب سحب'), findsNothing);
      expect(find.text('الحساب المصرفي'), findsNothing);
      expect(find.byType(AppTabBar), findsNothing);
    });
  });

  group('asking', () {
    testWidgets('a sent request appears on the page at once, with the money set aside', (
      tester,
    ) async {
      // Arrange
      walletReads(freeWallet);
      when(
        () => requests.submit(any(), clientToken: any(named: 'clientToken')),
      ).thenAnswer(
        (_) async => const Right(WithdrawalRequestWrite(request: openRequest, wallet: openWallet)),
      );
      await pumpApp(tester, const MyWalletPage());

      // Act
      await tapOn(tester, button('طلب سحب'));
      await tester.enterText(field('المبلغ'), '400');
      await tapOn(tester, button('إرسال الطلب'));

      // Assert
      expect(tester.widget<InvestorMoneyTile>(find.byType(InvestorMoneyTile)).amount, '600.00');
      expect(find.text('طلب سحب · حوالة'), findsOneWidget);
      expect(find.text('أُرسل طلبك'), findsOneWidget);
      verify(wallets.myWallet).called(1);
      await letMessageGo(tester);
    });

    testWidgets('a request whose answer was lost is on the page once the sheet is closed', (
      tester,
    ) async {
      // Arrange — it arrived; only the answer did not.
      walletReads(freeWallet);
      when(() => requests.submit(any(), clientToken: any(named: 'clientToken'))).thenAnswer((
        _,
      ) async {
        walletReads(openWallet);

        return const Left(offline);
      });
      await pumpApp(tester, const MyWalletPage());
      await tapOn(tester, button('طلب سحب'));
      await tester.enterText(field('المبلغ'), '400');
      await tapOn(tester, button('إرسال الطلب'));
      await letMessageGo(tester);

      // Act
      await tapOn(tester, inSheet(button('إلغاء')));

      // Assert — read again, and the failure is not said a second time.
      expect(find.text('طلب سحب · حوالة'), findsOneWidget);
      expect(find.text(FailureMessages.noConnection), findsNothing);
    });
  });

  group('the open request', () {
    testWidgets('says how much, how, and to which account', (tester) async {
      // Arrange
      walletReads(openWallet);

      // Act
      await pumpApp(tester, const MyWalletPage());

      // Assert
      expect(find.text('طلب سحب · حوالة'), findsOneWidget);
      expect(find.textContaining('LY83 •••• 0361'), findsWidgets);
      expect(find.textContaining(iban), findsNothing);
    });

    testWidgets('cancelling asks first, then the card goes and available grows', (tester) async {
      // Arrange
      walletReads(openWallet);
      when(() => requests.cancel(9)).thenAnswer(
        (_) async => Right(
          WithdrawalRequestWrite(
            request: openRequest.copyWith(
              status: 'cancelled',
              statusLabel: 'ملغى',
              canCancel: false,
            ),
            wallet: freeWallet,
          ),
        ),
      );
      await pumpApp(tester, const MyWalletPage());

      // Act
      await tapOn(tester, find.text('إلغاء الطلب'));

      // Assert
      verifyNever(() => requests.cancel(any()));

      // Act
      await tester.tap(find.widgetWithText(FilledButton, 'إلغاء الطلب'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('طلب سحب · حوالة'), findsNothing);
      expect(tester.widget<InvestorMoneyTile>(find.byType(InvestorMoneyTile)).amount, '1000.00');
      expect(isOn(tester, 'طلب سحب'), isTrue);
      expect(find.text('أُلغي طلبك'), findsOneWidget);
      await letMessageGo(tester);
    });

    testWidgets('changing your mind sends nothing', (tester) async {
      // Arrange
      walletReads(openWallet);
      await pumpApp(tester, const MyWalletPage());

      // Act
      await tapOn(tester, find.text('إلغاء الطلب'));
      await tester.tap(find.text('رجوع'));
      await tester.pumpAndSettle();

      // Assert
      verifyNever(() => requests.cancel(any()));
      expect(find.text('طلب سحب · حوالة'), findsOneWidget);
    });

    testWidgets('a second tap while it is being cancelled asks nothing more', (tester) async {
      // Arrange
      final cancelling = Completer<Either<Failure, WithdrawalRequestWrite>>();
      walletReads(openWallet);
      when(() => requests.cancel(9)).thenAnswer((_) => cancelling.future);
      await pumpApp(tester, const MyWalletPage());
      await tapOn(tester, find.text('إلغاء الطلب'));
      await tester.tap(find.widgetWithText(FilledButton, 'إلغاء الطلب'));
      // The button's spinner never settles, so the frames are counted: one starts the dialog's
      // leaving, the next ends it.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Act
      await tester.tap(find.text('إلغاء الطلب'), warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Assert
      expect(find.text('إلغاء طلب السحب'), findsNothing);
      verify(() => requests.cancel(9)).called(1);

      // Act
      cancelling.complete(const Left(offline));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('طلب سحب · حوالة'), findsOneWidget);
      await letMessageGo(tester);
    });

    testWidgets('paid while the employee was cancelling: it says so and reads the page again', (
      tester,
    ) async {
      // Arrange
      walletReads(openWallet);
      await pumpApp(tester, const MyWalletPage());
      when(() => requests.cancel(9)).thenAnswer(
        (_) async => const Left(
          Failure.server(message: 'صُرف هذا الطلب من قبل', statusCode: 409),
        ),
      );
      walletReads(const EmployeeWallet(balance: '600.00', available: '600.00'));

      // Act
      await tapOn(tester, find.text('إلغاء الطلب'));
      await tester.tap(find.widgetWithText(FilledButton, 'إلغاء الطلب'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('صُرف هذا الطلب من قبل'), findsOneWidget);
      expect(find.text('طلب سحب · حوالة'), findsNothing);
      verify(
        () => wallets.entries(
          any(),
          page: 1,
          filter: any(named: 'filter'),
          search: any(named: 'search'),
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).called(2);
      await letMessageGo(tester);
    });
  });

  group('the bank account', () {
    testWidgets('is shown masked, and opens to be managed', (tester) async {
      // Arrange
      walletReads(freeWallet.copyWith(bankAccount: savedAccount));

      // Act
      await pumpApp(tester, const MyWalletPage());

      // Assert
      expect(find.text('الحساب المصرفي'), findsOneWidget);
      expect(find.textContaining('مصرف الجمهورية'), findsOneWidget);
      expect(find.textContaining('LY83 •••• 0361'), findsOneWidget);
      expect(find.textContaining(iban), findsNothing);

      // Act
      await tapOn(tester, find.text('الحساب المصرفي'));

      // Assert
      expect(typedIn(tester, 'رقم الآيبان (IBAN)'), 'LY83 0020 4800 0020 1001 2036 1');
    });

    testWidgets('with none saved, it offers to add one', (tester) async {
      // Arrange
      walletReads(freeWallet);

      // Act
      await pumpApp(tester, const MyWalletPage());

      // Assert
      expect(find.text('أضف حسابك المصرفي'), findsOneWidget);

      // Act
      await tapOn(tester, find.text('أضف حسابك المصرفي'));

      // Assert
      expect(typedIn(tester, 'رقم الآيبان (IBAN)'), isEmpty);
    });
  });

  group('the histories', () {
    testWidgets('it opens on the movements, read-only', (tester) async {
      // Arrange
      walletReads(freeWallet);
      when(
        () => wallets.entries(
          const EmployeeWalletLedger.mine(),
          page: 1,
          filter: EmployeeWalletEntryFilter.all,
          search: any(named: 'search'),
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) async => Right(pageOf(const [credit])));

      // Act
      await pumpApp(tester, const MyWalletPage());

      // Assert
      expect(find.text('+2,500 د.ل'), findsOneWidget);
      expect(find.text('إلغاء الحركة'), findsNothing);
      verifyNever(() => requests.mine(page: any(named: 'page'), filter: any(named: 'filter')));
    });

    testWidgets('an empty wallet says so', (tester) async {
      // Arrange
      walletReads(freeWallet);

      // Act
      await pumpApp(tester, const MyWalletPage());

      // Assert
      expect(find.text('لم تتحرّك محفظتك بعد'), findsOneWidget);
    });

    testWidgets('«طلبات السحب» shows why one was refused, and a payment that was undone', (
      tester,
    ) async {
      // Arrange
      walletReads(freeWallet);
      when(
        () => requests.mine(page: 1, filter: WithdrawalRequestFilter.all),
      ).thenAnswer(
        (_) async => Right(
          pageOf([
            openRequest.copyWith(
              id: 7,
              status: 'rejected',
              statusLabel: 'مرفوض',
              rejectionReason: 'رقم الحساب لا يطابق الاسم',
              canCancel: false,
            ),
            openRequest.copyWith(
              id: 6,
              status: 'approved',
              statusLabel: 'تم الصرف',
              isPayoutReversed: true,
              canCancel: false,
            ),
          ]),
        ),
      );
      await pumpApp(tester, const MyWalletPage());

      // Act
      await tapOn(tester, find.widgetWithText(Tab, 'طلبات السحب'));

      // Assert
      expect(find.text('مرفوض'), findsOneWidget);
      expect(find.textContaining('رقم الحساب لا يطابق الاسم'), findsOneWidget);
      expect(find.text('أُلغي الصرف'), findsOneWidget);
      // The date range narrows the movements alone.
      expect(find.byTooltip('حسب التاريخ'), findsNothing);
    });

    testWidgets('a past request says where to, why, and both of its days', (tester) async {
      // Arrange
      final sent = DateTime(2026, 12, 18, 10);
      final paid = DateTime(2026, 12, 21, 9);
      walletReads(freeWallet);
      when(
        () => requests.mine(page: 1, filter: WithdrawalRequestFilter.all),
      ).thenAnswer(
        (_) async => Right(
          pageOf([paidTransfer.copyWith(note: 'لإيجار البيت', createdAt: sent, decidedAt: paid)]),
        ),
      );
      await pumpApp(tester, const MyWalletPage());

      // Act
      await tapOn(tester, find.widgetWithText(Tab, 'طلبات السحب'));

      // Assert
      expect(find.textContaining('LY83 •••• 0361'), findsOneWidget);
      expect(find.text('لإيجار البيت'), findsOneWidget);
      expect(
        find.text('أُرسل ${sent.shortDayLabel} · صُرف ${paid.shortDayLabel}'),
        findsOneWidget,
      );
    });

    testWidgets('a paid transfer opens its receipt, and cash has none to open', (tester) async {
      // Arrange
      walletReads(freeWallet);
      when(
        () => requests.mine(page: 1, filter: WithdrawalRequestFilter.all),
      ).thenAnswer(
        (_) async => Right(
          pageOf([
            paidTransfer,
            openRequest.copyWith(
              id: 6,
              method: 'cash',
              methodLabel: 'كاش',
              status: 'approved',
              statusLabel: 'تم الصرف',
              canCancel: false,
            ),
          ]),
        ),
      );
      await pumpApp(tester, const MyWalletPage());
      await tapOn(tester, find.widgetWithText(Tab, 'طلبات السحب'));
      expect(find.text('تم الصرف'), findsNWidgets(3), reason: 'the chip above, and both rows');
      expect(find.text('عرض الواصل'), findsOneWidget);

      // Act
      final receipt = await openReceipt(tester);

      // Assert
      expect(receipt?.url, 'https://example.test/receipts/9.jpg');
      expect(receipt?.filename, 'حوالة.jpg');
    });

    testWidgets('and narrows by status', (tester) async {
      // Arrange
      walletReads(freeWallet);
      await pumpApp(tester, const MyWalletPage());
      await tapOn(tester, find.widgetWithText(Tab, 'طلبات السحب'));
      expect(find.text('لم تطلب سحباً بعد'), findsOneWidget);

      // Act
      await tapOn(tester, find.widgetWithText(FilterOptionChip, 'مرفوضة'));

      // Assert
      verify(
        () => requests.mine(page: 1, filter: WithdrawalRequestFilter.rejected),
      ).called(1);
      expect(find.text('لا طلبات بهذه الحالة'), findsOneWidget);
    });
  });

  testWidgets('fits a narrow phone with enlarged text', (tester) async {
    // Arrange
    walletReads(
      openWallet.copyWith(balance: '1234567.25', held: '234567.25', available: '1000000.00'),
    );
    when(
      () => requests.mine(page: 1, filter: WithdrawalRequestFilter.all),
    ).thenAnswer((_) async => Right(pageOf([paidTransfer, openRequest])));

    // Act
    await pumpApp(tester, const MyWalletPage(), size: const Size(320, 640), textScale: 1.6);
    await tapOn(tester, find.widgetWithText(Tab, 'طلبات السحب'));

    // Assert
    expect(tester.takeException(), isNull);
  });
}
