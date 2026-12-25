import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// «إرجاع للمورد» is a page of its own, behind `purchase_orders.return`: a deep link does not
/// open it for somebody without the grant.
///
/// Arrange - Act - Assert throughout.
void main() {
  setUp(Injector.reset);
  tearDown(Injector.reset);

  final location = Uri.parse(Routes.purchaseOrderReturn);

  GoRoute route() =>
      AppRouter.instance.configuration.findMatch(location).matches.last.route as GoRoute;

  /// Asks the route itself where the holder of [permissions] goes, with no page built.
  Future<String?> redirectFor(WidgetTester tester, List<String> permissions) async {
    sl.registerSingleton<Session>(
      Session()
        ..adopt(AuthUser(id: 1, name: 'عبدالوهاب', phone: '0911234567', permissions: permissions)),
    );
    await tester.pumpWidget(const SizedBox());

    return route().redirect!(
      tester.element(find.byType(SizedBox)),
      GoRouterState(
        AppRouter.instance.configuration,
        uri: location,
        matchedLocation: Routes.purchaseOrderReturn,
        fullPath: Routes.purchaseOrderReturn,
        pathParameters: const {},
        pageKey: const ValueKey('purchase-order-return'),
      ),
    );
  }

  testWidgets('the word «return» is not read as an order id', (tester) async {
    // Assert
    expect(route().path, Routes.purchaseOrderReturn);
  });

  testWidgets('somebody who may not return goods is sent back to the orders', (tester) async {
    // Act
    final target = await redirectFor(tester, const ['purchase_orders.view']);

    // Assert
    expect(target, Routes.purchaseOrders);
  });

  testWidgets('somebody who may goes through', (tester) async {
    // Act
    final target = await redirectFor(tester, const [
      'purchase_orders.view',
      'purchase_orders.return',
    ]);

    // Assert
    expect(target, isNull);
  });
}
