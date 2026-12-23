import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/theme/theme.dart';
import 'package:dayaa/features/order_bundles/models/bundle_readiness.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_chip.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// The bundle chip and where it shows on an order card.
///
/// Arrange - Act - Assert throughout.
void main() {
  const ref = OrderBundleRef(id: 12, code: 'G12', ordersCount: 3);

  OrderBundleRef refIn(BundleState state, {int ready = 2}) => ref.copyWith(
    readiness: BundleReadiness(state: state, readyCount: ready, activeCount: 3, deliveredCount: 0),
  );

  Order order({OrderBundleRef? bundle}) => Order(
    id: 1,
    code: '1',
    status: OrderStatus.ready,
    statusLabel: 'جاهزة',
    isFinal: false,
    customerId: 10,
    cityId: 1,
    designSource: 'customer',
    cityName: 'طرابلس',
    fulfilmentTypeLabel: 'توصيل',
    isOfficePickup: false,
    designSourceLabel: 'من الزبون',
    itemsTotal: '110.00',
    designFee: '0.00',
    deliveryPrice: '15.00',
    discount: '0.00',
    grandTotal: '125.00',
    bundle: bundle,
  );

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    List<String>? opened,
    ColorScheme? scheme,
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(body: SingleChildScrollView(child: child)),
        ),
        GoRoute(
          path: '/order-bundles/:id',
          builder: (_, state) {
            opened?.add(state.pathParameters['id']!);

            return const Scaffold(body: Text('bundle page'));
          },
        ),
      ],
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp.router(
          locale: const Locale('ar'),
          theme: ThemeData(colorScheme: scheme),
          routerConfig: router,
          builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Color tagFill(WidgetTester tester) => tester
      .widget<Material>(
        find.descendant(of: find.byType(BundleChip), matching: find.byType(Material)).first,
      )
      .color!;

  testWidgets('the tag names the bundle and says how ready it is, in the colour of its state', (
    tester,
  ) async {
    for (final scheme in [MaterialTheme.lightScheme(), MaterialTheme.darkScheme()]) {
      final tones = {
        BundleState.partiallyReady: scheme.bundleYellow,
        BundleState.ready: scheme.bundleGreen,
        BundleState.delivered: scheme.bundleBlue,
        BundleState.notReady: scheme.bundleGrey,
        BundleState.allCancelled: scheme.bundleGrey,
        BundleState.empty: scheme.bundleGrey,
        BundleState.unknown: scheme.bundleGrey,
      };

      for (final MapEntry(key: state, value: tone) in tones.entries) {
        // Arrange / Act
        final tagged = refIn(state);
        await pump(tester, BundleChip(ref: tagged), scheme: scheme);

        // Assert
        expect(find.text('مجموعة G12'), findsOneWidget);
        final label = tester.widget<Text>(find.text(tagged.readiness!.label));
        expect(label.style!.color, tone.text, reason: '$state');
        expect(tagFill(tester), tone.fill, reason: '$state');
      }
    }
  });

  testWidgets('without readiness, an older server, the tag is grey and says the count', (
    tester,
  ) async {
    // Arrange / Act
    final scheme = MaterialTheme.lightScheme();
    await pump(tester, const BundleChip(ref: ref), scheme: scheme);

    // Assert
    expect(find.text('مجموعة G12'), findsOneWidget);
    expect(find.text('3 طلبيات'), findsOneWidget);
    expect(tagFill(tester), scheme.bundleGrey.fill);
  });

  testWidgets('the code comes before the count, read from the right', (tester) async {
    // Arrange / Act
    await pump(tester, BundleChip(ref: refIn(BundleState.partiallyReady)));

    // Assert
    expect(
      tester.getCenter(find.text('مجموعة G12')).dx,
      greaterThan(tester.getCenter(find.text('2/3 جاهزة')).dx),
    );
  });

  testWidgets('the longest label fits a narrow phone', (tester) async {
    // Arrange
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Act
    await pump(tester, BundleChip(ref: refIn(BundleState.allCancelled).copyWith(code: 'G123456')));

    // Assert
    expect(tester.takeException(), isNull);
    expect(find.text('كل الطلبيات ملغاة'), findsOneWidget);
  });

  testWidgets('tapping the chip opens the bundle page', (tester) async {
    // Arrange
    final opened = <String>[];
    await pump(tester, const BundleChip(ref: ref), opened: opened);

    // Act
    await tester.tap(find.byType(BundleChip));
    await tester.pumpAndSettle();

    // Assert
    expect(opened, ['12']);
    expect(find.text('bundle page'), findsOneWidget);
  });

  testWidgets('an order card shows the chip only when the order is in a bundle', (tester) async {
    // Arrange / Act
    await pump(tester, OrderCard(order: order(bundle: ref)));

    // Assert
    expect(find.byType(BundleChip), findsOneWidget);

    // Arrange / Act
    await pump(tester, OrderCard(order: order()));

    // Assert
    expect(find.byType(BundleChip), findsNothing);
  });
}
