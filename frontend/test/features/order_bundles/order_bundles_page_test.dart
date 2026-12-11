import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundles_cubit.dart';
import 'package:dayaa/features/order_bundles/presentation/views/order_bundles_page.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockBundleRepository extends Mock implements OrderBundleRepository {}

/// The bundles list: what it shows once a bundle opened from it is left.
///
/// Arrange - Act - Assert throughout.
void main() {
  OrderBundle bundle(int id, {String remaining = '60.00'}) => OrderBundle(
    id: id,
    code: 'G$id',
    customerId: 1,
    ordersCount: 2,
    totals: OrderBundleTotals(
      grandTotal: '100.00',
      paidAmount: '40.00',
      remainingAmount: remaining,
    ),
  );

  Paginated<OrderBundle> pageOf(List<OrderBundle> items) => Paginated<OrderBundle>(
    items: items,
    meta: PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: items.length),
  );

  tearDown(Injector.reset);

  testWidgets('back from a bundle the list is read again: a deleted one leaves, figures move', (
    tester,
  ) async {
    // Arrange — the bundle page is a stub that is simply left.
    await Injector.reset();
    final repository = _MockBundleRepository();
    final answers = [
      pageOf([bundle(2), bundle(1)]),
      pageOf([bundle(2, remaining: '0.00')]),
    ];
    when(
      () => repository.getBundles(
        search: any(named: 'search'),
        customerId: any(named: 'customerId'),
        hasOpenOrders: any(named: 'hasOpenOrders'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async => Right(answers.removeAt(0)));
    sl.registerFactoryParam<OrderBundlesCubit, int?, void>(
      (customerId, _) =>
          OrderBundlesCubit(getBundles: GetOrderBundles(repository), customerId: customerId),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp.router(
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
    expect(find.text('G1'), findsOneWidget);
    expect(find.text('المتبقي 60.00'), findsNWidgets(2));

    // Act — G1 is opened (and, say, deleted there), then left.
    await tester.tap(find.text('G1'));
    await tester.pumpAndSettle();
    expect(find.text('المجموعة 1'), findsOneWidget);
    await tester.tap(find.text('المجموعة 1'));
    await tester.pumpAndSettle();

    // Assert — once on opening, once on coming back; G1 is gone and G2's figure is new.
    verify(
      () => repository.getBundles(
        search: any(named: 'search'),
        customerId: any(named: 'customerId'),
        hasOpenOrders: any(named: 'hasOpenOrders'),
        page: any(named: 'page'),
      ),
    ).called(2);
    expect(find.text('G1'), findsNothing);
    expect(find.text('G2'), findsOneWidget);
    expect(find.text('المتبقي 0.00'), findsOneWidget);
  });
}
