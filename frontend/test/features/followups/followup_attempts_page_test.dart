import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_attempts_cubit.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_board_cubit.dart';
import 'package:dayaa/features/followups/presentation/views/followup_attempts_page.dart';
import 'package:dayaa/features/followups/presentation/views/followup_board_page.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

/// «لوحة المتابعة» → the attempts behind a number.
///
/// What is pinned here: an outcome row on «الكل» opens that answer's attempts for every
/// employee; «منجزة» on an employee's card opens the attempts that closed her tasks; and each line
/// names its customer, employee, answer, note and linked order.
///
/// Arrange - Act - Assert throughout.
class _MockRepository extends Mock implements FollowupRepository {}

const _figures = <String, dynamic>{
  'due': 3,
  'done': 2,
  'open': 1,
  'late': 0,
  'attempts': 3,
  'contacts': 2,
  'customers_contacted': 2,
  'outcomes': [
    {'key': 'no_answer', 'label': 'لم يرد', 'count': 1},
    {'key': 'interested', 'label': 'مهتم', 'count': 1},
    {'key': 'complaint', 'label': 'لديه شكوى', 'count': 1},
    {'key': 'not_interested', 'label': 'غير مهتم', 'count': 0},
  ],
  'orders': {
    'direct': {'count': 0, 'value': '0.00'},
    'after_contact': {'count': 0, 'value': '0.00'},
  },
};

final _board = FollowupBoard.fromJson(const {
  'from': '2026-11-01',
  'to': '2026-11-28',
  'order_window_days': 14,
  'totals': _figures,
  'employees': [
    {
      ..._figures,
      'user': {'id': 5, 'name': 'ريم'},
    },
  ],
  'orders': <Object>[],
});

final _complaint = FollowupAttempt.fromJson(const {
  'id': 31,
  'followup_id': 12,
  'reason': {'key': 'lapsed', 'label': 'عميل منقطع'},
  'outcome': {'key': 'complaint', 'label': 'لديه شكوى'},
  'note': 'الطباعة باهتة',
  'callback_on': null,
  'order': {'id': 1338, 'code': '1338'},
  'customer': {'id': 712, 'code': 'C-712', 'name': 'أحمد'},
  'contacted_at': '2026-11-27T09:00:00+00:00',
  'user': {'id': 5, 'name': 'ريم'},
});

void main() {
  late _MockRepository repository;

  setUpAll(() {
    registerFallbackValue(
      FollowupAttemptsFilter(
        from: DateTime(2026),
        to: DateTime(2026),
        title: '',
      ),
    );
  });

  Future<void> register() async {
    await sl.reset();
    repository = _MockRepository();
    when(
      () => repository.board(
        from: any(named: 'from'),
        to: any(named: 'to'),
        userId: any(named: 'userId'),
      ),
    ).thenAnswer((_) async => Right<Failure, FollowupBoard>(_board));
    when(
      () => repository.boardAttempts(any(), page: any(named: 'page')),
    ).thenAnswer(
      (_) async => Right<Failure, Paginated<FollowupAttempt>>(
        Paginated(
          items: [_complaint],
          meta: const PageMeta(
            currentPage: 1,
            perPage: 20,
            lastPage: 1,
            total: 1,
          ),
        ),
      ),
    );
    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          const AuthUser(
            id: 1,
            name: 'المدير',
            phone: '0911234567',
            permissions: ['customer_followups.view_all', 'orders.view'],
          ),
        ),
      )
      ..registerFactory<FollowupBoardCubit>(
        () => FollowupBoardCubit(
          repository: repository,
          now: DateTime(2026, 11, 28),
        ),
      )
      ..registerFactoryParam<
        FollowupAttemptsCubit,
        FollowupAttemptsFilter,
        void
      >(
        (filter, _) =>
            FollowupAttemptsCubit(repository: repository, filter: filter),
      );
  }

  Widget host() => ScreenUtilInit(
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
          GoRoute(path: '/', builder: (_, _) => const FollowupBoardPage()),
          GoRoute(
            path: Routes.followupBoardAttempts,
            builder: (context, state) => FollowupAttemptsPage(
              filter: state.payload! as FollowupAttemptsFilter,
            ),
          ),
        ],
      ),
    ),
  );

  FollowupAttemptsFilter askedFor() =>
      verify(
            () => repository.boardAttempts(
              captureAny(),
              page: any(named: 'page'),
            ),
          ).captured.single
          as FollowupAttemptsFilter;

  tearDown(sl.reset);

  testWidgets(
    'an outcome row opens that answer’s attempts for every employee',
    (tester) async {
      // Arrange
      tester.view.physicalSize = const Size(1080, 4000);
      addTearDown(tester.view.reset);
      await register();
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('لديه شكوى').first);
      await tester.pumpAndSettle();

      // Assert
      final filter = askedFor();
      expect(filter.outcome, 'complaint');
      expect(filter.scope, FollowupAttemptScope.attempts);
      expect(filter.userId, isNull);
      expect(filter.from, DateTime(2026, 11));
      expect(filter.to, DateTime(2026, 11, 28));
      expect(find.textContaining('كل الموظفين'), findsOneWidget);
      expect(find.text('أحمد'), findsOneWidget);
      expect(find.textContaining('ريم'), findsOneWidget);
      expect(find.text('الطباعة باهتة'), findsOneWidget);
      expect(find.text('الطلبية 1338'), findsOneWidget);
      expect(find.textContaining('عميل منقطع'), findsOneWidget);
    },
  );

  testWidgets('«منجزة» on an employee’s card opens the attempts that closed '
      'her tasks', (tester) async {
    // Arrange
    tester.view.physicalSize = const Size(1080, 4000);
    addTearDown(tester.view.reset);
    await register();
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Act — the second «منجزة» is Reem's card; the first is «الكل».
    await tester.tap(find.text('منجزة').at(1));
    await tester.pumpAndSettle();

    // Assert
    final filter = askedFor();
    expect(filter.scope, FollowupAttemptScope.done);
    expect(filter.userId, 5);
    expect(filter.outcome, isNull);
    expect(find.text('المنجزة'), findsOneWidget);
    expect(find.textContaining('ريم ·'), findsWidgets);
  });
}
