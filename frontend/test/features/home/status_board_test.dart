import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/viewmodel/status_board_layout.dart';
import 'package:dayaa/features/home/presentation/widgets/board_palette.dart';
import 'package:dayaa/features/home/presentation/widgets/status_board.dart';
import 'package:dayaa/features/home/repositories/status_board_layout_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// «حالات الطلبات»: the sections, the grid, the tabs, and the old home's tap rules.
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

  late StatusBoardLayout layout;

  setUp(() => layout = StatusBoardLayout());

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

  Widget board({
    InstantBoard? instantBoard = instant,
    bool instantOnly = false,
    bool ownLayout = false,
    bool opens = true,
    List<OrderStatusCount> counts = statuses,
    StatusBoardLayoutStore? store,
  }) {
    return OrderStatusBoard(
      statuses: counts,
      statusGroups: groups,
      instant: instantBoard,
      instantOnly: instantOnly,
      layout: ownLayout ? null : layout,
      onOpenStatus: opens ? (status) => opened.add('booking:${status.status}') : null,
      onOpenInstantStatus: opens ? (status) => opened.add('instant:${status.status}') : null,
      onOpenLate: opens ? () => opened.add('late') : null,
      store: store,
    );
  }

  setUp(opened.clear);

  /// Switches the board to the grouped view through its own button, as a reader would.
  Future<void> showGrouped(WidgetTester tester) async {
    final button = find.bySemanticsLabel('عرض الحالات مجمّعة حسب الأقسام');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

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

  testWidgets('opens as the grid, on «طلبات الحجز», with every status a card (QA25)', (
    tester,
  ) async {
    // Arrange
    await setPhone(tester);

    // Act
    await tester.pumpWidget(host(board()));

    // Assert
    for (final group in groups) {
      expect(find.text(group.label), findsNothing);
    }
    for (final status in statuses) {
      expect(find.text(status.label), findsOneWidget, reason: status.label);
    }
    expect(find.byType(StatusDetailCard), findsNWidgets(statuses.length));
  });

  testWidgets('a card opens its list directly, and a status at zero opens nothing', (tester) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board()));

    // Act — «جديدة» counts zero, «نواقص» two.
    await tapText(tester, 'جديدة');
    await tapText(tester, 'نواقص');

    // Assert — the old board's rule: a card counting nothing is not a way in.
    expect(opened, ['booking:shortage']);
  });

  testWidgets('an instant status opens its list at zero too, as the counter grid always did', (
    tester,
  ) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board()));
    await tapText(tester, 'الطلبات الفورية');

    // Act — «إلغاء تام» counts zero on the instant board.
    await tapText(tester, 'إلغاء تام');

    // Assert
    expect(opened, ['instant:cancelled']);
  });

  testWidgets('without a way in, every count is drawn and none opens', (tester) async {
    // Arrange — a reader who may not open the orders list.
    await setPhone(tester);
    await tester.pumpWidget(host(board(opens: false)));

    // Act
    await tapText(tester, 'نواقص');
    await tapText(tester, 'الطلبات الفورية');
    await tapText(tester, 'تم التسوية');

    // Assert
    expect(opened, isEmpty);
    expect(find.text('تم التسوية'), findsOneWidget);
    final taps = tester.widgetList<InkWell>(
      find.descendant(of: find.byType(StatusDetailCard), matching: find.byType(InkWell)),
    );
    expect(taps, isNotEmpty);
    expect(taps.every((cell) => cell.onTap == null), isTrue);
  });

  testWidgets('grouped, every section starts folded with every count showing; its header opens '
      'it alone, as cards in two columns, and opens no list (QA01, QA08, QA09, QA16)', (
    tester,
  ) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board()));
    await showGrouped(tester);
    for (final group in groups) {
      expect(find.text(group.label), findsOneWidget);
    }
    expect(find.byType(StatusCompactCell), findsNWidgets(statuses.length));
    expect(find.byType(StatusDetailCard), findsNothing);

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

    // Act — folded again.
    await tapText(tester, 'التصميم والإنتاج');

    // Assert
    expect(find.byType(StatusDetailCard), findsNWidgets(3));
    expect(find.byType(StatusCompactCell), findsNWidgets(statuses.length - 3));
  });

  testWidgets('a lone last cell sits in the middle of its row at the ordinary width '
      '(QA12, QA13)', (tester) async {
    // Arrange — «المراجعة والحجز» has seven: 3 + 3 + 1 folded, 2 + 2 + 2 + 1 open.
    await setPhone(tester);
    await tester.pumpWidget(host(board()));
    await showGrouped(tester);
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
    expect(tester.getSize(rule).width, closeTo(tester.getSize(card).width, 2.5));
    expect(tester.getBottomLeft(rule).dy, closeTo(tester.getBottomLeft(card).dy, 1.5));
  });

  testWidgets('every count and glyph wears its own status\'s tone, in the grid and the sections '
      '(§7)', (tester) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board()));
    final brightness = Theme.of(
      tester.element(find.byType(OrderStatusBoard)),
    ).colorScheme.brightness;

    void expectTones() {
      for (final (label, wire) in [('تم التسوية', 'settled'), ('نواقص', 'shortage')]) {
        final tone = BoardPalette.status(wire, brightness);
        final count = statuses.firstWhere((status) => status.status == wire).count;
        expect(tester.widget<Text>(find.text('$count')).style?.color, tone.color, reason: label);
        expect(tester.widget<Icon>(find.byIcon(tone.icon).first).color, tone.color, reason: label);
      }
    }

    // Act - Assert — the grid.
    expectTones();

    // Act - Assert — the sections.
    await showGrouped(tester);
    expectTones();
  });

  testWidgets('an overdue instant card wears the overdue tone', (tester) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(
      host(
        board(
          instantBoard: const InstantBoard(
            canCreate: true,
            lateCount: 3,
            statuses: [OrderStatusCount(status: 'new', label: 'جديدة', count: 1)],
          ),
          instantOnly: true,
        ),
      ),
    );
    final brightness = Theme.of(
      tester.element(find.byType(OrderStatusBoard)),
    ).colorScheme.brightness;

    // Act
    final late = tester.widget<Text>(find.text('3'));

    // Assert
    expect(late.style?.color, BoardPalette.late(brightness).color);
  });

  testWidgets('a status this build has no tone for is still drawn, in the neutral tone', (
    tester,
  ) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(
      host(
        OrderStatusBoard(
          statuses: const [OrderStatusCount(status: 'future', label: 'حالة جديدة', count: 3)],
          statusGroups: groups,
          instant: null,
          layout: layout,
        ),
      ),
    );
    final brightness = Theme.of(
      tester.element(find.byType(OrderStatusBoard)),
    ).colorScheme.brightness;

    // Act - Assert
    expect(find.text('حالة جديدة'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('3')).style?.color,
      BoardPalette.neutral(brightness).color,
    );
  });

  testWidgets('back from the grid, the grouped view folds every section again (QA10, QA11)', (
    tester,
  ) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board()));
    await showGrouped(tester);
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
    await showGrouped(tester);

    // Assert — every section back, and folded.
    for (final group in groups) {
      expect(find.text(group.label), findsOneWidget);
    }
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
    expect(find.byType(StatusDetailCard), findsNWidgets(4));
    expect(opened, ['instant:settled']);
    expect(layout.tab, StatusBoardTab.instant);
  });

  testWidgets('the board keeps its own layout while it stays on screen, new numbers and all', (
    tester,
  ) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board(ownLayout: true)));
    await showGrouped(tester);
    await tapText(tester, 'التسليم والتوصيل');

    // Act — a refresh hands the same board new counts.
    final fresher = [for (final status in statuses) status.copyWith(count: status.count + 1)];
    await tester.pumpWidget(host(board(ownLayout: true, counts: fresher)));
    await tester.pumpAndSettle();

    // Assert — still grouped, «التسليم والتوصيل» still open.
    expect(find.byType(StatusDetailCard), findsNWidgets(6));
    expect(find.text('295'), findsOneWidget);
  });

  testWidgets('without a store, a board drawn again from scratch starts over as the grid', (
    tester,
  ) async {
    // Arrange
    await setPhone(tester);
    await tester.pumpWidget(host(board(ownLayout: true)));
    await showGrouped(tester);

    // Act — the screen drawn anew, as a failed load and its retry do.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(board(ownLayout: true)));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(StatusDetailCard), findsNWidgets(statuses.length));
  });

  testWidgets('with a store, the board opens as the employee left it, after the app is closed', (
    tester,
  ) async {
    // Arrange
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await setPhone(tester);
    await tester.pumpWidget(host(board(ownLayout: true, store: StatusBoardLayoutStore(prefs, 7))));
    await showGrouped(tester);
    await tapText(tester, 'التسليم والتوصيل');

    // Act — the app closed and opened again: a new board, the same phone.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(board(ownLayout: true, store: StatusBoardLayoutStore(prefs, 7))));
    await tester.pumpAndSettle();

    // Assert — grouped, «التسليم والتوصيل» still open.
    expect(find.text('التسليم والتوصيل'), findsOneWidget);
    expect(find.byType(StatusDetailCard), findsNWidgets(6));
    expect(find.byType(StatusCompactCell), findsNWidgets(statuses.length - 6));

    // Act — another employee on the same phone.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(board(ownLayout: true, store: StatusBoardLayoutStore(prefs, 8))));
    await tester.pumpAndSettle();

    // Assert — their own board: the default grid.
    expect(find.byType(StatusDetailCard), findsNWidgets(statuses.length));
  });

  testWidgets('a status from a section this build was not sent is still drawn', (tester) async {
    // Arrange
    await setPhone(tester);
    layout.selectMode(StatusBoardMode.grouped);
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

  testWidgets('with nothing to count it takes up no room at all', (tester) async {
    // Arrange - Act
    await tester.pumpWidget(host(board(instantBoard: null, counts: const [])));

    // Assert
    expect(find.text('حالات الطلبات'), findsNothing);
    expect(tester.getSize(find.byType(OrderStatusBoard)), Size.zero);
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

    // Act — grouped and folded, every section open, and the grid.
    layout.selectMode(StatusBoardMode.grouped);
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

  group('the board layout', () {
    test('a new one starts as the grid, on «طلبات الحجز», with every section folded', () {
      // Assert
      expect(layout.tab, StatusBoardTab.booking);
      expect(layout.mode, StatusBoardMode.grid);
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
      layout.toggleGroup(StatusBoardTab.instant, kInstantGroupKey);

      // Assert
      expect(layout.isExpanded(StatusBoardTab.instant, kInstantGroupKey), isTrue);
      expect(layout.isExpanded(StatusBoardTab.booking, kInstantGroupKey), isFalse);
    });

    test('what it saves it opens with: the mode, the tab and every fold', () {
      // Arrange
      layout
        ..selectMode(StatusBoardMode.grouped)
        ..selectTab(StatusBoardTab.instant)
        ..toggleGroup(StatusBoardTab.booking, 'delivery')
        ..toggleGroup(StatusBoardTab.instant, kInstantGroupKey);

      // Act
      final restored = StatusBoardLayout.fromJson(layout.toJson());
      addTearDown(restored.dispose);

      // Assert
      expect(restored.mode, StatusBoardMode.grouped);
      expect(restored.tab, StatusBoardTab.instant);
      expect(restored.isExpanded(StatusBoardTab.booking, 'delivery'), isTrue);
      expect(restored.isExpanded(StatusBoardTab.booking, 'review'), isFalse);
      expect(restored.isExpanded(StatusBoardTab.instant, kInstantGroupKey), isTrue);
    });

    test('a saved copy this build cannot read falls back to the defaults', () {
      // Act
      final restored = StatusBoardLayout.fromJson({'mode': 'cards', 'tab': 3, 'expanded': 'x'});
      addTearDown(restored.dispose);

      // Assert
      expect(restored.mode, StatusBoardMode.grid);
      expect(restored.tab, StatusBoardTab.booking);
      expect(restored.isExpanded(StatusBoardTab.booking, 'review'), isFalse);
    });

    test('the store reads nothing from a copy that is not JSON', () async {
      // Arrange
      SharedPreferences.setMockInitialValues({StatusBoardLayoutStore.keyFor(7): '{not json'});
      final prefs = await SharedPreferences.getInstance();

      // Act - Assert
      expect(StatusBoardLayoutStore(prefs, 7).read(), isNull);
    });
  });
}
