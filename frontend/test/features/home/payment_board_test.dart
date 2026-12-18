import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/widgets/payment_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// Where the money stands, on the screen the shop opens on.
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
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    );
  }

  /// What the server sends: every state, in its own order, zeros included.
  const payments = [
    OrderStatusCount(status: 'unpaid', label: 'غير مدفوعة', count: 12),
    OrderStatusCount(status: 'partially_paid', label: 'مدفوعة جزئياً', count: 4),
    OrderStatusCount(status: 'paid', label: 'مدفوعة بالكامل', count: 31),
    OrderStatusCount(status: 'overpaid', label: 'مدفوعة بالزيادة', count: 1),
  ];

  testWidgets('it draws the three states somebody works a queue of', (tester) async {
    // Arrange
    await tester.pumpWidget(host(const PaymentBoard(payments: payments)));

    // Act - Assert
    expect(find.text('مدفوعة بالكامل'), findsOneWidget);
    expect(find.text('مدفوعة جزئياً'), findsOneWidget);
    expect(find.text('غير مدفوعة'), findsOneWidget);

    expect(find.text('31'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('«مدفوعة بالزيادة» is deliberately not a card', (tester) async {
    // Arrange — it arises only from a discount granted after payment; it is a rarity to notice
    // on an order, not a queue anybody works through in the morning.
    await tester.pumpWidget(host(const PaymentBoard(payments: payments)));

    // Act - Assert
    expect(find.text('مدفوعة بالزيادة'), findsNothing);
  });

  testWidgets('tapping a card hands back the row that was tapped', (tester) async {
    // Arrange — the card's own word travels with it, because this app holds no table of Arabic
    // names and the title of the screen it opens can only come from here.
    OrderStatusCount? opened;
    await tester.pumpWidget(
      host(PaymentBoard(payments: payments, onOpen: (payment) => opened = payment)),
    );

    // Act
    await tester.tap(find.text('غير مدفوعة'));
    await tester.pumpAndSettle();

    // Assert
    expect(opened?.status, 'unpaid');
    expect(opened?.label, 'غير مدفوعة');
  });

  testWidgets('a card counting nothing does not open a screen saying so', (tester) async {
    // Arrange
    final opened = <String>[];
    await tester.pumpWidget(
      host(
        PaymentBoard(
          payments: const [
            OrderStatusCount(status: 'unpaid', label: 'غير مدفوعة', count: 0),
            OrderStatusCount(status: 'paid', label: 'مدفوعة بالكامل', count: 3),
          ],
          onOpen: (payment) => opened.add(payment.status),
        ),
      ),
    );

    // Act
    await tester.tap(find.text('غير مدفوعة'));
    await tester.pumpAndSettle();

    // Assert
    expect(opened, isEmpty);
  });

  testWidgets('«مدفوعة بالكامل» is drawn in the settled green, not the app\'s teal', (
    tester,
  ) async {
    // Arrange — the scheme has no green of its own, so a paid card tinted `primary` reads as
    // "the usual accent" rather than as "this one is done".
    await tester.pumpWidget(host(const PaymentBoard(payments: payments)));

    // Act
    final number = tester.widget<Text>(find.text('31'));
    final scheme = Theme.of(tester.element(find.text('31'))).colorScheme;

    // Assert
    expect(number.style?.color, scheme.paid);
    expect(number.style?.color, isNot(scheme.primary));
  });

  testWidgets('unpaid is red, and part-paid keeps the plain ink', (tester) async {
    // Arrange
    await tester.pumpWidget(host(const PaymentBoard(payments: payments)));
    final scheme = Theme.of(tester.element(find.text('12'))).colorScheme;

    // Act
    final unpaid = tester.widget<Text>(find.text('12'));
    final part = tester.widget<Text>(find.text('4'));

    // Assert
    expect(unpaid.style?.color, scheme.error);
    expect(part.style?.color, scheme.onSurface);
  });

  testWidgets('a paid card counting nothing is not green either', (tester) async {
    // Arrange — the same rule «غير مدفوعة» follows: a mark that appears while counting zero is a
    // claim about nothing, and it teaches the reader to stop believing the mark.
    await tester.pumpWidget(
      host(
        const PaymentBoard(
          payments: [OrderStatusCount(status: 'paid', label: 'مدفوعة بالكامل', count: 0)],
        ),
      ),
    );

    // Act
    final number = tester.widget<Text>(find.text('0'));
    final scheme = Theme.of(tester.element(find.text('0'))).colorScheme;

    // Assert
    expect(number.style?.color, scheme.onSurface);
  });

  testWidgets('paid is on the right and unpaid on the left', (tester) async {
    // Arrange
    await tester.pumpWidget(host(const PaymentBoard(payments: payments)));

    // Act
    final paid = tester.getCenter(find.text('مدفوعة بالكامل')).dx;
    final part = tester.getCenter(find.text('مدفوعة جزئياً')).dx;
    final unpaid = tester.getCenter(find.text('غير مدفوعة')).dx;

    // Assert
    expect(paid, greaterThan(part));
    expect(part, greaterThan(unpaid));
  });

  group('«مراجعة وتسوية الدفعات»', () {
    testWidgets('a wide card under the three states opens the page', (tester) async {
      // Arrange
      var opened = 0;
      await tester.pumpWidget(
        host(PaymentBoard(payments: payments, onReviewAndSettle: () => opened++)),
      );
      final card = find.byKey(const ValueKey('review-and-settle'));

      // Act
      await tester.tap(find.text('مراجعة وتسوية الدفعات'));
      await tester.pumpAndSettle();

      // Assert — تحت البطاقات الثلاث، وبعرضها كلّها لا بعرض واحدةٍ منها.
      expect(opened, 1);
      expect(
        tester.getTopLeft(card).dy,
        greaterThan(tester.getBottomLeft(find.text('غير مدفوعة')).dy),
      );
      final stateCard = find
          .ancestor(of: find.text('غير مدفوعة'), matching: find.byType(InkWell))
          .first;
      expect(tester.getSize(card).width, greaterThan(tester.getSize(stateCard).width * 2));
    });

    testWidgets('somebody who may neither review nor settle sees no such card', (tester) async {
      // Arrange
      await tester.pumpWidget(host(const PaymentBoard(payments: payments)));

      // Act - Assert
      expect(find.text('مراجعة وتسوية الدفعات'), findsNothing);
    });
  });

  testWidgets('an API that sends no payment states draws no board at all', (tester) async {
    // Arrange — an empty board with a heading over it would be a section promising something.
    await tester.pumpWidget(host(const PaymentBoard(payments: [])));

    // Act - Assert
    expect(find.text('حالات الدفع'), findsNothing);
  });
}
