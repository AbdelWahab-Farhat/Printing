import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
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
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_today_cubit.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_home_box.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/viewmodel/home_cubit.dart';
import 'package:dayaa/features/home/presentation/views/home_page.dart';
import 'package:dayaa/features/home/presentation/widgets/follow_up_alerts.dart';
import 'package:dayaa/features/home/presentation/widgets/summary_tiles.dart';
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
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mocktail/mocktail.dart';

class _MockWallet extends Mock implements EmployeeWalletRepository {}

class _MockAuth extends Mock implements AuthRepository {}

class _MockHome extends Mock implements HomeRepository {}

class _MockGetUnreadCount extends Mock implements GetUnreadCount {}

class _MockInstantPrices extends MockCubit<InstantPricesState> implements InstantPricesCubit {}

class _MockTickets extends MockCubit<InternalTicketsHomeState>
    implements InternalTicketsHomeCubit {}

class _MockFollowups extends MockCubit<FollowupTodayState> implements FollowupTodayCubit {}

/// Where «متابعة العملاء» sits on the home screen: above «تحتاج إلى متابعة» for whoever reads
/// the shop boards, and under «البيع الفوري» for counter staff, who never get those boards.
///
/// Arrange - Act - Assert throughout.
void main() {
  const summary = HomeSummary(
    totalOrders: 10,
    customersCount: 4,
    dailyOrders: 1,
    monthlyOrders: 3,
    readyMessage: ReadyMessageQueue(count: 2, label: 'بانتظار رسالة الجاهزية'),
    instant: InstantBoard(canCreate: true),
  );

  Future<void> openHome(WidgetTester tester, {required List<String> permissions}) async {
    tester.view
      ..physicalSize = const Size(1290, 2796)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final user = AuthUser(id: 1, name: 'سارة علي', phone: '0911234567', permissions: permissions);
    final wallet = _MockWallet();
    final auth = _MockAuth();
    final home = _MockHome();
    when(wallet.myWallet).thenAnswer((_) async => const Right(EmployeeWallet(balance: '0')));
    when(auth.currentUser).thenAnswer((_) async => Right(user));
    when(home.summary).thenAnswer((_) async => const Right(summary));

    final tickets = _MockTickets();
    whenListen(
      tickets,
      const Stream<InternalTicketsHomeState>.empty(),
      initialState: const InternalTicketsHomeState.loaded(
        home: InternalTicketsHome(awaitingMyReply: 0, totalOpen: 0, unreadTickets: 0),
      ),
    );
    when(tickets.load).thenAnswer((_) async {});

    final followups = _MockFollowups();
    whenListen(
      followups,
      const Stream<FollowupTodayState>.empty(),
      initialState: const FollowupTodayLoaded(
        FollowupToday(date: '2026-12-14', tasks: [], lateCount: 0, doneToday: 2),
      ),
    );
    when(followups.load).thenAnswer((_) async {});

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

    SharedPreferences.setMockInitialValues({});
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
      ..registerFactory<FollowupTodayCubit>(() => followups)
      ..registerFactory<BalanceVisibilityCubit>(
        () => BalanceVisibilityCubit(repository: BalanceVisibilityRepositoryImpl(prefs, () => 1)),
      )
      ..registerFactory<MyWalletCubit>(() => MyWalletCubit(getWallet: GetMyWallet(wallet)));
    addTearDown(sl.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: BlocProvider(create: (_) => UnreadBadgeCubit(unread), child: const HomePage()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  double topOf(WidgetTester tester, Finder finder) => tester.getTopLeft(finder.first).dy;

  testWidgets('shop staff read it under the figures and right above «تحتاج إلى متابعة»', (
    tester,
  ) async {
    // Arrange & Act
    await openHome(
      tester,
      permissions: ['orders.view', 'orders.manage', 'customer_followups.work'],
    );

    // Assert
    final box = find.byType(FollowupHomeBox, skipOffstage: false);
    expect(box, findsOneWidget);
    expect(
      topOf(tester, box),
      greaterThan(topOf(tester, find.byType(SummaryTiles, skipOffstage: false))),
    );
    expect(
      topOf(tester, box),
      lessThan(topOf(tester, find.byType(FollowUpAlerts, skipOffstage: false))),
    );
  });

  testWidgets('counter staff, who get no shop boards, still read it under «البيع الفوري»', (
    tester,
  ) async {
    // Arrange & Act
    await openHome(tester, permissions: ['instant_orders.create', 'customer_followups.work']);

    // Assert
    final box = find.byType(FollowupHomeBox, skipOffstage: false);
    expect(box, findsOneWidget);
    expect(find.byType(FollowUpAlerts, skipOffstage: false), findsNothing);
    expect(
      topOf(tester, box),
      greaterThan(topOf(tester, find.byType(InstantSaleSection, skipOffstage: false))),
    );
  });

  testWidgets('without the follow-up grant there is no box at all', (tester) async {
    // Arrange & Act
    await openHome(tester, permissions: ['orders.view', 'orders.manage']);

    // Assert
    expect(find.byType(FollowupHomeBox, skipOffstage: false), findsNothing);
  });
}
