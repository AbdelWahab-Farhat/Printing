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

  Future<void> pump(WidgetTester tester, Widget child, {List<String>? opened}) async {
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
        builder: (context, _) =>
            MaterialApp.router(locale: const Locale('ar'), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the chip names the bundle and says how many orders it holds', (tester) async {
    // Arrange / Act
    await pump(tester, const BundleChip(ref: ref));

    // Assert
    expect(find.text('مجموعة G12 · 3 طلبيات'), findsOneWidget);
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
