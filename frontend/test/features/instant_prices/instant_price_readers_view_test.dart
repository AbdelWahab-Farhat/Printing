import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/presentation/widgets/instant_price_readers_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// «الاطلاع على الأسعار» on the product page — owner's decision 5; INSTANT-PRICES-HANDOVER.md §4.9.
///
/// Arrange - Act - Assert throughout.
void main() {
  Widget host(InstantPriceReadership readership) {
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
        home: Scaffold(body: InstantPriceReadersView(readership: readership)),
      ),
    );
  }

  testWidgets('the latest change, the counts and each employee', (tester) async {
    // Arrange
    final readership = InstantPriceReadership.fromJson(const {
      'revision': {
        'id': 3,
        'created_at': '2026-11-02T09:00:00.000000Z',
        'changed_by': {'id': 1, 'name': 'مدير الأسعار'},
        'price': {'min': '36.000', 'max': '36.000'},
        'previous': {'min': '32.000', 'max': '32.000'},
        'summary': 'تم تحديث السعر',
      },
      'counts': {'seen': 1, 'not_seen': 1, 'not_required': 0},
      'employees': [
        {'id': 5, 'name': 'سالم', 'status': 'seen', 'seen_at': '2026-11-02T11:00:00.000000Z'},
        {'id': 6, 'name': 'مروان', 'status': 'not_seen', 'seen_at': null},
      ],
    });

    // Act
    await tester.pumpWidget(host(readership));

    // Assert
    expect(find.text('تم تحديث السعر — 32 د.ل ← 36 د.ل'), findsOneWidget);
    expect(find.textContaining('بواسطة مدير الأسعار'), findsOneWidget);
    expect(find.text('اطّلع 1 · لم يطّلع 1 · غير مطلوب 0'), findsOneWidget);
    expect(find.text('سالم'), findsOneWidget);
    expect(find.text('اطّلع'), findsOneWidget);
    expect(find.text('لم يطّلع بعد'), findsOneWidget);
  });

  testWidgets('a product never on instant sale says so', (tester) async {
    // Act
    await tester.pumpWidget(host(const InstantPriceReadership()));

    // Assert
    expect(find.text('لم يُسجَّل سعر بيع فوري لهذا المنتج بعد'), findsOneWidget);
  });
}
