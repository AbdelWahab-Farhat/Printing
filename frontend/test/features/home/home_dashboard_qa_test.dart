import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/auth/repositories/auth_repository.dart';
import 'package:dayaa/features/auth/usecases/change_my_photo.dart';
import 'package:dayaa/features/auth/usecases/get_current_user.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/balance_visibility_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/repositories/balance_visibility_repository_impl.dart';
import 'package:dayaa/features/employee_wallet/repositories/employee_wallet_repository.dart';
import 'package:dayaa/features/employee_wallet/usecases/employee_wallet_usecases.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/viewmodel/home_cubit.dart';
import 'package:dayaa/features/home/presentation/views/home_page.dart';
import 'package:dayaa/features/home/presentation/widgets/status_board.dart';
import 'package:dayaa/features/home/repositories/status_board_layout_store.dart';
import 'package:dayaa/features/home/repositories/home_repository.dart';
import 'package:dayaa/features/home/usecases/get_home_summary.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/presentation/viewmodel/instant_prices_cubit.dart';
import 'package:dayaa/features/instant_prices/presentation/widgets/instant_sale_section.dart';
import 'package:dayaa/features/internal_tickets/models/internal_ticket.dart';
import 'package:dayaa/features/internal_tickets/presentation/viewmodel/internal_tickets_home_cubit.dart';
import 'package:dayaa/features/notifications/models/unread_count.dart';
import 'package:dayaa/features/notifications/presentation/viewmodel/unread_badge_cubit.dart';
import 'package:dayaa/features/notifications/usecases/get_unread_count.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockWallet extends Mock implements EmployeeWalletRepository {}

class _MockAuth extends Mock implements AuthRepository {}

class _MockHome extends Mock implements HomeRepository {}

class _MockGetUnreadCount extends Mock implements GetUnreadCount {}

class _MockInstantPrices extends MockCubit<InstantPricesState> implements InstantPricesCubit {}

class _MockTickets extends MockCubit<InternalTicketsHomeState>
    implements InternalTicketsHomeCubit {}

