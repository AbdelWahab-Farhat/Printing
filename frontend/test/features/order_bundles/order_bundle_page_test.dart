import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/carrier/repositories/carrier_repository.dart';
import 'package:dayaa/features/carrier/usecases/lodge_order.dart';
import 'package:dayaa/features/customers/models/customer.dart';
import 'package:dayaa/features/order_bundles/models/bundle_hand_back.dart';
import 'package:dayaa/features/order_bundles/models/bundle_readiness.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundle_cubit.dart';
import 'package:dayaa/features/order_bundles/presentation/views/order_bundle_page.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_card.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/usecases/get_orders.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockBundleRepository extends Mock implements OrderBundleRepository {}

class _MockCarrierRepository extends Mock implements CarrierRepository {}

class _MockOrderRepository extends Mock implements OrderRepository {}

/// The bundle page: its totals, and when «إرسال معاً للنورس» is offered.
///
/// Arrange - Act - Assert throughout.
void main() {
  Order order(int id, {OrderStatus status = OrderStatus.ready}) => Order(
    id: id,
    code: '$id',
    status: status,
    statusLabel: status.label,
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
  );

  /// The page alone, or under a router whose new-order screen is a stub to go back from when
  /// [routed].
  // The real face, for the test that measures labels: the test font's letters are all one wide
  // square. Loaded before any test, because the "fonts changed" frame would outlive the test.
  setUpAll(() async {
    final font = FontLoader('Almarai')
      ..addFont(
        Future.value(File('assets/fonts/Almarai-Bold.ttf').readAsBytesSync().buffer.asByteData()),
      );
    await font.load();
  });

  Future<_MockBundleRepository> open(
    WidgetTester tester,
    List<String> permissions,
    List<Order> orders, {
    bool routed = false,
    ThemeData? theme,
    List<String>? opened,
  }) async {
    await Injector.reset();

    final repository = _MockBundleRepository();
    when(() => repository.getBundle(4)).thenAnswer(
      (_) async => Right(
        OrderBundle(
          id: 4,
          code: 'G4',
          customerId: 10,
          customer: const Customer(
            id: 10,
            code: 'A991',
            name: 'Eyad Fhima',
            phone: '0911111111',
            isActive: true,
          ),
          readiness: const BundleReadiness(
            state: BundleState.partiallyReady,
            readyCount: 1,
            activeCount: 2,
            deliveredCount: 0,
          ),
          ordersCount: orders.length,
          totals: const OrderBundleTotals(
            grandTotal: '250.00',
            paidAmount: '50.00',
            remainingAmount: '200.00',
          ),
          orders: orders,
        ),
      ),
    );

    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          AuthUser(id: 1, name: 'عبدالوهاب', phone: '0911234567', permissions: permissions),
        ),
      )
      ..registerFactoryParam<OrderBundleCubit, int, void>(
        (bundleId, _) => OrderBundleCubit(
          bundleId: bundleId,
          getBundle: GetOrderBundle(repository),
          attachOrders: AttachOrdersToBundle(repository),
          detachOrder: DetachOrderFromBundle(repository),
          updateNotes: UpdateOrderBundleNotes(repository),
          deleteBundle: DeleteOrderBundle(repository),
          lodgeTogether: LodgeOrdersTogether(_MockCarrierRepository()),
          getOrders: GetOrders(_MockOrderRepository()),
        ),
      );

    const delegates = [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => routed
            ? MaterialApp.router(
                theme: theme,
                locale: const Locale('ar'),
                supportedLocales: const [Locale('ar')],
                localizationsDelegates: delegates,
                routerConfig: GoRouter(
                  routes: [
                    GoRoute(path: '/', builder: (_, _) => const OrderBundlePage(bundleId: 4)),
                    GoRoute(
                      path: '/orders/:id',
                      builder: (_, state) {
                        opened?.add(state.pathParameters['id']!);

                        return const Scaffold(body: Text('order page'));
                      },
                    ),
                    GoRoute(
                      path: Routes.newCustomerOrder(10),
                      builder: (context, state) => Scaffold(
                        body: TextButton(
                          onPressed: () => context.pop(),
                          child: Text('طلبية جديدة ${state.uri.queryParameters['bundle']}'),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : MaterialApp(
                theme: theme,
                locale: const Locale('ar'),
                supportedLocales: const [Locale('ar')],
                localizationsDelegates: delegates,
                home: const OrderBundlePage(bundleId: 4),
              ),
      ),
    );
    await tester.pumpAndSettle();

    return repository;
  }

  tearDown(Injector.reset);

  /// Opens the folded row of order [id].
  Future<void> unfold(WidgetTester tester, int id) async {
    await tester.ensureVisible(find.text('#$id'));
    await tester.tap(find.text('#$id'));
    await tester.pumpAndSettle();
  }

  testWidgets('the totals render the three figures the server summed', (tester) async {
    // Arrange / Act
    await open(tester, ['orders.view'], [order(1)]);

    // Assert
    expect(find.text('250.00'.grouped), findsOneWidget);
    expect(find.text('50.00'.grouped), findsOneWidget);
    expect(find.text('200.00'.grouped), findsOneWidget);
  });

  testWidgets('without the carrier grant there is no ship button', (tester) async {
    // Arrange / Act
    await open(tester, ['orders.view'], [order(1), order(2)]);

    // Assert
    expect(find.text('إرسال معاً للنورس'), findsNothing);
  });

  testWidgets('a single ready order leaves the ship button disabled', (tester) async {
    // Arrange / Act
    await open(tester, ['orders.view', 'carrier.manage'], [order(1)]);

    // Assert
    final button = tester.widget<AppButton>(find.widgetWithText(AppButton, 'إرسال معاً للنورس'));
    expect(button.onPressed, isNull);
  });

  testWidgets('two ready orders enable it, and a printing one is named under it', (tester) async {
    // Arrange / Act
    await open(
      tester,
      ['orders.view', 'carrier.manage'],
      [order(1), order(2), order(3, status: OrderStatus.printing)],
    );

    // Assert
    final button = tester.widget<AppButton>(find.widgetWithText(AppButton, 'إرسال معاً للنورس'));
    expect(button.onPressed, isNotNull);
    expect(find.text('طلبية #3: لم تجهز بعد'), findsOneWidget);
  });

  testWidgets('without orders.manage the order-changing actions are hidden', (tester) async {
    // Arrange / Act
    await open(tester, ['orders.view'], [order(1)]);
    await unfold(tester, 1);

    // Assert
    expect(find.text('طلب جديد'), findsNothing);
    expect(find.text('ربط طلبات'), findsNothing);
    expect(find.text('إزالة من المجموعة', skipOffstage: false), findsNothing);
    expect(find.byTooltip('تعديل الملاحظات'), findsNothing);
    expect(find.byTooltip('خيارات المجموعة'), findsNothing);
  });

  testWidgets('with orders.manage they are offered', (tester) async {
    // Arrange / Act
    await open(tester, ['orders.view', 'orders.manage'], [order(1)]);
    expect(find.text('إزالة من المجموعة', skipOffstage: false), findsNothing);
    await unfold(tester, 1);

    // Assert
    expect(find.text('طلب جديد'), findsOneWidget);
    expect(find.text('ربط طلبات'), findsOneWidget);
    expect(find.text('إزالة من المجموعة', skipOffstage: false), findsOneWidget);
    expect(find.byTooltip('تعديل الملاحظات'), findsOneWidget);
    expect(find.byTooltip('خيارات المجموعة'), findsOneWidget);
  });

  testWidgets('an order in an open parcel cannot be taken out of the bundle', (tester) async {
    // Arrange / Act — the carrier holds it with the others.
    await open(
      tester,
      ['orders.view', 'orders.manage'],
      [order(1).copyWith(nawrisParcel: const NawrisParcelRef(code: 'NW3', isOpen: true))],
    );
    await unfold(tester, 1);
    expect(find.byType(OrderCard), findsOneWidget);

    // Assert
    expect(find.text('إزالة من المجموعة', skipOffstage: false), findsNothing);
  });

  testWidgets('«إزالة من المجموعة» asks first, and only a yes takes the order out', (tester) async {
    // Arrange
    final repository = await open(tester, ['orders.view', 'orders.manage'], [order(1)]);
    when(
      () => repository.detach(4, 1),
    ).thenAnswer((_) async => Completer<Either<Failure, OrderBundle>>().future);

    await unfold(tester, 1);

    // Act — asked, then declined.
    final detach = find.text('إزالة من المجموعة', skipOffstage: false);
    await tester.ensureVisible(detach);
    await tester.pumpAndSettle();
    await tester.tap(detach);
    await tester.pumpAndSettle();
    expect(find.text('إزالة الطلبية من المجموعة؟'), findsOneWidget);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    // Assert
    verifyNever(() => repository.detach(any(), any()));

    // Act — asked again, then confirmed.
    await tester.tap(detach);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إزالة'));
    await tester.pump();

    // Assert
    verify(() => repository.detach(4, 1)).called(1);
  });

  testWidgets('the notes are typed in the app’s own text field', (tester) async {
    // Arrange
    await open(tester, ['orders.view', 'orders.manage'], [order(1)]);

    // Act
    await tester.tap(find.byTooltip('تعديل الملاحظات'));
    await tester.pumpAndSettle();

    // Assert
    expect(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(AppTextField)),
      findsOneWidget,
    );
  });

  testWidgets('the ship button does not spin while another move is under way', (tester) async {
    // Arrange — the notes save is left hanging, so the bundle stays busy.
    final repository = await open(
      tester,
      ['orders.view', 'orders.manage', 'carrier.manage'],
      [order(1), order(2)],
    );
    when(
      () => repository.updateNotes(4, any()),
    ).thenAnswer((_) => Completer<Either<Failure, OrderBundle>>().future);

    // Act
    await tester.tap(find.byTooltip('تعديل الملاحظات'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ملاحظة');
    await tester.tap(find.text('حفظ'));
    await tester.pump();

    // Assert — unavailable, but not claiming to ship.
    final button = tester.widget<AppButton>(find.widgetWithText(AppButton, 'إرسال معاً للنورس'));
    expect(button.isLoading, isFalse);
    expect(button.onPressed, isNull);
  });

  testWidgets('back from «طلب جديد» the bundle is read again, whatever came back', (tester) async {
    // Arrange
    final repository = await open(
      tester,
      ['orders.view', 'orders.manage'],
      [order(1)],
      routed: true,
    );

    // Act — the new-order screen is opened for this bundle, then left with no result.
    await tester.tap(find.text('طلب جديد'));
    await tester.pumpAndSettle();
    expect(find.text('طلبية جديدة 4'), findsOneWidget);
    await tester.tap(find.text('طلبية جديدة 4'));
    await tester.pumpAndSettle();

    // Assert — once on opening, once on coming back.
    verify(() => repository.getBundle(4)).called(2);
  });

  testWidgets('orders start folded, and several can be open at once', (tester) async {
    // Arrange / Act — tall enough that the first open card leaves the second row on screen.
    tester.view
      ..physicalSize = const Size(430, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, ['orders.view'], [order(1), order(2)]);

    // Assert — a row alone says the number, the status and the price.
    expect(find.byType(OrderCard), findsNothing);
    expect(find.text('#1'), findsOneWidget);
    expect(find.text(OrderStatus.ready.label), findsNWidgets(2));
    expect(find.text('125.00'.grouped), findsNWidgets(2));

    // Act
    await unfold(tester, 1);
    await unfold(tester, 2);

    // Assert
    expect(find.byType(OrderCard, skipOffstage: false), findsNWidgets(2));
  });

  testWidgets('a tap on an open card goes to the order, and it is still open on return', (
    tester,
  ) async {
    // Arrange
    final opened = <String>[];
    await open(tester, ['orders.view'], [order(1)], routed: true, opened: opened);
    await unfold(tester, 1);

    // Act
    await tester.tap(find.byType(OrderCard));
    await tester.pumpAndSettle();

    // Assert
    expect(opened, ['1']);

    // Act
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(OrderCard), findsOneWidget);
  });

  testWidgets('the header says whose it is and how ready, and the number is only in the title', (
    tester,
  ) async {
    // Arrange / Act
    await open(tester, ['orders.view'], [order(1)]);

    // Assert
    expect(find.text('مجموعة G4'), findsOneWidget);
    expect(find.text('G4'), findsNothing);
    expect(find.text('Eyad Fhima'), findsOneWidget);
    expect(find.text('A991'), findsOneWidget);
    expect(find.text('1/2 جاهزة'), findsOneWidget);
  });

  testWidgets('the short button labels are not cut on a narrow phone', (tester) async {
    // Arrange
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Act
    await open(
      tester,
      ['orders.view', 'orders.manage'],
      [order(1)],
      theme: ThemeData(fontFamily: 'Almarai'),
    );

    // Assert
    for (final label in ['طلب جديد', 'ربط طلبات']) {
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(of: find.text(label), matching: find.byType(RichText)),
      );
      expect(
        text.getMaxIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(text.size.width),
        reason: label,
      );
    }
  });

  testWidgets('delete sits in the menu, and asks first', (tester) async {
    // Arrange
    final repository = await open(tester, ['orders.view', 'orders.manage'], [order(1)]);
    expect(find.text('حذف المجموعة'), findsNothing);

    // Act
    await tester.tap(find.byTooltip('خيارات المجموعة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف المجموعة'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('حذف المجموعة؟'), findsOneWidget);
    expect(find.text('تُحذف المجموعة فقط، وتبقى طلبياتها كما هي دون مجموعة.'), findsOneWidget);
    verifyNever(() => repository.delete(any()));
  });

  testWidgets('orders waiting for the same thing share one line', (tester) async {
    // Arrange / Act
    await open(
      tester,
      ['orders.view', 'carrier.manage'],
      [
        for (final id in [1, 2, 3]) order(id, status: OrderStatus.printing),
      ],
    );

    // Assert
    expect(find.text('بانتظار جاهزية 3 طلبيات'), findsOneWidget);
    expect(find.text('طلبية #1: لم تجهز بعد'), findsNothing);
  });

  testWidgets('an empty bundle says so and can still take orders', (tester) async {
    // Arrange / Act
    await open(tester, ['orders.view', 'orders.manage', 'carrier.manage'], []);

    // Assert
    expect(find.text('لا توجد طلبيات في هذه المجموعة'), findsOneWidget);
    expect(find.text('طلب جديد'), findsOneWidget);
    expect(find.text('ربط طلبات'), findsOneWidget);
    final ship = tester.widget<AppButton>(find.widgetWithText(AppButton, 'إرسال معاً للنورس'));
    expect(ship.onPressed, isNull);
    expect(find.text('لا توجد طلبيات قابلة للإرسال'), findsOneWidget);
  });

  testWidgets('a folded row fits a narrow phone with the longest status', (tester) async {
    // Arrange
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Act
    await open(
      tester,
      ['orders.view', 'orders.manage', 'carrier.manage'],
      [order(123456, status: OrderStatus.returnedCarrier).copyWith(grandTotal: '1234567.00')],
    );

    // Assert
    expect(tester.takeException(), isNull);
  });

  group('what it leaves for the list that opened it', () {
    /// Opens the page the way a list does and answers with what came back once [act] is done and
    /// the page is left.
    Future<BundleHandBack?> visit(
      WidgetTester tester, {
      Future<void> Function(_MockBundleRepository repository, GoRouter router)? act,
      bool loads = true,
    }) async {
      final repository = await open(tester, ['orders.view', 'orders.manage'], [order(1)]);
      if (!loads) {
        when(
          () => repository.getBundle(4),
        ).thenAnswer((_) => Completer<Either<Failure, OrderBundle>>().future);
      }

      BundleHandBack? answer;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  answer = await context.pushForResult<BundleHandBack>(Routes.orderBundle(4));
                },
                child: const Text('list'),
              ),
            ),
          ),
          GoRoute(
            path: Routes.orderBundlePath,
            builder: (_, _) => const OrderBundlePage(bundleId: 4),
          ),
          GoRoute(
            path: '/orders/:id',
            builder: (_, _) => const Scaffold(body: Text('order')),
          ),
        ],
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
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('list'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      if (act != null) await act(repository, router);
      if (router.canPop()) router.pop();
      await tester.pumpAndSettle();

      return answer;
    }

    testWidgets('the bundle it was showing', (tester) async {
      final answer = await visit(tester);

      expect(answer!.bundle!.orders.single.id, 1);
      expect(answer.stale, isFalse);
    });

    /// Opens order 1 from the bundle page and comes back.
    Future<void> visitOrder(WidgetTester tester, GoRouter router) async {
      await unfold(tester, 1);
      await tester.tap(find.byType(OrderCard));
      await tester.pumpAndSettle();
      expect(find.text('order'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
    }

    testWidgets('a warning when it is left before the re-read after an order lands', (
      tester,
    ) async {
      final answer = await visit(
        tester,
        act: (repository, router) async {
          when(
            () => repository.getBundle(4),
          ).thenAnswer((_) => Completer<Either<Failure, OrderBundle>>().future);
          await visitOrder(tester, router);
        },
      );

      expect(answer!.stale, isTrue);
    });

    testWidgets('and when that re-read is refused', (tester) async {
      final answer = await visit(
        tester,
        act: (repository, router) async {
          when(
            () => repository.getBundle(4),
          ).thenAnswer((_) async => const Left(Failure.server(message: 'تعذّر الاتصال')));
          await visitOrder(tester, router);
          // The refusal's own snackbar timer.
          await tester.pump(const Duration(seconds: 6));
        },
      );

      expect(answer!.stale, isTrue);
    });

    testWidgets('no warning once it has landed', (tester) async {
      final answer = await visit(tester, act: (_, router) => visitOrder(tester, router));

      expect(answer!.stale, isFalse);
    });

    testWidgets('a warning when it is left with a move still unanswered', (tester) async {
      final answer = await visit(
        tester,
        act: (repository, _) async {
          when(
            () => repository.detach(4, 1),
          ).thenAnswer((_) => Completer<Either<Failure, OrderBundle>>().future);
          await unfold(tester, 1);
          await tester.ensureVisible(find.text('إزالة من المجموعة'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('إزالة من المجموعة'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('إزالة'));
          await tester.pumpAndSettle();
          verify(() => repository.detach(4, 1)).called(1);
        },
      );

      expect(answer!.stale, isTrue);
    });

    testWidgets('null for the bundle once it was deleted', (tester) async {
      final answer = await visit(
        tester,
        act: (repository, _) async {
          when(() => repository.delete(4)).thenAnswer((_) async => const Right('ok'));
          await tester.tap(find.byTooltip('خيارات المجموعة'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('حذف المجموعة'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('حذف'));
          await tester.pumpAndSettle();
          // The success message's own timer.
          await tester.pump(const Duration(seconds: 4));
        },
      );

      expect(answer, isNotNull);
      expect(answer!.bundle, isNull);
    });

    testWidgets('nothing when it is left before the bundle arrived', (tester) async {
      expect(await visit(tester, loads: false), isNull);
    });
  });
}
