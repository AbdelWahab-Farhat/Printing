import 'package:dayaa_client/features/tools/presentation/widgets/ink_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// The shared ink picker as the preview page uses it: an «original» option and a code field.
///
/// Arrange - Act - Assert throughout.
void main() {
  Color? selected;
  final picked = <Color?>[];

  setUp(() {
    selected = null;
    picked.clear();
  });

  Future<void> pump(WidgetTester tester, {Color? initial}) async {
    selected = initial;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp(
          locale: const Locale('ar'),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => InkPicker(
                selected: selected,
                label: 'لون الطباعة',
                allowOriginal: true,
                showCodeField: true,
                onSelected: (color) {
                  picked.add(color);
                  setState(() => selected = color);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a pasted code without # applies at once', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField), 'e4002b');
    await tester.pump();

    expect(picked, [const Color(0xFFE4002B)]);
  });

  testWidgets('a half typed code applies nothing and shows no error', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField), '#E40');
    await tester.pump();

    expect(picked, isEmpty);
    expect(find.textContaining('كود اللون غير صحيح'), findsNothing);
  });

  testWidgets('the error shows after the field loses focus', (tester) async {
    await pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '#E40');
    await tester.pump();

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    expect(find.textContaining('كود اللون غير صحيح'), findsOneWidget);
    expect(picked, isEmpty);
  });

  testWidgets('the original chip sends null', (tester) async {
    await pump(tester, initial: const Color(0xFF1E3A8A));

    await tester.tap(find.text('الألوان الأصلية'));
    await tester.pump();

    expect(picked, [null]);
  });

  testWidgets('without allowOriginal and showCodeField neither is shown', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp(
          home: Scaffold(
            body: InkPicker(
              selected: const Color(0xFF000000),
              label: 'لون الرمز',
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('الألوان الأصلية'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });
}
