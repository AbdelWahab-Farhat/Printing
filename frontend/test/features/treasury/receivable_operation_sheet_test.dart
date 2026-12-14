import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/presentation/widgets/receivable_operation_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// The receivable sheet — TREASURY-DESIGN §٢٦: the balance previewed before saving, the sides
/// sent the way the server reads them, and a reason always asked for.
/// Arrange - Act - Assert throughout.
void main() {
  const primula = TreasuryAccount(
    id: 6,
    name: 'بريمولا',
    kind: AccountKind.payable,
    kindLabel: 'ذمة مالية',
    isDefault: false,
    isActive: true,
    isSystem: false,
    isSpendable: false,
    isPayable: true,
    isReceivable: true,
    balance: '-4370.00',
  );
  const cashBox = TreasuryAccount(
    id: 1,
    name: 'بريمولا قرجي',
    kind: AccountKind.cash,
    kindLabel: 'كاش',
    isDefault: true,
    isActive: true,
    isSystem: false,
    isSpendable: true,
    balance: '9000.00',
  );

  late Map<String, Object?> sent;

  Future<void> openTheSheet(
    WidgetTester tester,
    OperationKind kind, {
    Failure? answer,
    List<ExpenseCategory> categories = const [],
  }) async {
    sent = {};
    tester.view
      ..physicalSize = const Size(1290, 2796)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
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
                onPressed: () => showReceivableOperationSheet(
                  context: context,
                  kind: kind,
                  fixed: primula,
                  choices: const [cashBox],
                  categories: categories,
                  onSubmit:
                      ({
                        required kind,
                        required amount,
                        required notes,
                        required clientToken,
                        fromAccountId,
                        toAccountId,
                        categoryId,
                        correctsMovementId,
                      }) async {
                        sent = {
                          'kind': kind,
                          'amount': amount,
                          'notes': notes,
                          'from': fromAccountId,
                          'to': toAccountId,
                          'category': categoryId,
                        };

                        return answer;
                      },
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> pickCashBox(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('receivable-other-account')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('بريمولا قرجي —').last);
    await tester.pumpAndSettle();
  }

  testWidgets('the preview carries the balance across zero before anything is saved', (
    tester,
  ) async {
    // Arrange — we owe 4,370
    await openTheSheet(tester, OperationKind.receivablePayment);

    // Act — transfer 5,000 to them
    await tester.enterText(find.byKey(const ValueKey('receivable-amount')), '5000');
    await tester.pump();

    // Assert — they owe us 630 now
    expect(find.text('علينا 4,370 د.ل'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('receivable-preview-after'))).data,
      'لنا 630 د.ل',
    );
  });

  testWidgets('«تحويل إليهم» leaves the money account and arrives on the party', (tester) async {
    // Arrange
    await openTheSheet(tester, OperationKind.receivablePayment);
    await pickCashBox(tester);
    await tester.enterText(find.byKey(const ValueKey('receivable-amount')), '2000');
    await tester.enterText(find.byKey(const ValueKey('receivable-reason')), 'تسديد');

    // Act
    await tester.tap(find.byKey(const ValueKey('receivable-submit')));
    await tester.pumpAndSettle();

    // Assert
    expect(sent['kind'], OperationKind.receivablePayment);
    expect(sent['from'], cashBox.id);
    expect(sent['to'], primula.id);
    expect(sent['amount'], '2000');
    expect(find.byKey(const ValueKey('receivable-submit')), findsNothing);
    // The success toast's own timer.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('«استلام منهم» leaves the party and arrives in the money account', (tester) async {
    // Arrange
    await openTheSheet(tester, OperationKind.receivableReceipt);
    await pickCashBox(tester);
    await tester.enterText(find.byKey(const ValueKey('receivable-amount')), '٥٠٠');
    await tester.enterText(find.byKey(const ValueKey('receivable-reason')), 'اقتراض');

    // Act
    await tester.tap(find.byKey(const ValueKey('receivable-submit')));
    await tester.pumpAndSettle();

    // Assert — Arabic digits arrive as Western ones
    expect(sent['from'], primula.id);
    expect(sent['to'], cashBox.id);
    expect(sent['amount'], '500');
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('a debt against a category sends the category and no other party', (tester) async {
    // Arrange
    const income = ExpenseCategory(
      id: 30,
      name: 'إيرادات وتعويضات أخرى',
      requiresEmployee: false,
      isActive: true,
      isSystem: true,
      isIncome: true,
    );
    await openTheSheet(tester, OperationKind.receivableCharge, categories: const [income]);
    await tester.tap(find.byKey(const ValueKey('receivable-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إيرادات وتعويضات أخرى').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('receivable-amount')), '1000');
    await tester.enterText(find.byKey(const ValueKey('receivable-reason')), 'تعويض تلف');

    // Act
    await tester.tap(find.byKey(const ValueKey('receivable-submit')));
    await tester.pumpAndSettle();

    // Assert
    expect(sent['to'], primula.id);
    expect(sent['from'], isNull);
    expect(sent['category'], income.id);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('nothing is sent without a reason', (tester) async {
    // Arrange
    await openTheSheet(tester, OperationKind.receivablePayment);
    await pickCashBox(tester);
    await tester.enterText(find.byKey(const ValueKey('receivable-amount')), '100');

    // Act
    await tester.tap(find.byKey(const ValueKey('receivable-submit')));
    await tester.pumpAndSettle();

    // Assert
    expect(sent, isEmpty);
    expect(find.text('سبب الحركة مطلوب'), findsOneWidget);
  });

  testWidgets('a refusal stays on the sheet, under its field', (tester) async {
    // Arrange
    const refusal = Failure.server(
      message: 'الرصيد غير كافٍ',
      fieldErrors: {
        'amount': ['الرصيد غير كافٍ'],
      },
    );
    await openTheSheet(tester, OperationKind.receivablePayment, answer: refusal);
    await pickCashBox(tester);
    await tester.enterText(find.byKey(const ValueKey('receivable-amount')), '99999');
    await tester.enterText(find.byKey(const ValueKey('receivable-reason')), 'تحويل');

    // Act
    await tester.tap(find.byKey(const ValueKey('receivable-submit')));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byKey(const ValueKey('receivable-submit')), findsOneWidget);
    expect(find.text('الرصيد غير كافٍ'), findsOneWidget);
  });
}
