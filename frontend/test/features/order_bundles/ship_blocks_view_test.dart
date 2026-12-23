import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/features/order_bundles/models/ship_together.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/ship_blocks_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// The short reasons under «إرسال معاً للنورس»: a tap on a shared one lists its orders.
void main() {
  Future<void> pump(WidgetTester tester, List<ShipBlock> blocks) => tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(430, 932),
      builder: (context, _) => MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: ShipBlocksView(blocks: blocks)),
        ),
      ),
    ),
  );

  testWidgets('a shared reason shows its order numbers only once tapped', (tester) async {
    // Arrange
    await pump(tester, const [
      ShipBlock('بانتظار جاهزية 3 طلبيات', ['1', '2', '3']),
    ]);
    expect(find.text('#1'), findsNothing);

    // Act
    await tester.tap(find.text('بانتظار جاهزية 3 طلبيات'));
    await tester.pump();

    // Assert
    for (final code in ['#1', '#2', '#3']) {
      expect(find.text(code), findsOneWidget);
    }

    // Act
    await tester.tap(find.text('بانتظار جاهزية 3 طلبيات'));
    await tester.pump();

    // Assert
    expect(find.text('#1'), findsNothing);
  });

  testWidgets('a line with nothing behind it has no arrow', (tester) async {
    // Arrange / Act
    await pump(tester, const [ShipBlock('طلبية #3: لم تجهز بعد')]);

    // Assert
    expect(find.text('طلبية #3: لم تجهز بعد'), findsOneWidget);
    expect(find.byIcon(AppIcons.expand), findsNothing);
  });
}
