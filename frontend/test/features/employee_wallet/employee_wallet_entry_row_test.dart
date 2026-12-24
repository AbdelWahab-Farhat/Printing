import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/employee_wallet_entry_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'withdrawal_support.dart';

/// سطر المحفظة: «أجرة المصمم» عنوانُه، ولا يتكرر تحته.
///
/// Arrange - Act - Assert في كل اختبار.
void main() {
  Widget host(EmployeeWalletEntry entry, {VoidCallback? onTap}) => ScreenUtilInit(
    designSize: const Size(430, 932),
    builder: (context, _) => MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: EmployeeWalletEntryRow(entry: entry, onTap: onTap)),
      ),
    ),
  );

  EmployeeWalletEntry entry({required String label, String? category}) => EmployeeWalletEntry.fromJson({
    'id': 1,
    'type': 'credit',
    'type_label': label,
    'direction': 'in',
    'amount': '50.00',
    'category_name': category,
    'notes': 'أجر تصميم D12',
  });

  testWidgets('design pay reads once, as the title', (tester) async {
    // Arrange
    final row = entry(label: 'أجرة المصمم', category: 'أجرة المصمم');

    // Act
    await tester.pumpWidget(host(row));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('أجرة المصمم'), findsOneWidget);
    expect(find.text('أجر تصميم D12'), findsOneWidget);
  });

  testWidgets('any other credit keeps its category under the title', (tester) async {
    // Arrange
    final row = entry(label: 'مستحق', category: 'رواتب');

    // Act
    await tester.pumpWidget(host(row));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('مستحق'), findsOneWidget);
    expect(find.textContaining('رواتب'), findsOneWidget);
    expect(find.text('عرض الواصل'), findsNothing);
  });

  testWidgets('a transfer opens its receipt and not the wallet behind the row', (tester) async {
    // Arrange
    var opened = 0;
    final row = entry(label: 'سحب').copyWith(
      type: 'withdrawal',
      direction: 'out',
      hasReceipt: true,
      receiptIsImage: true,
      receiptUrl: 'https://example.test/receipts/1.jpg',
    );
    await tester.pumpWidget(host(row, onTap: () => opened++));
    await tester.pumpAndSettle();

    // Act
    final receipt = await openReceipt(tester);

    // Assert
    expect(receipt?.url, 'https://example.test/receipts/1.jpg');
    expect(opened, 0);
  });

  testWidgets('when it happened stands at the far edge, with a button beside it or none', (
    tester,
  ) async {
    // Arrange
    final at = DateTime(2026, 12, 20, 16, 42);
    final row = entry(label: 'سحب').copyWith(occurredAt: at);

    for (final onReverse in [null, () {}]) {
      // Act
      await pumpApp(
        tester,
        Scaffold(body: EmployeeWalletEntryRow(entry: row, onReverse: onReverse)),
      );

      // Assert
      expect(tester.getRect(find.text(at.timeLabel)).left, moreOrLessEquals(0, epsilon: 1));
    }
  });

  testWidgets('the receipt and «إلغاء الحركة» fit a narrow phone', (tester) async {
    // Arrange
    final row = entry(label: 'سحب').copyWith(amount: '2500.00', hasReceipt: true);

    // Act
    await pumpApp(
      tester,
      Scaffold(
        body: SingleChildScrollView(child: EmployeeWalletEntryRow(entry: row, onReverse: () {})),
      ),
      size: const Size(320, 640),
    );

    // Assert
    expect(find.text('عرض الواصل'), findsOneWidget);
    expect(find.text('إلغاء الحركة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
