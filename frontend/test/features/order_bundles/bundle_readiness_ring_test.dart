import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/theme/theme.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/features/order_bundles/models/bundle_readiness.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_readiness_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// The ring on a bundle's row: a segment for each order that counts, filled for each ready one.
void main() {
  final scheme = MaterialTheme.lightScheme();

  Future<void> pump(WidgetTester tester, BundleReadiness? readiness) => tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(430, 932),
      builder: (context, _) => MaterialApp(
        theme: ThemeData(colorScheme: scheme),
        home: Center(child: BundleReadinessRing(readiness: readiness)),
      ),
    ),
  );

  BundleReadiness of(BundleState state, int ready, int active) =>
      BundleReadiness(state: state, readyCount: ready, activeCount: active, deliveredCount: 0);

  final paint = find.descendant(
    of: find.byType(BundleReadinessRing),
    matching: find.byType(CustomPaint),
  );

  IconData icon(WidgetTester tester) => tester.widget<Icon>(find.byType(Icon)).icon!;

  testWidgets('one ready of three: one segment filled, two left', (tester) async {
    await pump(tester, of(BundleState.partiallyReady, 1, 3));

    final tone = scheme.bundleYellow;
    expect(
      paint,
      paints
        ..arc(color: tone.text)
        ..arc(color: tone.fill)
        ..arc(color: tone.fill),
    );
    expect(paint, paintsExactlyCountTimes(#drawArc, 3));
    expect(icon(tester), AppIcons.bundle);
  });

  testWidgets('a ready bundle is filled all round, with a tick', (tester) async {
    await pump(tester, of(BundleState.ready, 2, 2));

    final tone = scheme.bundleGreen;
    expect(
      paint,
      paints
        ..arc(color: tone.text)
        ..arc(color: tone.text),
    );
    expect(icon(tester), AppIcons.sentMark);
  });

  testWidgets('a delivered bundle has the tick in its own colour', (tester) async {
    await pump(tester, of(BundleState.delivered, 2, 2));

    expect(icon(tester), AppIcons.sentMark);
    expect(tester.widget<Icon>(find.byType(Icon)).color, scheme.bundleBlue.text);
  });

  testWidgets('nothing to count: a plain grey ring', (tester) async {
    for (final readiness in [
      null,
      of(BundleState.empty, 0, 0),
      of(BundleState.allCancelled, 0, 0),
    ]) {
      await pump(tester, readiness);

      expect(paint, paints..arc(color: scheme.bundleGrey.fill));
      expect(paint, paintsExactlyCountTimes(#drawArc, 1));
    }
  });

  testWidgets('too many orders for segments: one arc over the track', (tester) async {
    await pump(tester, of(BundleState.partiallyReady, 5, 20));

    final tone = scheme.bundleYellow;
    expect(
      paint,
      paints
        ..arc(color: tone.fill)
        ..arc(color: tone.text),
    );
    expect(paint, paintsExactlyCountTimes(#drawArc, 2));
  });

  testWidgets('a count above the total fills the ring and no more', (tester) async {
    await pump(tester, of(BundleState.unknown, 4, 2));

    expect(paint, paintsExactlyCountTimes(#drawArc, 2));
    expect(tester.takeException(), isNull);
  });
}
