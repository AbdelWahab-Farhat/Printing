import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/viewmodel/home_layout.dart';
import 'package:dayaa/features/home/presentation/widgets/board_palette.dart';
import 'package:dayaa/features/home/presentation/widgets/status_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// «حالات الطلبات» — dashboard.md §6 and the QA list in §11.
///
/// Arrange - Act - Assert throughout.
void main() {
  const groups = [
    StatusGroup(key: 'review', label: 'المراجعة والحجز'),
    StatusGroup(key: 'production', label: 'التصميم والإنتاج'),
    StatusGroup(key: 'delivery', label: 'التسليم والتوصيل'),
    StatusGroup(key: 'closing', label: 'الإغلاق والتسوية'),
  ];

  /// The 22 statuses as the server sends them, in its order.
  const statuses = [
    OrderStatusCount(status: 'requested', label: 'بانتظار المراجعة', count: 0, group: 'review'),
    OrderStatusCount(status: 'request_rejected', label: 'مرفوض', count: 0, group: 'review'),
    OrderStatusCount(status: 'new', label: 'جديدة', count: 0, group: 'review'),
    OrderStatusCount(status: 'shortage', label: 'نواقص', count: 2, group: 'review'),
    OrderStatusCount(
      status: 'awaiting_deposit',
      label: 'انتظار العربون',
      count: 6,
      group: 'review',
    ),
    OrderStatusCount(status: 'deposit_paid', label: 'عربون مدفوع', count: 0, group: 'review'),
    OrderStatusCount(status: 'no_deposit', label: 'بدون عربون', count: 0, group: 'review'),
    OrderStatusCount(status: 'designing', label: 'قيد التصميم', count: 3, group: 'production'),
    OrderStatusCount(status: 'preparing', label: 'بانتظار التجهيز', count: 10, group: 'production'),
    OrderStatusCount(
      status: 'ready_to_print',
      label: 'جاهزة للطباعة',
      count: 21,
      group: 'production',
    ),
    OrderStatusCount(status: 'printing', label: 'قيد الطباعة', count: 10, group: 'production'),
    OrderStatusCount(status: 'manufacturing', label: 'قيد التصنيع', count: 4, group: 'production'),
    OrderStatusCount(status: 'ready', label: 'جاهزة', count: 4, group: 'production'),
    OrderStatusCount(status: 'office_pickup', label: 'استلام مكتب', count: 18, group: 'delivery'),
    OrderStatusCount(
      status: 'out_for_delivery',
      label: 'جاري التوصيل',
      count: 7,
      group: 'delivery',
    ),
    OrderStatusCount(
      status: 'returned_courier',
      label: 'راجع لدى المندوب',
      count: 1,
      group: 'delivery',
    ),
    OrderStatusCount(
      status: 'returned_carrier',
      label: 'راجع لدى شركة التوصيل',
      count: 0,
      group: 'delivery',
    ),
    OrderStatusCount(status: 'returned_office', label: 'راجع مكتب', count: 1, group: 'delivery'),
    OrderStatusCount(status: 'resend', label: 'إعادة إرسال', count: 0, group: 'delivery'),
    OrderStatusCount(status: 'cancelled', label: 'إلغاء تام', count: 11, group: 'closing'),
    OrderStatusCount(status: 'delivered', label: 'تم الاستلام', count: 99, group: 'closing'),
    OrderStatusCount(status: 'settled', label: 'تم التسوية', count: 294, group: 'closing'),
  ];

  const instant = InstantBoard(
    canCreate: true,
    statuses: [
      OrderStatusCount(status: 'new', label: 'جديدة', count: 1),
      OrderStatusCount(status: 'delivered', label: 'تم الاستلام', count: 2),
      OrderStatusCount(status: 'cancelled', label: 'إلغاء تام', count: 0),
      OrderStatusCount(status: 'settled', label: 'تم التسوية', count: 5),
    ],
  );

  late Session session;
  late HomeLayout layout;

  setUp(() {
    session = Session()..adopt(const AuthUser(id: 1, name: 'أ', phone: '1', permissions: []));
    layout = HomeLayout(session);
  });

  tearDown(() => layout.dispose());

  Widget host(Widget child, {Size size = const Size(430, 932), double textScale = 1}) {
    return MediaQuery(
      data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale)),
      child: ScreenUtilInit(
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
              child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
            ),
          ),
        ),
      ),
    );
  }

  final opened = <String>[];

  Widget board({InstantBoard? instantBoard = instant, bool instantOnly = false}) {
    return OrderStatusBoard(
      statuses: statuses,
      statusGroups: groups,
      instant: instantBoard,
      instantOnly: instantOnly,
      layout: layout,
      onOpenStatus: (status) => opened.add('booking:${status.status}'),
      onOpenInstantStatus: (status) => opened.add('instant:${status.status}'),
      onOpenLate: () => opened.add('late'),
    );
  }

  setUp(opened.clear);

  /// Taps a word, scrolled into view first: the board is taller than the phone.
  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> setPhone(WidgetTester tester, {Size size = const Size(430, 932)}) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('opens grouped, on «طلبات الحجز», with all four sections folded and every count '
      'showing (QA01, QA25)', (tester) async {
    // Arrange
    await setPhone(tester);

    // Act
    await tester.pumpWidget(host(board()));

    // Assert
    for (final group in groups) {
      expect(find.text(group.label), findsOneWidget);
    }
    for (final status in statuses) {
      expect(find.text(status.label), findsOneWidget, reason: status.label);
    }
    expect(find.byType(StatusCompactCell), findsNWidgets(statuses.length));
    expect(find.byType(StatusDetailCard), findsNothing);
  });

  testWidgets('a folded cell opens its list directly, zero included (QA15, QA27)', (tester) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board()));

    // Act — «جديدة» counts zero.
    await tapText(tester, 'جديدة');

    // Assert
    expect(opened, ['booking:new']);
  });

  testWidgets('tapping a header opens that section alone, as cards in two columns, and opens no '
      'list (QA08, QA09, QA16)', (tester) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board()));

    // Act
    await tapText(tester, 'التصميم والإنتاج');

    // Assert — six cards, the other three sections still compact.
    expect(find.byType(StatusDetailCard), findsNWidgets(6));
    expect(find.byType(StatusCompactCell), findsNWidgets(statuses.length - 6));
    expect(opened, isEmpty);
    expect(
      tester.getTopLeft(find.text('قيد التصميم')).dy,
      tester.getTopLeft(find.text('بانتظار التجهيز')).dy,
      reason: 'two to a row',
    );

    // Act — a second section opens beside it; the first stays open.
    await tapText(tester, 'الإغلاق والتسوية');

    // Assert
    expect(find.byType(StatusDetailCard), findsNWidgets(9));
  });

  testWidgets('a lone last cell sits in the middle of its row at the ordinary width '
      '(QA12, QA13)', (tester) async {
    // Arrange — «المراجعة والحجز» has seven: 3 + 3 + 1 folded, 2 + 2 + 2 + 1 open.
    await setPhone(tester);
    await tester.pumpWidget(host(board()));
    final section = find.byKey(const ValueKey('section-booking-review'));
    final sectionCentre = tester.getCenter(section).dx;

    Finder cellOf(String label, Type type) =>
        find.ancestor(of: find.text(label), matching: find.byType(type));

    // Act - Assert — folded.
    expect(tester.getCenter(cellOf('بدون عربون', StatusCompactCell)).dx, closeTo(sectionCentre, 1));
    expect(
      tester.getSize(cellOf('بدون عربون', StatusCompactCell)).width,
      closeTo(tester.getSize(cellOf('جديدة', StatusCompactCell)).width, 0.5),
    );

    // Act - Assert — open.
    await tapText(tester, 'المراجعة والحجز');
    expect(tester.getCenter(cellOf('بدون عربون', StatusDetailCard)).dx, closeTo(sectionCentre, 1));
    expect(
      tester.getSize(cellOf('بدون عربون', StatusDetailCard)).width,
      closeTo(tester.getSize(cellOf('جديدة', StatusDetailCard)).width, 0.5),
    );
  });

  testWidgets('the coloured rule runs the whole bottom edge of a card (QA14)', (tester) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board()));
    await tapText(tester, 'الإغلاق والتسوية');
    final card = find.ancestor(
      of: find.text('تم التسوية'),
      matching: find.byType(StatusDetailCard),
    );
    final brightness = Theme.of(tester.element(card)).colorScheme.brightness;

    // Act
    final rule = find.descendant(
      of: card,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Container && widget.color == BoardPalette.status('settled', brightness).color,
      ),
    );

    // Assert — as wide as the card and on its bottom edge.
    expect(rule, findsOneWidget);
    expect(tester.getSize(rule).width, closeTo(tester.getSize(card).width, 0.5));
    expect(tester.getBottomLeft(rule).dy, closeTo(tester.getBottomLeft(card).dy, 0.5));
  });

  testWidgets('the grid shows every status as a card, with no section headings, and going back '
      'folds every section (QA10, QA11)', (tester) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board()));
    await tapText(tester, 'التصميم والإنتاج');

    // Act
    await tester.ensureVisible(find.bySemanticsLabel('عرض كل الحالات في شبكة واحدة'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('عرض كل الحالات في شبكة واحدة'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(StatusDetailCard), findsNWidgets(statuses.length));
    for (final group in groups) {
      expect(find.text(group.label), findsNothing);
    }

    // Act
    await tester.ensureVisible(find.bySemanticsLabel('عرض الحالات مجمّعة حسب الأقسام'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('عرض الحالات مجمّعة حسب الأقسام'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(StatusDetailCard), findsNothing);
    expect(find.byType(StatusCompactCell), findsNWidgets(statuses.length));
  });

  testWidgets('«الطلبات الفورية» shows the instant statuses alone, and opens them '
      '(QA29)', (tester) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board()));

    // Act
    await tapText(tester, 'الطلبات الفورية');
    await tapText(tester, 'تم التسوية');

    // Assert
    expect(find.byType(StatusCompactCell), findsNWidgets(4));
    expect(opened, ['instant:settled']);
    expect(layout.tab, StatusBoardTab.instant);
  });

  testWidgets('the layout survives the board being built again from scratch (QA04, QA05, '
      'QA17)', (tester) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board()));
    await tapText(tester, 'التسليم والتوصيل');

    // Act — a new tree, as a refresh, a theme change or a trip to another page gives.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(board()));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(StatusDetailCard), findsNWidgets(6));
  });

  testWidgets('a status from a section this build was not sent is still drawn', (tester) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(
      host(
        OrderStatusBoard(
          statuses: const [
            ...statuses,
            OrderStatusCount(status: 'future', label: 'حالة جديدة', count: 3, group: 'later'),
          ],
          statusGroups: groups,
          instant: null,
          layout: layout,
          onOpenStatus: (_) {},
          onOpenInstantStatus: (_) {},
          onOpenLate: () {},
        ),
      ),
    );

    // Act - Assert
    expect(find.text('حالة جديدة'), findsOneWidget);
    expect(find.text('حالات أخرى'), findsOneWidget);
  });

  testWidgets('without the instant grant there are no tabs', (tester) async {
    // Arrange
    await setPhone(tester);

    // Act
    await tester.pumpWidget(host(board(instantBoard: null)));

    // Assert
    expect(find.text('طلبات الحجز'), findsNothing);
    expect(find.byType(TabBar), findsNothing);
  });

  testWidgets('a small phone with the largest text cuts and overlaps nothing (QA34)', (
    tester,
  ) async {
    // Arrange
    await setPhone(tester, size: const Size(320, 640));

    // Act — folded, every section open, and the grid.
    await tester.pumpWidget(host(board(), size: const Size(320, 640), textScale: 1.6));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final group in groups) {
      layout.toggleGroup(StatusBoardTab.booking, group.key);
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    layout.selectMode(StatusBoardMode.grid);
    await tester.pumpAndSettle();

    // Assert — an overflow paints a striped bar and raises here.
    expect(tester.takeException(), isNull);
    expect(find.text('راجع لدى شركة التوصيل'), findsOneWidget);
  });

  group('the session layout', () {
    test('a different account starts over; the same account re-read does not', () {
      // Arrange
      layout
        ..toggleInstant()
        ..selectTab(StatusBoardTab.instant)
        ..toggleGroup(StatusBoardTab.booking, 'review');

      // Act — `/auth/me` again for the same person.
      session.adopt(const AuthUser(id: 1, name: 'أ', phone: '1', permissions: []));

      // Assert
      expect(layout.instantExpanded, isFalse);
      expect(layout.isExpanded(StatusBoardTab.booking, 'review'), isTrue);

      // Act — signed out (QA39).
      session.clear();

      // Assert
      expect(layout.instantExpanded, isTrue);
      expect(layout.tab, StatusBoardTab.booking);
      expect(layout.mode, StatusBoardMode.grouped);
      expect(layout.isExpanded(StatusBoardTab.booking, 'review'), isFalse);
    });

    test('folding a section twice leaves it as it was (QA41)', () {
      // Act
      layout
        ..toggleGroup(StatusBoardTab.booking, 'delivery')
        ..toggleGroup(StatusBoardTab.booking, 'delivery');

      // Assert
      expect(layout.isExpanded(StatusBoardTab.booking, 'delivery'), isFalse);
    });

    test('each tab keeps its own open sections', () {
      // Act
      layout.toggleGroup(StatusBoardTab.instant, BoardPalette.instantGroupKey);

      // Assert
      expect(layout.isExpanded(StatusBoardTab.instant, BoardPalette.instantGroupKey), isTrue);
      expect(layout.isExpanded(StatusBoardTab.booking, BoardPalette.instantGroupKey), isFalse);
    });
  });
}
