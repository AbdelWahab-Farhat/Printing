import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/widgets/follow_up_alerts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// «تحتاج إلى متابعة»: the ready and return queues, as the boxes before the redesign had them.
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
  const returns = ReadyMessageQueue(count: 0, label: 'طلبيات راجعة بانتظار التواصل');

  testWidgets('two rows in order, each with its own glyph, and a zero still drawn', (tester) async {
    // Arrange - Act
    await tester.pumpWidget(
      host(const FollowUpAlerts(readyMessage: ready, returnMessage: returns)),
    );

    // Assert
    final labels = [ready.label, returns.label];
    final tops = [for (final label in labels) tester.getTopLeft(find.text(label)).dy];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(find.text('0'), findsOneWidget);
    expect(find.byType(FollowUpRow), findsNWidgets(2));

    for (final icon in [AppIcons.readyMessage, AppIcons.returnMessage]) {
      expect(find.byIcon(icon), findsOneWidget, reason: 'each queue has its own glyph');
    }
  });

  testWidgets('a tap opens the list straight away, and a queue at zero opens nothing', (
    tester,
  ) async {
    // Arrange
    final opened = <String>[];
    await tester.pumpWidget(
      host(
        FollowUpAlerts(
          readyMessage: ready,
          returnMessage: returns,
          onOpenReadyMessage: () => opened.add('ready'),
          onOpenReturnMessage: () => opened.add('return'),
        ),
      ),
    );

    // Act
    await tester.tap(find.text(ready.label));
    await tester.tap(find.text(returns.label));
    await tester.pumpAndSettle();

    // Assert — no dialog in between, and the empty queue stays shut, as the old boxes did.
    expect(opened, ['ready']);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('without a way in, a row is drawn and opens nothing', (tester) async {
    // Arrange
    await tester.pumpWidget(host(const FollowUpAlerts(readyMessage: ready)));

    // Act
    await tester.tap(find.text(ready.label));
    await tester.pumpAndSettle();

    // Assert
    final row = tester.widget<InkWell>(
      find.descendant(of: find.byType(FollowUpRow), matching: find.byType(InkWell)),
    );
    expect(row.onTap, isNull);
  });

  testWidgets('a waiting queue wears the tertiary fill, and one at zero the plain white', (
    tester,
  ) async {
    // Arrange - Act
    await tester.pumpWidget(
      host(const FollowUpAlerts(readyMessage: ready, returnMessage: returns)),
    );
    final scheme = Theme.of(tester.element(find.text('0'))).colorScheme;

    Color? fillOf(String label) => tester
        .widget<Material>(
          find
              .descendant(
                of: find.ancestor(of: find.text(label), matching: find.byType(FollowUpRow)),
                matching: find.byType(Material),
              )
              .first,
        )
        .color;

    // Assert
    expect(fillOf(ready.label), scheme.tertiaryContainer);
    expect(fillOf(returns.label), scheme.surfaceContainerLowest);
  });

  testWidgets('a queue that is not this reader\'s job has no row, and none at all draws nothing', (
    tester,
  ) async {
    // Arrange - Act
    await tester.pumpWidget(host(const FollowUpAlerts(returnMessage: returns)));

    // Assert
    expect(find.text(ready.label), findsNothing);
    expect(find.text(returns.label), findsOneWidget);

    // Arrange - Act
    await tester.pumpWidget(host(const FollowUpAlerts()));

    // Assert
    expect(find.text('تحتاج إلى متابعة'), findsNothing);
  });

  testWidgets('the count and the chevron sit on the row\'s middle line', (tester) async {
    // Arrange - Act
    await tester.pumpWidget(host(FollowUpAlerts(readyMessage: ready, onOpenReadyMessage: () {})));

    // Assert
    final row = tester.getCenter(find.byType(FollowUpRow)).dy;
    expect(tester.getCenter(find.text('2')).dy, closeTo(row, 1.5));
    expect(tester.getCenter(find.byIcon(AppIcons.forward)).dy, closeTo(row, 1.5));
  });
}
