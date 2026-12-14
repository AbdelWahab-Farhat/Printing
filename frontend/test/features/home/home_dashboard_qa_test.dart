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
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/repositories/employee_wallet_repository.dart';
import 'package:dayaa/features/employee_wallet/usecases/employee_wallet_usecases.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/viewmodel/home_cubit.dart';
import 'package:dayaa/features/home/presentation/viewmodel/home_layout.dart';
import 'package:dayaa/features/home/presentation/views/home_page.dart';
import 'package:dayaa/features/home/repositories/home_repository.dart';
import 'package:dayaa/features/home/usecases/get_home_summary.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/presentation/viewmodel/instant_prices_cubit.dart';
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
/// the network faked. Each test names the acceptance rows of dashboard.md §11 it covers.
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

    sl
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
      ..registerFactory<MyWalletCubit>(() => MyWalletCubit(getWallet: GetMyWallet(wallet)))
      ..registerLazySingleton<HomeLayout>(
        () => HomeLayout(sl<Session>()),
        dispose: (layout) => layout.dispose(),
      );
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

  HomeLayout layout() => sl<HomeLayout>();

  Future<void> pull(WidgetTester tester) async {
    await tester.fling(find.byType(ListView).first, const Offset(0, 500), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Finder text(String value) => find.text(value, skipOffstage: false);

  /// Scrolls the home list (not a board's own grid) until [finder] is built and on screen.
  Future<void> scrollTo(WidgetTester tester, Finder finder) => tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find
        .descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable))
        .first,
  );

  group('refresh (§10)', () {
    testWidgets('a failed refresh keeps the numbers and the folds, says so, and retries (QA28)', (
      tester,
    ) async {
      // Arrange — a section opened and the instant card folded, then the network drops.
      await openHome(tester);
      layout().toggleGroup(StatusBoardTab.booking, 'production');
      await tester.pump();
      when(
        home.summary,
      ).thenAnswer((_) async => const Left(Failure.network(message: 'تعذّر الاتصال بالإنترنت')));

      // Act
      await pull(tester);

      // Assert — the old figure is still there, nothing was zeroed or refolded.
      expect(text('تعذّر تحديث الأرقام، المعروض هو آخر تحديث'), findsOneWidget);
      expect(text('تعذّر الاتصال بالإنترنت'), findsOneWidget);
      expect(text('1,234'), findsOneWidget);
      expect(layout().isExpanded(StatusBoardTab.booking, 'production'), isTrue);

      // Act — the network is back; the reader taps «إعادة المحاولة».
      when(home.summary).thenAnswer((_) async => Right(summaryWith(total: 1300)));
      await tester.tap(find.text('إعادة المحاولة'));
      await settle(tester);

      // Assert
      expect(text('تعذّر تحديث الأرقام، المعروض هو آخر تحديث'), findsNothing);
      expect(text('1,300'), findsOneWidget);
      expect(layout().isExpanded(StatusBoardTab.booking, 'production'), isTrue);
    });

    testWidgets('a refresh updates the counts and keeps both folds (QA04)', (tester) async {
      // Arrange
      await openHome(tester);
      layout().toggleGroup(StatusBoardTab.booking, 'production');
      await tester.pump();
      when(home.summary).thenAnswer((_) async => Right(summaryWith(printing: 77)));

      // Act
      await pull(tester);

      // Assert
      await scrollTo(tester, find.text('77'));
      expect(find.text('77'), findsOneWidget);
      expect(layout().isExpanded(StatusBoardTab.booking, 'production'), isTrue);
    });

    testWidgets('a pull shows only the pull spinner, a refresh nobody pulled shows the slim bar', (
      tester,
    ) async {
      // Arrange — answers held back so the refresh stays in flight.
      await openHome(tester);
      final held = Completer<Either<Failure, HomeSummary>>();
      when(home.summary).thenAnswer((_) => held.future);

      // Act — a pull.
      await tester.fling(find.byType(ListView).first, const Offset(0, 500), 1000);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Assert — one indicator, not two.
      expect(find.byType(LinearProgressIndicator), findsNothing);

      held.complete(Right(summaryWith()));
      await settle(tester);

      // Act — the way back from a list, which nobody pulled for.
      final again = Completer<Either<Failure, HomeSummary>>();
      when(home.summary).thenAnswer((_) => again.future);
      unawaited(router.push(Routes.ordersFiltered));
      await settle(tester);
      router.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Assert — the slim bar, and the old numbers still readable under it.
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(text('1,234'), findsOneWidget);

      again.complete(Right(summaryWith()));
      await settle(tester);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });
  });

  group('coming back to home (QA05, QA43, QA44)', () {
    testWidgets('back from a list it opened: new counts, same folds, mode and tab', (tester) async {
      // Arrange
      await openHome(tester);
      layout()
        ..selectTab(StatusBoardTab.instant)
        ..selectMode(StatusBoardMode.grid);
      await tester.pump();
      final before = (tab: layout().tab, mode: layout().mode);

      // Act — an order changes status on the list's screen, then the reader goes back.
      unawaited(router.push(Routes.ordersFiltered));
      await settle(tester);
      expect(find.text('قائمة مفلترة'), findsOneWidget);
      when(home.summary).thenAnswer((_) async => Right(summaryWith(total: 1235)));
      router.pop();
      await settle(tester);

      // Assert
      expect(text('1,235'), findsOneWidget);
      expect((tab: layout().tab, mode: layout().mode), before);
    });

    testWidgets('back from the orders tab reads the numbers again without a skeleton', (
      tester,
    ) async {
      // Arrange
      await openHome(tester);
      clearInteractions(home);

      // Act
      router.go(Routes.orders);
      await settle(tester);
      final held = Completer<Either<Failure, HomeSummary>>();
      when(home.summary).thenAnswer((_) => held.future);
      router.go(Routes.home);
      await settle(tester);

      // Assert — the old figure stays on screen while the new one is fetched.
      expect(text('1,234'), findsOneWidget);
      held.complete(Right(summaryWith(total: 1500)));
      await settle(tester);
      expect(text('1,500'), findsOneWidget);
      verify(home.summary).called(1);
    });

    testWidgets('a route change that does not bring home back fetches nothing', (tester) async {
      // Arrange
      await openHome(tester);
      clearInteractions(home);

      // Act — a list over a list: home is never in front between them.
      unawaited(router.push(Routes.ordersFiltered));
      await settle(tester);
      unawaited(router.push(Routes.ordersFiltered));
      await settle(tester);

      // Assert
      verifyNever(home.summary);
    });
  });

  testWidgets('switching the theme keeps every fold and fetches nothing (QA17)', (tester) async {
    // Arrange
    await openHome(tester);
    layout().toggleGroup(StatusBoardTab.booking, 'delivery');
    await tester.pump();
    clearInteractions(home);

    // Act
    theme.value = ThemeMode.dark;
    await settle(tester);

    // Assert
    expect(layout().isExpanded(StatusBoardTab.booking, 'delivery'), isTrue);
    verifyNever(home.summary);
  });

  testWidgets('a small phone at twice the text size cuts nothing and overflows nothing (QA34)', (
    tester,
  ) async {
    // Arrange & Act — an iPhone SE, the largest text a person is likely to set.
    await openHome(tester, phone: const Size(320, 568), textScale: 2);
    layout().toggleGroup(StatusBoardTab.booking, 'delivery');
    await tester.pump();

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

  testWidgets('RTL: «عميل جديد» on the right, «طلبات الحجز» on the right (QA35)', (tester) async {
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

  group('the search (§2 item 4)', () {
    testWidgets('whoever reads orders has it, instant grant or not', (tester) async {
      // Arrange & Act
      await openHome(tester, permissions: ['orders.view']);

      // Assert
      expect(text('البحث عن طلب: الكود أو الهاتف'), findsOneWidget);
    });

    testWidgets('whoever may not read orders has none, since it opens the orders tab', (
      tester,
    ) async {
      // Arrange & Act — no instant board either, as the server sends it to such a reader.
      await openHome(
        tester,
        permissions: const [],
        summary: const HomeSummary(
          totalOrders: 0,
          customersCount: 0,
          dailyOrders: 0,
          monthlyOrders: 0,
        ),
      );

      // Assert
      expect(text('البحث عن طلب: الكود أو الهاتف'), findsNothing);
    });
  });
}

/// Pumps until the screen settles, without waiting on an animation that never ends.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
