import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/theme/theme.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/features/customers/models/customer.dart';
import 'package:dayaa/features/order_bundles/models/bundle_readiness.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundles_cubit.dart';
import 'package:dayaa/features/order_bundles/presentation/views/order_bundles_page.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_row.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockBundleRepository extends Mock implements OrderBundleRepository {}

/// The bundles list: its filters, what a row says, an empty search, and coming back from a bundle.
///
/// Arrange - Act - Assert throughout.
void main() {
  final scheme = MaterialTheme.lightScheme();

  OrderBundle bundle(int id, {String remaining = '60.00', BundleState? state, int ready = 0}) =>
      OrderBundle(
        id: id,
        code: 'G$id',
        customerId: 1,
        ordersCount: 3,
        totals: OrderBundleTotals(
          grandTotal: '100.00',
          paidAmount: '40.00',
          remainingAmount: remaining,
        ),
        readiness: state == null
            ? null
            : BundleReadiness(state: state, readyCount: ready, activeCount: 3, deliveredCount: 0),
      );

  /// Every question the page asked, in order.
  late List<({String? search, String? state})> asked;

  tearDown(Injector.reset);

  /// The page under a router whose bundle page is a stub that is simply left. [answer] says what
  /// the server finds for one question.
  Future<void> open(
    WidgetTester tester,
    List<OrderBundle> Function(String? search, String? state) answer,
  ) async {
    await Injector.reset();
    asked = [];
    final repository = _MockBundleRepository();
    when(
      () => repository.getBundles(
        search: any(named: 'search'),
        customerId: any(named: 'customerId'),
        hasOpenOrders: any(named: 'hasOpenOrders'),
        state: any(named: 'state'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((call) async {
      final question = (
        search: call.namedArguments[#search] as String?,
        state: call.namedArguments[#state] as String?,
      );
      asked.add(question);
      final items = answer(question.search, question.state);

      return Right(
        Paginated<OrderBundle>(
          items: items,
          meta: PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: items.length),
        ),
      );
    });
    sl.registerFactoryParam<OrderBundlesCubit, int?, void>(
      (customerId, _) =>
          OrderBundlesCubit(getBundles: GetOrderBundles(repository), customerId: customerId),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp.router(
          theme: ThemeData(colorScheme: scheme),
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: GoRouter(
            routes: [
              GoRoute(path: '/', builder: (_, _) => const OrderBundlesPage()),
              GoRoute(
                path: '/order-bundles/:id',
                builder: (context, state) => Scaffold(
                  body: TextButton(
                    onPressed: () => context.pop(),
                    child: Text('المجموعة ${state.pathParameters['id']}'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String term) async {
    await tester.enterText(find.byType(TextField), term);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  String selected(WidgetTester tester) => tester
      .widgetList<FilterOptionChip>(find.byType(FilterOptionChip))
      .singleWhere((chip) => chip.isSelected)
      .label;

  testWidgets('back from a bundle the list is read again: a deleted one leaves, figures move', (
    tester,
  ) async {
    // Arrange
    final answers = [
      [bundle(2), bundle(1)],
      [bundle(2, remaining: '0.00')],
    ];
    await open(tester, (_, _) => answers.removeAt(0));
    expect(find.text('G1'), findsOneWidget);
    expect(find.text('المتبقي 60.00'), findsNWidgets(2));

    // Act — G1 is opened (and, say, deleted there), then left.
    await tester.tap(find.text('G1'));
    await tester.pumpAndSettle();
    expect(find.text('المجموعة 1'), findsOneWidget);
    await tester.tap(find.text('المجموعة 1'));
    await tester.pumpAndSettle();

    // Assert — once on opening, once on coming back; G1 is gone and G2's figure is new.
    expect(asked, hasLength(2));
    expect(find.text('G1'), findsNothing);
    expect(find.text('G2'), findsOneWidget);
    expect(find.text('المتبقي 0.00'), findsOneWidget);
  });

  testWidgets('four filters, open first and chosen', (tester) async {
    // Arrange / Act
    await open(tester, (_, _) => [bundle(1)]);

    // Assert
    final chips = tester.widgetList<FilterOptionChip>(find.byType(FilterOptionChip));
    expect(chips.map((chip) => chip.label), ['المفتوحة', 'غير جاهزة', 'جاهزة', 'الكل']);
    expect(selected(tester), 'المفتوحة');
    expect(asked, [(search: null, state: 'open')]);
  });

  testWidgets('a row says how ready the bundle is, in its colour', (tester) async {
    // Arrange / Act
    await open(tester, (_, _) => [bundle(2, state: BundleState.partiallyReady, ready: 2)]);

    // Assert
    expect(find.text('G2'), findsOneWidget);
    expect(find.text('المتبقي 60.00'), findsOneWidget);
    expect(find.text('3 طلبيات'), findsOneWidget);
    expect(tester.widget<Text>(find.text('2/3 جاهزة')).style!.color, scheme.bundleYellow.text);
    final icon = find.descendant(
      of: find.byType(BundleRow),
      matching: find.byIcon(AppIcons.bundle),
    );
    expect(tester.widget<Icon>(icon).color, scheme.bundleYellow.text);
  });

  testWidgets('the count stays beside its word when the customer has a Latin name', (tester) async {
    // Arrange / Act
    await open(
      tester,
      (_, _) => [
        bundle(1).copyWith(
          customer: const Customer(
            id: 5,
            code: 'A991',
            name: 'Eyad Fhima',
            phone: '0911111111',
            isActive: true,
          ),
        ),
      ],
    );

    // Assert — right to left: the name, the count, then its word.
    final line = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.textContaining('Eyad Fhima'), matching: find.byType(RichText)),
    );
    final text = line.text.toPlainText();
    Rect box(String part) {
      final start = text.indexOf(part);

      return line
          .getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: start + part.length))
          .single
          .toRect();
    }

    expect(box('Eyad Fhima').left, greaterThanOrEqualTo(box('3').right));
    expect(box('3').left, greaterThanOrEqualTo(box('طلبيات').right));
  });

  testWidgets('the remaining amount keeps its own colour whatever the readiness', (tester) async {
    // Arrange / Act
    await open(
      tester,
      (_, _) => [
        bundle(2, state: BundleState.ready, ready: 3),
        bundle(1, state: BundleState.notReady),
      ],
    );

    // Assert
    final colours = tester
        .widgetList<Text>(find.text('المتبقي 60.00'))
        .map((text) => text.style!.color)
        .toSet();
    expect(colours, hasLength(1));
  });

  testWidgets('a row without readiness, an older server, still draws', (tester) async {
    // Arrange / Act
    await open(tester, (_, _) => [bundle(1)]);

    // Assert
    expect(find.text('G1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a search that finds nothing offers to look in all, with the same term', (
    tester,
  ) async {
    // Arrange — the bundle is a completed one.
    await open(tester, (search, state) => search == null || state == null ? [bundle(1)] : []);

    // Act
    await search(tester, '1879');

    // Assert
    expect(find.text('قد تكون المجموعة ضمن المكتملة'), findsOneWidget);

    // Act
    await tester.tap(find.text('ابحث في الكل'));
    await tester.pumpAndSettle();

    // Assert
    expect(asked.last, (search: '1879', state: null));
    expect(selected(tester), 'الكل');
    expect(find.text('G1'), findsOneWidget);
  });

  testWidgets('it is not offered under «الكل», nor when nothing was searched', (tester) async {
    // Arrange / Act
    await open(tester, (_, _) => []);

    // Assert — nothing searched.
    expect(find.text('لا توجد مجموعات'), findsOneWidget);
    expect(find.text('ابحث في الكل'), findsNothing);

    // Act
    await tester.tap(find.text('الكل'));
    await tester.pumpAndSettle();
    await search(tester, '1879');

    // Assert — already in all.
    expect(asked.last, (search: '1879', state: null));
    expect(find.text('ابحث في الكل'), findsNothing);
    expect(find.text('قد تكون المجموعة ضمن المكتملة'), findsNothing);
  });

  testWidgets('the chosen filter survives opening a bundle and coming back', (tester) async {
    // Arrange
    await open(tester, (_, _) => [bundle(1, state: BundleState.ready, ready: 3)]);
    await tester.tap(find.text('جاهزة'));
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('G1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المجموعة 1'));
    await tester.pumpAndSettle();

    // Assert
    expect(selected(tester), 'جاهزة');
    expect(asked.map((question) => question.state), ['open', 'ready', 'ready']);
  });

  testWidgets('chips, a long name and the row all fit a narrow phone', (tester) async {
    // Arrange
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Act
    await open(
      tester,
      (_, _) => [bundle(123456, remaining: '1234567.00', state: BundleState.empty)],
    );

    // Assert
    expect(tester.takeException(), isNull);
  });
}
