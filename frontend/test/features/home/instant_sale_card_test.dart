import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/viewmodel/home_layout.dart';
import 'package:dayaa/features/home/presentation/widgets/instant_sale_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// «البيع الفوري» — dashboard.md §3, QA02, QA03, QA30–QA33.
///
/// Arrange - Act - Assert throughout.
void main() {
  late HomeLayout layout;

  setUp(() {
    layout = HomeLayout(
      Session()..adopt(const AuthUser(id: 1, name: 'أ', phone: '1', permissions: [])),
    );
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

  InstantProductVariant size(int id, String label, int w, int h, String? price) =>
      InstantProductVariant(id: id, label: label, widthCm: w, heightCm: h, unitPrice: price);

  final bags = InstantProduct(
    id: 7,
    name: 'أكياس شحن - سادة',
    unitLabel: 'كجم',
    variants: [
      size(1, 'صغير', 25, 35, '36.000'),
      size(2, 'متوسط', 35, 40, '36.000'),
      size(3, 'كبير', 45, 50, '36.000'),
      size(4, 'اكسترا', 50, 60, '36.000'),
    ],
  );

  InstantBoard boardWith(List<InstantProduct> products, {bool branch = true}) => InstantBoard(
    canCreate: true,
    branches: branch ? const [BranchRef(id: 1, name: 'مكتب قرجي')] : const [],
    products: products,
  );

  testWidgets('opens on every size, its measurements read left to right (QA03)', (tester) async {
    // Arrange - Act
    await tester.pumpWidget(
      host(InstantSaleCard(board: boardWith([bags]), onNewOrder: () {}, layout: layout)),
    );

    // Assert
    expect(find.text('أكياس شحن - سادة'), findsOneWidget);
    expect(find.text('36 د.ل'), findsOneWidget);
    expect(find.text('سعر موحد لجميع المقاسات'), findsOneWidget);
    for (final label in ['صغير', 'متوسط', 'كبير', 'اكسترا']) {
      expect(find.text(label), findsOneWidget);
    }
    final dims = tester.widget<Text>(find.text('25 × 35'));
    expect(dims.textDirection, TextDirection.ltr);
    expect(dims.maxLines, 1);
  });

  testWidgets('the sizes run from the right, smallest first', (tester) async {
    // Arrange - Act
    await tester.pumpWidget(
      host(InstantSaleCard(board: boardWith([bags]), onNewOrder: () {}, layout: layout)),
    );

    // Assert
    final small = tester.getCenter(find.text('صغير')).dx;
    final extra = tester.getCenter(find.text('اكسترا')).dx;
    expect(small, greaterThan(extra));
  });

  testWidgets('folding hides the sizes and keeps the name, the price, the count and the button '
      '(QA02)', (tester) async {
    // Arrange
    await tester.pumpWidget(
      host(InstantSaleCard(board: boardWith([bags]), onNewOrder: () {}, layout: layout)),
    );

    // Act
    await tester.tap(find.text('البيع الفوري'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('صغير'), findsNothing);
    expect(find.text('أكياس شحن - سادة'), findsOneWidget);
    expect(find.text('36 د.ل / كجم'), findsOneWidget);
    expect(find.text('4 مقاسات'), findsOneWidget);
    expect(find.text('طلب فوري'), findsOneWidget);
    expect(layout.instantExpanded, isFalse);
  });

  testWidgets('sizes that cost differently show the range folded and each price open, never one '
      'price (QA31)', (tester) async {
    // Arrange
    final mixed = InstantProduct(
      id: 8,
      name: 'أكياس متدرجة',
      unitLabel: 'كجم',
      variants: [size(1, 'صغير', 25, 35, '30.000'), size(2, 'كبير', 45, 50, '36.500')],
    );
    await tester.pumpWidget(
      host(InstantSaleCard(board: boardWith([mixed]), onNewOrder: () {}, layout: layout)),
    );

    // Act - Assert — open.
    expect(find.text('السعر حسب المقاس'), findsOneWidget);
    expect(find.text('30 د.ل'), findsOneWidget);
    expect(find.text('36.5 د.ل'), findsOneWidget);
    expect(find.text('سعر موحد لجميع المقاسات'), findsNothing);

    // Act - Assert — folded.
    await tester.tap(find.text('البيع الفوري'));
    await tester.pumpAndSettle();
    expect(find.text('\u206630 – 36.5\u2069 د.ل / كجم'), findsOneWidget);
  });

  testWidgets('a product priced on some sizes only never shows one price as everyone\'s (QA31)', (
    tester,
  ) async {
    // Arrange — one size at 36, the other still awaiting a price.
    final partly = InstantProduct(
      id: 9,
      name: 'أكياس جديدة',
      unitLabel: 'كجم',
      variants: [size(1, 'صغير', 25, 35, '36.000'), size(2, 'كبير', 45, 50, null)],
    );
    await tester.pumpWidget(
      host(InstantSaleCard(board: boardWith([partly]), onNewOrder: () {}, layout: layout)),
    );

    // Act - Assert — open: each size states its own price, the unpriced one says so.
    expect(find.text('السعر حسب المقاس'), findsOneWidget);
    expect(find.text('36 د.ل'), findsOneWidget);
    expect(find.text('غير مسعّر'), findsOneWidget);

    // Act - Assert — folded: no single figure, and no unit hung on words.
    await tester.tap(find.text('البيع الفوري'));
    await tester.pumpAndSettle();
    expect(find.text('36 د.ل / كجم'), findsNothing);
    expect(find.text('السعر حسب المقاس'), findsOneWidget);
  });

  testWidgets('a second product appears without any change to the card (QA30)', (tester) async {
    // Arrange - Act
    final printed = bags.copyWith(id: 9, name: 'أكياس هدايا');
    await tester.pumpWidget(
      host(InstantSaleCard(board: boardWith([bags, printed]), onNewOrder: () {}, layout: layout)),
    );

    // Assert
    expect(find.text('أكياس شحن - سادة'), findsOneWidget);
    expect(find.text('أكياس هدايا'), findsOneWidget);
  });

  testWidgets('the button opens the form, and without a branch it is disabled and says why', (
    tester,
  ) async {
    // Arrange
    var opened = 0;
    await tester.pumpWidget(
      host(InstantSaleCard(board: boardWith([bags]), onNewOrder: () => opened++, layout: layout)),
    );

    // Act
    await tester.tap(find.text('طلب فوري'));
    await tester.pumpAndSettle();

    // Assert
    expect(opened, 1);

    // Arrange - Act — no branch.
    await tester.pumpWidget(
      host(
        InstantSaleCard(
          board: boardWith([bags], branch: false),
          onNewOrder: () => opened++,
          layout: layout,
        ),
      ),
    );
    await tester.tap(find.text('طلب فوري'), warnIfMissed: false);
    await tester.pumpAndSettle();

    // Assert
    expect(opened, 1);
    expect(find.text('لا يوجد فرع نشط مُسنَد لك — راجع الإدارة'), findsOneWidget);
  });

  testWidgets('a small phone with the largest text breaks no price or measurement', (tester) async {
    // Arrange
    tester.view.physicalSize = const Size(320, 640) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // Act
    await tester.pumpWidget(
      host(
        InstantSaleCard(board: boardWith([bags]), onNewOrder: () {}, layout: layout),
        size: const Size(320, 640),
        textScale: 1.6,
      ),
    );

    // Assert — every measurement still one line: a wrapped one is taller than one line.
    expect(tester.takeException(), isNull);
    final line = tester.getSize(find.text('25 × 35')).height;
    expect(tester.getSize(find.text('35 × 40')).height, closeTo(line, 0.5));
    expect(tester.widget<Text>(find.text('36 د.ل')).softWrap, isFalse);
  });

  test('the size count reads the way Arabic counts', () {
    expect(sizeCount(1), 'مقاس واحد');
    expect(sizeCount(2), 'مقاسان');
    expect(sizeCount(4), '4 مقاسات');
    expect(sizeCount(12), '12 مقاساً');
  });
}
