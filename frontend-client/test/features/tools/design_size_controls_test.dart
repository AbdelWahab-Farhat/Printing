import 'package:dayaa_client/core/utils/app_icons.dart';
import 'package:dayaa_client/features/tools/models/design_placement.dart';
import 'package:dayaa_client/features/tools/presentation/widgets/design_size_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  final bag = mockupFixture();
  const design = Size(1000, 500);

  Future<List<DesignPlacement>> pump(
    WidgetTester tester, {
    DesignPlacement placement = const DesignPlacement.initial(),
  }) async {
    final changes = <DesignPlacement>[];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DesignSizeControls(
                placement: placement,
                designSize: design,
                bag: bag,
                onChanged: changes.add,
              ),
            ),
          ),
        ),
      ),
    );

    return changes;
  }

  testWidgets('focus then blur without editing changes nothing', (tester) async {
    // Scale .537 shows a rounded 16.7 cm; re-applying that text would drift the scale.
    final changes = await pump(
      tester,
      placement: const DesignPlacement(scale: .537, offset: Offset.zero),
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    expect(changes, isEmpty);
  });

  testWidgets('typing 999 clamps to the maximum scale and resets the field', (tester) async {
    final changes = await pump(tester);

    await tester.enterText(find.byType(TextField), '999');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(changes.last.scale, DesignPlacement.maxScale);
    expect(find.text('999'), findsNothing);
  });

  testWidgets('the field follows the placement when it changes from outside', (tester) async {
    final notifier = ValueNotifier(const DesignPlacement.initial());

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder(
              valueListenable: notifier,
              builder: (_, placement, _) => DesignSizeControls(
                placement: placement,
                designSize: design,
                bag: bag,
                onChanged: (next) => notifier.value = next,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('31.0'), findsOneWidget);

    notifier.value = const DesignPlacement(scale: .5, offset: Offset.zero);
    await tester.pump();

    expect(find.text('15.5'), findsOneWidget);

    // Also while the field has focus and nothing was typed: plus refreshes it.
    await tester.tap(find.byType(TextField));
    await tester.tap(find.byIcon(AppIcons.add));
    await tester.pump();

    expect(find.text('17.1'), findsOneWidget);
  });

  testWidgets('shows the live size and the available area', (tester) async {
    await pump(tester);

    expect(find.text('حجم التصميم'), findsOneWidget);
    expect(find.textContaining('الارتفاع 15.5 سم'), findsOneWidget);
    expect(find.textContaining('من 31 × 41 سم متاحة'), findsOneWidget);
  });

  testWidgets('typing a width and submitting sets the matching scale', (tester) async {
    final changes = await pump(tester);

    await tester.enterText(find.byType(TextField), '15.5');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(changes.last.scale, closeTo(.5, .0001));
  });

  testWidgets('an unparseable width is ignored', (tester) async {
    final changes = await pump(tester);

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(changes, isEmpty);
  });

  testWidgets('center button zeroes the offset', (tester) async {
    final changes = await pump(
      tester,
      placement: const DesignPlacement(scale: .5, offset: Offset(.2, .1)),
    );

    await tester.tap(find.text('توسيط'));
    await tester.pump();

    expect(changes.last.offset, Offset.zero);
    expect(changes.last.scale, .5);
  });

  testWidgets('plus multiplies the scale by 1.1', (tester) async {
    final changes = await pump(
      tester,
      placement: const DesignPlacement(scale: 1, offset: Offset.zero),
    );

    await tester.tap(find.byIcon(AppIcons.add));
    await tester.pump();

    expect(changes.last.scale, closeTo(1.1, .0001));
  });

  testWidgets('minus multiplies the scale by 0.9', (tester) async {
    final changes = await pump(tester);

    await tester.tap(find.byIcon(AppIcons.remove));
    await tester.pump();

    expect(changes.last.scale, closeTo(.9, .0001));
  });

  testWidgets('fill and fit buttons set the scale', (tester) async {
    final changes = await pump(
      tester,
      placement: const DesignPlacement(scale: .5, offset: Offset.zero),
    );

    await tester.tap(find.text('احتواء'));
    await tester.pump();
    expect(changes.last.scale, 1);

    await tester.tap(find.text('ملء المساحة'));
    await tester.pump();
    expect(changes.last.scale, closeTo(DesignPlacement.fillScale(design, bag), .0001));
  });
}