/// The whole home screen, driven the way a person drives it: through a real router, with only
/// the network faked.
///
/// **The behaviour is the home screen's from before the redesign** (owner's call, 2026-12-17):
/// the numbers are read on a pull and nowhere else, and a failed pull keeps them without a word.
/// «حالات الطلبات» opens as the grid, and how the employee leaves it is saved on the phone
/// (owner's call, 2026-12-18).
///
/// Arrange - Act - Assert throughout.
void main() {
  const groups = [
    StatusGroup(key: 'review', label: 'المراجعة والحجز'),
    StatusGroup(key: 'production', label: 'التصميم والإنتاج'),
    StatusGroup(key: 'delivery', label: 'التسليم والتوصيل'),
    StatusGroup(key: 'closing', label: 'الإغلاق والتسوية'),
  ];

  HomeSummary summaryWith({int total = 1234, int printing = 10}) => HomeSummary(
    totalOrders: total,
    customersCount: 40,
    dailyOrders: 3,
    monthlyOrders: 30,
    statusGroups: groups,
    statuses: [
      const OrderStatusCount(status: 'new', label: 'جديدة', count: 5, group: 'review'),
      OrderStatusCount(
        status: 'printing',
        label: 'قيد الطباعة',
        count: printing,
        group: 'production',
      ),
      const OrderStatusCount(
        status: 'returned_carrier',
        label: 'راجع لدى شركة التوصيل',
        count: 2,
        group: 'delivery',
      ),
      const OrderStatusCount(status: 'settled', label: 'تم التسوية', count: 9, group: 'closing'),
    ],
    payments: const [
      OrderStatusCount(status: 'paid', label: 'مدفوعة بالكامل', count: 7),
      OrderStatusCount(status: 'partially_paid', label: 'مدفوعة جزئياً', count: 2),
      OrderStatusCount(status: 'unpaid', label: 'غير مدفوعة', count: 4),
    ],
    readyMessage: const ReadyMessageQueue(count: 2, label: 'بانتظار رسالة الجاهزية'),
    instant: const InstantBoard(
      canCreate: true,
      branches: [BranchRef(id: 1, name: 'مكتب قرجي')],
      statuses: [
        OrderStatusCount(status: 'new', label: 'جديدة', count: 1),
        OrderStatusCount(status: 'delivered', label: 'تم الاستلام', count: 2),
        OrderStatusCount(status: 'cancelled', label: 'إلغاء تام', count: 0),
        OrderStatusCount(status: 'settled', label: 'تم التسوية', count: 5),
      ],
    ),
  );

  const shopStaff = ['orders.view', 'orders.manage', 'customers.manage', 'instant_orders.create'];

  late _MockHome home;
  late GoRouter router;
  late ValueNotifier<ThemeMode> theme;

  /// Opens the app on the home tab, with a second tab and a pushed list behind it.
  Future<void> openHome(
    WidgetTester tester, {
    List<String> permissions = shopStaff,
    Size phone = const Size(402, 874),
    double textScale = 1,
    HomeSummary? summary,
    Map<String, Object> saved = const {},
  }) async {
    tester.view
      ..physicalSize = phone * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final user = AuthUser(id: 1, name: 'سارة علي', phone: '0911234567', permissions: permissions);
    final wallet = _MockWallet();
    final auth = _MockAuth();
    home = _MockHome();
    when(wallet.myWallet).thenAnswer((_) async => const Right(EmployeeWallet(balance: '0')));
    when(auth.currentUser).thenAnswer((_) async => Right(user));
    when(home.summary).thenAnswer((_) async => Right(summary ?? summaryWith()));

    final tickets = _MockTickets();
    whenListen(
      tickets,
      const Stream<InternalTicketsHomeState>.empty(),
      initialState: const InternalTicketsHomeState.loaded(
        home: InternalTicketsHome(awaitingMyReply: 0, totalOpen: 0, unreadTickets: 0),
      ),
    );
    when(tickets.load).thenAnswer((_) async {});

    // «البيع الفوري»'s prices: loaded, nothing to confirm.
    final prices = _MockInstantPrices();
    whenListen(
      prices,
      const Stream<InstantPricesState>.empty(),
      initialState: const InstantPricesState.loaded(board: InstantPriceBoard()),
    );
    when(prices.load).thenAnswer((_) async {});
    when(prices.refresh).thenAnswer((_) async {});

    final unread = _MockGetUnreadCount();
    when(unread.call).thenAnswer((_) async => const Right(UnreadCount(count: 0)));

    SharedPreferences.setMockInitialValues(saved);
    final prefs = await SharedPreferences.getInstance();

    sl
      ..registerSingleton<SharedPreferences>(prefs)
      ..registerSingleton<Session>(Session()..adopt(user))
      ..registerFactory<HomeCubit>(
        () => HomeCubit(
          getCurrentUser: GetCurrentUser(auth),
          getHomeSummary: GetHomeSummary(home),
          changeMyPhoto: ChangeMyPhoto(auth),
        ),
      )
      ..registerFactory<InternalTicketsHomeCubit>(() => tickets)
      ..registerFactory<InstantPricesCubit>(() => prices)
      ..registerFactory<BalanceVisibilityCubit>(
        () => BalanceVisibilityCubit(repository: BalanceVisibilityRepositoryImpl(prefs, () => 1)),
      )
      ..registerFactory<MyWalletCubit>(() => MyWalletCubit(getWallet: GetMyWallet(wallet)));
    addTearDown(sl.reset);

    router = GoRouter(
      initialLocation: Routes.home,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => Scaffold(body: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Routes.home,
                  builder: (context, state) => BlocProvider(
                    create: (_) => UnreadBadgeCubit(unread),
                    child: const HomePage(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Routes.orders,
                  builder: (context, state) => const Center(child: Text('تبويب الطلبات')),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: Routes.ordersFiltered,
          builder: (context, state) => const Scaffold(body: Center(child: Text('قائمة مفلترة'))),
        ),
      ],
    );
    addTearDown(router.dispose);

    theme = ValueNotifier(ThemeMode.light);
    addTearDown(theme.dispose);

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: phone, textScaler: TextScaler.linear(textScale)),
        child: ScreenUtilInit(
          designSize: const Size(430, 932),
          minTextAdapt: true,
          builder: (context, _) => ValueListenableBuilder(
            valueListenable: theme,
            builder: (context, mode, _) => MaterialApp.router(
              routerConfig: router,
              themeMode: mode,
              theme: ThemeData(brightness: Brightness.light),
              darkTheme: ThemeData(brightness: Brightness.dark),
              locale: const Locale('ar'),
              supportedLocales: const [Locale('ar')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
            ),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Finder text(String value) => find.text(value, skipOffstage: false);

  /// The home list's own scrollable, not a board's grid.
  Finder homeList() =>
      find.descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable)).first;

  /// Scrolls the home list until [finder] is built and on screen: built is not enough, since
  /// the list builds a little past its edge.
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 300, scrollable: homeList());
    await tester.ensureVisible(finder.first);
    await settle(tester);
  }

  /// Back to the top, then a pull.
  Future<void> pull(WidgetTester tester) async {
    await tester.drag(homeList(), const Offset(0, 5000));
    await settle(tester);
    await tester.fling(find.byType(ListView).first, const Offset(0, 500), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
  }

  /// Switches «حالات الطلبات» to its sections and opens «التسليم والتوصيل» by its header.
  Future<void> openDelivery(WidgetTester tester) async {
    final grouped = find.bySemanticsLabel('عرض الحالات مجمّعة حسب الأقسام');
    await scrollTo(tester, grouped);
    await tester.tap(grouped);
    await settle(tester);
    await scrollTo(tester, find.text('التسليم والتوصيل'));
    await tester.tap(find.text('التسليم والتوصيل'));
    await settle(tester);
  }

  /// Grouped, with «التسليم والتوصيل» open: its one status a card, the other three sections still
  /// folded.
  void expectDeliveryOpen() {
    expect(text('التسليم والتوصيل'), findsOneWidget);
    expect(find.byType(StatusDetailCard, skipOffstage: false), findsOneWidget);
    expect(find.byType(StatusCompactCell, skipOffstage: false), findsNWidgets(3));
  }

  group('refresh: a pull, and nothing else', () {
    testWidgets('a pull updates the counts and keeps the open section', (tester) async {
      // Arrange
      await openHome(tester);
      await openDelivery(tester);
      when(home.summary).thenAnswer((_) async => Right(summaryWith(printing: 77)));

      // Act
      await pull(tester);

      // Assert
      await scrollTo(tester, find.text('77'));
      expect(find.text('77'), findsOneWidget);
      expectDeliveryOpen();
    });

    testWidgets('a failed pull keeps the numbers and the folds, and shows no error', (
      tester,
    ) async {
      // Arrange
      await openHome(tester);
      await openDelivery(tester);
      when(
        home.summary,
      ).thenAnswer((_) async => const Left(Failure.network(message: 'تعذّر الاتصال بالإنترنت')));

      // Act
      await pull(tester);

      // Assert — the last good screen, as it was, with no message over it.
      expect(text('1,234'), findsOneWidget);
      expect(text('تعذّر الاتصال بالإنترنت'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expectDeliveryOpen();
    });

    testWidgets('back from a list it opened: the same numbers, folds and tab, nothing fetched', (
      tester,
    ) async {
      // Arrange
      await openHome(tester);
      await openDelivery(tester);
      clearInteractions(home);

      // Act
      unawaited(router.push(Routes.ordersFiltered));
      await settle(tester);
      expect(find.text('قائمة مفلترة'), findsOneWidget);
      router.pop();
      await settle(tester);

      // Assert
      verifyNever(home.summary);
      expectDeliveryOpen();
      await tester.drag(homeList(), const Offset(0, 5000));
      await settle(tester);
      expect(text('1,234'), findsOneWidget);
    });

    testWidgets('back from the orders tab: the folds stay and nothing is fetched', (tester) async {
      // Arrange
      await openHome(tester);
      await openDelivery(tester);
      clearInteractions(home);

      // Act
      router.go(Routes.orders);
      await settle(tester);
      router.go(Routes.home);
      await settle(tester);

      // Assert
      verifyNever(home.summary);
      expectDeliveryOpen();
    });
  });

  testWidgets('switching the theme keeps every fold and fetches nothing', (tester) async {
    // Arrange
    await openHome(tester);
    await openDelivery(tester);
    clearInteractions(home);

    // Act
    theme.value = ThemeMode.dark;
    await settle(tester);

    // Assert
    expectDeliveryOpen();
    verifyNever(home.summary);
  });

  testWidgets('a small phone at twice the text size cuts nothing and overflows nothing', (
    tester,
  ) async {
    // Arrange & Act — an iPhone SE, the largest text a person is likely to set.
    await openHome(tester, phone: const Size(320, 568), textScale: 2);
    await tester.drag(homeList(), const Offset(0, 20000));
    await settle(tester);

    // Scroll the whole page through, so every board is laid out at least once, and read each
    // card label while it is built: the list is lazy and drops what scrolled away.
    const labels = ['مدفوعة بالكامل', 'مدفوعة جزئياً', 'غير مدفوعة', 'راجع لدى شركة التوصيل'];
    final lineCounts = <String, int>{};
    final list = find.byType(Scrollable).first;
    for (var i = 0; i < 40; i++) {
      for (final words in labels) {
        final found = text(words);
        if (found.evaluate().isEmpty) continue;
        final paragraph = tester.renderObject<RenderParagraph>(found.first);
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: words.length),
        );
        lineCounts[words] = {for (final box in boxes) box.top.round()}.length;
      }
      await tester.drag(list, const Offset(0, -300));
      await tester.pump();
    }

    // Assert — no overflow was reported anywhere on the way down.
    expect(tester.takeException(), isNull);

    // And no label is broken inside a word: none runs to more lines than it has words. Before,
    // «مدفوعة بالكامل» came out as four lines, «مدفو» «عة» «بالكام» «ل».
    expect(lineCounts.keys, unorderedEquals(labels));
    for (final words in labels) {
      expect(lineCounts[words], lessThanOrEqualTo(words.split(' ').length), reason: words);
    }
  });

  group('«حالات الطلبات» on this phone', () {
    testWidgets('opens as the grid when nothing is saved', (tester) async {
      // Arrange & Act
      await openHome(tester);
      await scrollTo(tester, find.text('راجع لدى شركة التوصيل'));

      // Assert
      expect(find.byType(StatusDetailCard, skipOffstage: false), findsNWidgets(4));
      expect(text('التسليم والتوصيل'), findsNothing);
    });

    testWidgets('opens as the employee left it, after the app was closed', (tester) async {
      // Arrange — what an earlier run saved for this employee.
      final saved = <String, Object>{
        StatusBoardLayoutStore.keyFor(1):
            '{"mode":"grouped","tab":"booking","expanded":{"booking":["delivery"],"instant":[]}}',
      };

      // Act
      await openHome(tester, saved: saved);
      await scrollTo(tester, find.text('التسليم والتوصيل'));

      // Assert
      expectDeliveryOpen();
    });

    testWidgets('an open section is saved as it is opened', (tester) async {
      // Arrange
      await openHome(tester);

      // Act
      await openDelivery(tester);

      // Assert
      final layout = sl<SharedPreferences>().getString(StatusBoardLayoutStore.keyFor(1));
      expect(layout, contains('"mode":"grouped"'));
      expect(layout, contains('"booking":["delivery"]'));
    });
  });

  testWidgets('RTL: «عميل جديد» on the right, «طلبات الحجز» on the right', (tester) async {
    // Arrange & Act
    await openHome(tester);

    // Assert
    expect(
      tester.getCenter(text('عميل جديد')).dx,
      greaterThan(tester.getCenter(text('طلبية جديدة')).dx),
    );
    await scrollTo(tester, find.text('طلبات الحجز'));
    expect(
      tester.getCenter(find.text('طلبات الحجز')).dx,
      greaterThan(tester.getCenter(find.text('الطلبات الفورية').last).dx),
    );
  });

  group('the search, as before the redesign', () {
    testWidgets('comes with the instant board', (tester) async {
      // Arrange & Act
      await openHome(tester);

      // Assert
      expect(text('البحث عن طلب: الكود أو الهاتف'), findsOneWidget);
    });

    testWidgets('is absent without the instant board, whoever reads orders', (tester) async {
      // Arrange & Act — the server sends no instant board without its grant.
      await openHome(
        tester,
        permissions: ['orders.view'],
        summary: summaryWith().copyWith(instant: null),
      );

      // Assert
      expect(text('البحث عن طلب: الكود أو الهاتف'), findsNothing);
    });
  });

  testWidgets('whoever runs the workshop gets the prices alone and «طلب فوري» under them', (
    tester,
  ) async {
    // Arrange & Act
    await openHome(tester);

    // Assert — the instant counters stay in the board's «الطلبات الفورية» tab.
    final section = tester.widget<InstantSaleSection>(
      find.byType(InstantSaleSection, skipOffstage: false),
    );
    expect(section.pricesOnly, isTrue);
    expect(text('طلب فوري'), findsOneWidget);
    expect(text('إنشاء طلب فوري'), findsNothing);
  });

  testWidgets('without «عرض الطلبيات» every number is drawn and none opens a list', (tester) async {
    // Arrange — «موظف متابعة»: home, without the orders list behind its numbers.
    await openHome(
      tester,
      permissions: const [],
      summary: summaryWith().copyWith(instant: null, readyMessage: null),
    );

    // Act
    for (final label in ['الطلبات اليومية', 'غير مدفوعة', 'جديدة']) {
      await scrollTo(tester, find.text(label));
      await tester.tap(find.text(label));
      await settle(tester);
    }

    // Assert — still home, with every figure in place.
    expect(find.text('قائمة مفلترة'), findsNothing);
    await tester.drag(homeList(), const Offset(0, 5000));
    await settle(tester);
    expect(text('1,234'), findsOneWidget);
  });

  testWidgets('with «عرض الطلبيات» the same numbers open their lists', (tester) async {
    // Arrange — no instant board, as the server sends this reader.
    await openHome(
      tester,
      permissions: ['orders.view'],
      summary: summaryWith().copyWith(instant: null),
    );

    // Act
    await scrollTo(tester, find.text('غير مدفوعة'));
    await tester.tap(find.text('غير مدفوعة'));
    await settle(tester);

    // Assert
    expect(find.text('قائمة مفلترة'), findsOneWidget);
  });
}

/// Pumps until the screen settles, without waiting on an animation that never ends.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
