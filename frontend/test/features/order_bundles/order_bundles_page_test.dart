import 'dart:async';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/theme/theme.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/widgets/search_field.dart';
import 'package:dayaa/features/customers/models/customer.dart';
import 'package:dayaa/features/order_bundles/models/bundle_filter.dart';
import 'package:dayaa/features/order_bundles/models/bundle_hand_back.dart';
import 'package:dayaa/features/order_bundles/models/bundle_readiness.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundles_cubit.dart';
import 'package:dayaa/features/order_bundles/presentation/views/order_bundles_page.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_filter_bar.dart';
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

  OrderBundle bundle(
    int id, {
    String remaining = '60.00',
    String total = '100.00',
    BundleState? state,
    int ready = 0,
    int orders = 3,
  }) => OrderBundle(
    id: id,
    code: 'G$id',
    customerId: 1,
    ordersCount: orders,
    totals: OrderBundleTotals(grandTotal: total, paidAmount: '40.00', remainingAmount: remaining),
    readiness: state == null
        ? null
        : BundleReadiness(state: state, readyCount: ready, activeCount: 3, deliveredCount: 0),
  );

  /// Every question the page asked, in order.
  late List<({String? search, String? state})> asked;

  tearDown(Injector.reset);

  /// The page under a router whose bundle page is a stub that hands back [back] and is left.
  /// [answer] says what the server finds for one question.
  Future<void> open(
    WidgetTester tester,
    FutureOr<List<OrderBundle>> Function(String? search, String? state) answer, {
    BundleHandBack? back,
    bool reduceMotion = false,
    double textScale = 1,
  }) async {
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
      final items = await answer(question.search, question.state);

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
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: reduceMotion, textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          routerConfig: GoRouter(
            routes: [
              GoRoute(path: '/', builder: (_, _) => const OrderBundlesPage()),
              GoRoute(
                path: '/order-bundles/:id',
                builder: (context, state) => Scaffold(
                  body: TextButton(
                    onPressed: () {
                      context.handBack(back);
                      context.pop();
                    },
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

  String selected(WidgetTester tester) =>
      tester.widget<BundleFilterBar>(find.byType(BundleFilterBar)).selected.label;

  Future<void> visit(WidgetTester tester, int id) async {
    await tester.tap(find.text('G$id'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المجموعة $id'));
    await tester.pumpAndSettle();
  }

  group('back from a bundle', () {
    testWidgets('its row takes the new figures and nothing is asked again', (tester) async {
      // Arrange
      await open(
        tester,
        (_, _) => [bundle(2), bundle(1, state: BundleState.notReady)],
        back: BundleHandBack(bundle(1, remaining: '10.00', state: BundleState.ready, ready: 3)),
      );

      // Act
      await visit(tester, 1);

      // Assert
      expect(asked, hasLength(1));
      expect(find.text('3/3 جاهزة'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('60'), findsOneWidget);
    });

    testWidgets('a deleted one leaves the list', (tester) async {
      // Arrange
      await open(tester, (_, _) => [bundle(2), bundle(1)], back: const BundleHandBack(null));

      // Act
      await visit(tester, 1);

      // Assert
      expect(asked, hasLength(1));
      expect(find.text('G1'), findsNothing);
      expect(find.text('G2'), findsOneWidget);
    });

    testWidgets('one delivered meanwhile leaves the open bundles', (tester) async {
      // Arrange
      await open(
        tester,
        (_, _) => [bundle(2), bundle(1)],
        back: BundleHandBack(bundle(1, state: BundleState.delivered, ready: 3)),
      );

      // Act
      await visit(tester, 1);

      // Assert
      expect(find.text('G1'), findsNothing);
    });

    testWidgets('left with a move unanswered, the list asks for itself', (tester) async {
      // Arrange
      final answers = [
        [bundle(2), bundle(1)],
        [bundle(2, remaining: '0.00')],
      ];
      await open(
        tester,
        (_, _) => answers.removeAt(0),
        back: BundleHandBack(bundle(1), stale: true),
      );

      // Act
      await visit(tester, 1);

      // Assert
      expect(asked, hasLength(2));
      expect(find.text('G1'), findsNothing);
      expect(find.text('مدفوعة بالكامل'), findsOneWidget);
    });

    testWidgets('a page that had nothing to say leaves the list as it was', (tester) async {
      // Arrange
      await open(tester, (_, _) => [bundle(2), bundle(1)]);

      // Act
      await visit(tester, 1);

      // Assert
      expect(asked, hasLength(1));
      expect(find.text('G1'), findsOneWidget);
    });

    testWidgets('the list keeps its place', (tester) async {
      // Arrange — scrolled well down a long list.
      await open(
        tester,
        (_, _) => [for (var id = 20; id > 0; id--) bundle(id)],
        back: BundleHandBack(bundle(4, remaining: '7.00')),
      );
      await tester.dragUntilVisible(find.text('G4'), find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      final before = tester.getTopLeft(find.text('G4'));

      // Act
      await visit(tester, 4);

      // Assert
      expect(tester.getTopLeft(find.text('G4')), before);
      expect(find.text('7'), findsOneWidget);
    });
  });

  testWidgets('four filters, open first and chosen', (tester) async {
    // Arrange / Act
    await open(tester, (_, _) => [bundle(1)]);

    // Assert
    final labels = tester.widgetList<Text>(
      find.descendant(of: find.byType(BundleFilterBar), matching: find.byType(Text)),
    );
    expect(labels.map((text) => text.data), ['المفتوحة', 'غير جاهزة', 'جاهزة', 'الكل']);
    expect(selected(tester), 'المفتوحة');
    expect(asked, [(search: null, state: 'open')]);
  });

  testWidgets('the filters, the search box and the cards share both edges', (tester) async {
    // Arrange / Act
    await open(tester, (_, _) => [bundle(1)]);

    // Assert
    final bar = tester.getRect(find.byType(BundleFilterBar));
    for (final other in [SearchField, BundleRow]) {
      final rect = tester.getRect(find.byType(other));
      expect(rect.left, moreOrLessEquals(bar.left), reason: '$other');
      expect(rect.right, moreOrLessEquals(bar.right), reason: '$other');
    }
  });

  group('the highlight', () {
    /// How far the highlight is from the middle of [filter]'s word.
    double distance(WidgetTester tester, BundleFilter filter) =>
        (tester.getCenter(find.byKey(BundleFilterBar.highlightKey)).dx -
                tester
                    .getCenter(
                      find.descendant(
                        of: find.byType(BundleFilterBar),
                        matching: find.text(filter.label),
                      ),
                    )
                    .dx)
            .abs();

    testWidgets('sits under the chosen filter, whichever it is', (tester) async {
      // Arrange
      await open(tester, (_, _) => []);

      for (final filter in [...BundleFilter.values.reversed, BundleFilter.notReady]) {
        // Act
        await tester.tap(find.text(filter.label));
        await tester.pumpAndSettle();

        // Assert
        expect(distance(tester, filter), lessThan(1), reason: filter.name);
      }
    });

    testWidgets('follows a second tap while the first answer is on its way', (tester) async {
      // Arrange
      final slow = Completer<List<OrderBundle>>();
      await open(tester, (_, state) => state == 'open' ? [bundle(1)] : slow.future);

      // Act
      await tester.tap(find.text('غير جاهزة'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('الكل'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Assert
      expect(selected(tester), 'الكل');
      expect(distance(tester, BundleFilter.all), lessThan(1));
      slow.complete([bundle(1)]);
      await tester.pumpAndSettle();
    });

    testWidgets('jumps, with nothing animated, when motion is reduced', (tester) async {
      // Arrange
      await open(tester, (_, _) => [bundle(1)], reduceMotion: true);

      // Act — one frame only.
      await tester.tap(find.text('الكل'));
      await tester.pump();

      // Assert
      expect(find.byType(AnimatedSlide), findsNothing);
      expect(distance(tester, BundleFilter.all), lessThan(1));
      await tester.pumpAndSettle();
    });

    testWidgets('each filter says whether it is the chosen one', (tester) async {
      // Arrange
      final handle = tester.ensureSemantics();
      await open(tester, (_, _) => [bundle(1)]);

      // Assert
      for (final filter in BundleFilter.values) {
        expect(
          tester.getSemantics(find.text(filter.label)),
          isSemantics(
            label: filter.label,
            isButton: true,
            hasTapAction: true,
            isSelected: filter == BundleFilter.open,
          ),
          reason: filter.name,
        );
      }
      handle.dispose();
    });
  });

  testWidgets('a row says how ready the bundle is, in its colour', (tester) async {
    // Arrange / Act
    await open(tester, (_, _) => [bundle(2, state: BundleState.partiallyReady, ready: 2)]);

    // Assert
    expect(find.text('G2'), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
    expect(find.text('المتبقي'), findsOneWidget);
    expect(tester.widget<Text>(find.text('2/3 جاهزة')).style!.color, scheme.bundleYellow.text);
    final icon = find.descendant(
      of: find.byType(BundleRow),
      matching: find.byIcon(AppIcons.bundle),
    );
    expect(tester.widget<Icon>(icon).color, scheme.bundleYellow.text);
  });

  testWidgets('the order count is drawn only when readiness does not already say it', (
    tester,
  ) async {
    // Arrange / Act — three that count, a cancelled fourth, and an older server.
    await open(
      tester,
      (_, _) => [
        bundle(3, state: BundleState.notReady),
        bundle(2, state: BundleState.notReady, orders: 4),
        bundle(1, orders: 5),
      ],
    );

    // Assert
    expect(find.text('0/3 جاهزة'), findsNWidgets(2));
    expect(find.textContaining('3 طلبيات'), findsNothing);
    expect(find.textContaining('4 طلبيات'), findsOneWidget);
    expect(find.textContaining('5 طلبيات'), findsOneWidget);
  });

  testWidgets('what is left is written like every figure in the app', (tester) async {
    // Arrange / Act
    await open(
      tester,
      (_, _) => [bundle(2, remaining: '1250.00', total: '2000.00'), bundle(1, remaining: '603.50')],
    );

    // Assert
    expect(find.text('1,250'), findsOneWidget);
    expect(find.text('603.5'), findsOneWidget);
  });

  testWidgets('nothing left reads as fully paid, and a bundle that costs nothing says nothing', (
    tester,
  ) async {
    // Arrange / Act
    await open(
      tester,
      (_, _) => [
        bundle(2, remaining: '0.00'),
        bundle(1, remaining: '0.00', total: '0.00', state: BundleState.allCancelled),
      ],
    );

    // Assert
    expect(find.text('مدفوعة بالكامل'), findsOneWidget);
    expect(find.text('المتبقي'), findsNothing);
  });

  testWidgets('the customer reads after the code, a Latin name too', (tester) async {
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

    // Assert — right to left: the code, then the name.
    expect(
      tester.getRect(find.text('Eyad Fhima')).right,
      lessThan(tester.getRect(find.text('G1')).left),
    );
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
        .widgetList<Text>(find.text('60'))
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
    await visit(tester, 1);

    // Assert
    expect(selected(tester), 'جاهزة');
    expect(asked.map((question) => question.state), ['open', 'ready']);
  });

  for (final textScale in [1.0, 2.0]) {
    testWidgets('it all fits a narrow phone with text at $textScale', (tester) async {
      // Arrange
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const customer = Customer(
        id: 5,
        code: 'A991',
        name: 'مكتبة المنارة للقرطاسية والهدايا والتصوير',
        phone: '0911111111',
        isActive: true,
      );

      // Act
      await open(
        tester,
        textScale: textScale,
        (_, _) => [
          bundle(
            123456,
            remaining: '1234567.00',
            state: BundleState.allCancelled,
          ).copyWith(customer: customer),
          bundle(2, remaining: '0.00', state: BundleState.delivered).copyWith(customer: customer),
        ],
      );

      // Assert — nothing overflows, and the code and the figure are whole.
      expect(tester.takeException(), isNull);
      for (final whole in ['G123456', '1,234,567']) {
        final text = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(whole), matching: find.byType(RichText)),
        );
        expect(text.didExceedMaxLines, isFalse, reason: whole);
      }
    });
  }
}
