import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/widgets/board_palette.dart';
import 'package:dayaa/features/home/presentation/widgets/follow_up_alerts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// «تحتاج إلى متابعة» — dashboard.md §4, QA26 and QA27.
///
/// Arrange - Act - Assert throughout.
void main() {
  Widget host(Widget child) {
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
        home: Scaffold(
          body: Directionality(textDirection: TextDirection.rtl, child: child),
        ),
      ),
    );
  }

  const ready = ReadyMessageQueue(count: 2, label: 'بانتظار رسالة الجاهزية');
  const returns = ReadyMessageQueue(count: 1, label: 'طلبيات راجعة بانتظار التواصل');
  const shortage = ReadyMessageQueue(count: 0, label: 'طلبيات بها نواقص');

  testWidgets('three rows in order, each with its own glyph, and a zero still drawn', (
    tester,
  ) async {
    // Arrange - Act
    await tester.pumpWidget(
      host(const FollowUpAlerts(readyMessage: ready, returnMessage: returns, shortage: shortage)),
    );

    // Assert
    final labels = [ready.label, returns.label, shortage.label];
    final tops = [for (final label in labels) tester.getTopLeft(find.text(label)).dy];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(find.text('0'), findsOneWidget);

    final brightness = Theme.of(tester.element(find.text('0'))).colorScheme.brightness;
    for (final tone in [
      BoardPalette.readyMessage(brightness),
      BoardPalette.returnMessage(brightness),
      BoardPalette.shortage(brightness),
    ]) {
      expect(find.byIcon(tone.icon), findsOneWidget, reason: 'the ready row once had no glyph');
    }
  });

  testWidgets('a tap opens the list straight away, a zero row too (QA26)', (tester) async {
    // Arrange
    final opened = <String>[];
    await tester.pumpWidget(
      host(
        FollowUpAlerts(
          readyMessage: ready,
          shortage: shortage,
          onOpenReadyMessage: () => opened.add('ready'),
          onOpenShortage: () => opened.add('shortage'),
        ),
      ),
    );

    // Act
    await tester.tap(find.text(ready.label));
    await tester.tap(find.text(shortage.label));
    await tester.pumpAndSettle();

    // Assert — no dialog in between.
    expect(opened, ['ready', 'shortage']);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('a queue that is not this reader\'s job has no row, and none at all draws nothing', (
    tester,
  ) async {
    // Arrange - Act
    await tester.pumpWidget(host(const FollowUpAlerts(shortage: shortage)));

    // Assert
    expect(find.text(ready.label), findsNothing);
    expect(find.text(shortage.label), findsOneWidget);

    // Arrange - Act
    await tester.pumpWidget(host(const FollowUpAlerts()));

    // Assert
    expect(find.text('تحتاج إلى متابعة'), findsNothing);
  });

  testWidgets('the count and the chevron sit on the row\'s middle line', (tester) async {
    // Arrange - Act
    await tester.pumpWidget(host(const FollowUpAlerts(readyMessage: ready)));

    // Assert
    final row = tester.getCenter(find.byType(FollowUpRow)).dy;
    expect(tester.getCenter(find.text('2')).dy, closeTo(row, 1.5));
    expect(tester.getCenter(find.byIcon(LucideIcons.chevronLeft)).dy, closeTo(row, 1.5));
  });
}
