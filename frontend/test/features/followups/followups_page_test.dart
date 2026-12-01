import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_today_cubit.dart';
import 'package:dayaa/features/followups/presentation/views/followups_page.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// «متابعة العملاء» — today's list and the outcome sheet.
///
/// What is pinned here: the list draws the server's tasks with their reason, lateness and ways to
/// reach the customer; «متابعة لاحقاً» cannot be saved without a day; an outcome is sent on the
/// task it was recorded from; and an empty day says so.
///
/// Arrange - Act - Assert throughout.
class _FakeRepository implements FollowupRepository {
  _FakeRepository(this.tasks);

  List<FollowupTask> tasks;

  /// What the «المنجزة اليوم» tab shows.
  List<FollowupTask> done = const [];

  ({
    int? taskId,
    FollowupOutcome outcome,
    String? note,
    DateTime? callbackOn,
    int? orderId,
  })?
  recorded;

  @override
  Future<Either<Failure, List<FollowupLinkableOrder>>> linkableOrders(
    int customerId,
  ) async => Right([
    FollowupLinkableOrder(
      id: 55,
      code: 'ORD-55',
      statusLabel: 'بدون عربون',
      grandTotal: '750.00',
      placedAt: DateTime(2026, 11, 27),
    ),
  ]);

  @override
  Future<Either<Failure, FollowupBoard>> board({
    required DateTime from,
    required DateTime to,
    int? userId,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, Paginated<FollowupAttempt>>> boardAttempts(
    FollowupAttemptsFilter filter, {
    required int page,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, void>> reassignOne({
    required int taskId,
    required int toUserId,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, FollowupToday>> today({int? assigneeId}) async =>
      Right(
        FollowupToday(
          date: '2026-11-28',
          tasks: tasks,
          lateCount: 1,
          doneToday: 2,
          done: done,
        ),
      );

  @override
  Future<Either<Failure, void>> record({
    required int customerId,
    required FollowupOutcome outcome,
    int? taskId,
    String? note,
    DateTime? callbackOn,
    int? orderId,
  }) async {
    recorded = (
      taskId: taskId,
      outcome: outcome,
      note: note,
      callbackOn: callbackOn,
      orderId: orderId,
    );
    tasks = const [];

    return const Right(null);
  }

  @override
  Future<Either<Failure, FollowupLog>> log(int customerId) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, bool>> setOptOut(
    int customerId, {
    required bool optOut,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, FollowupSettings>> settings() =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, FollowupSettings>> updateSettings(
    Map<String, Object> values,
  ) => throw UnimplementedError();

  @override
  Future<Either<Failure, List<FollowupWorker>>> workers() =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, int>> reassignAll({
    required int fromUserId,
    required int toUserId,
    List<int>? taskIds,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, List<FollowupTask>>> openTasksOf(int userId) =>
      throw UnimplementedError();
}

/// A task as the server sends it — the JSON, so the parsing is exercised too.
FollowupTask _task({
  required int id,
  required String name,
  String reason = 'lapsed',
  int daysLate = 0,
}) => FollowupTask.fromJson({
  'id': id,
  'reason': {
    'key': reason,
    'label': reason == 'lapsed' ? 'عميل منقطع' : 'موعد متفق عليه',
  },
  'status': {'key': 'open', 'label': 'مفتوحة'},
  'due_on': '2026-11-28',
  'agreed_on': null,
  'days_late': daysLate,
  'no_answer_count': 0,
  'customer': {
    'id': id * 10,
    'code': 'C-$id',
    'name': name,
    'phone': '0912345678',
    'marketing_opt_out': false,
    'social_links': [
      {'id': 1, 'url': 'https://facebook.com/shop$id'},
    ],
  },
  'order': null,
  'assignee': {'id': 1, 'name': 'هدى'},
  'last_order_at': '2026-09-10T08:00:00+00:00',
  'last_attempt': null,
  'message': 'أهلا وسهلا $name',
});

void main() {
  late _FakeRepository repository;

  Future<void> register(List<FollowupTask> tasks) async {
    await sl.reset();
    repository = _FakeRepository(tasks);
    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          const AuthUser(
            id: 1,
            name: 'هدى',
            phone: '0911234567',
            permissions: ['customer_followups.work'],
          ),
        ),
      )
      ..registerFactoryParam<FollowupTodayCubit, int?, void>(
        (assigneeId, _) =>
            FollowupTodayCubit(repository: repository, assigneeId: assigneeId),
      );
  }

  Widget host() => ScreenUtilInit(
    designSize: const Size(430, 932),
    builder: (context, _) => const MaterialApp(
      locale: Locale('ar'),
      supportedLocales: [Locale('ar')],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: FollowupsPage(),
    ),
  );

  tearDown(sl.reset);

  testWidgets(
    'the list draws each task with its reason, lateness and ways to reach them',
    (tester) async {
      // Arrange
      await register([
        _task(id: 1, name: 'أحمد', reason: 'callback', daysLate: 3),
        _task(id: 2, name: 'سارة'),
      ]);

      // Act
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Assert — the day's progress, then the late task under «متأخرة» and the lapsed one
      // under «عملاء منقطعون», each with its reason and the ways to reach them
      expect(find.text('2 من 4 منجزة'), findsOneWidget);
      expect(find.text('2 منجزة'), findsOneWidget);
      expect(find.text('1 متأخرة'), findsOneWidget);
      expect(find.text('متأخرة'), findsOneWidget);
      expect(find.text('عملاء منقطعون'), findsOneWidget);
      expect(find.text('أحمد'), findsOneWidget);
      expect(find.textContaining('موعد متفق عليه · '), findsOneWidget);
      expect(find.text('متأخرة 3 أيام'), findsOneWidget);
      expect(find.text('عميل منقطع'), findsOneWidget);
      expect(find.byTooltip('اتصال'), findsNWidgets(2));
      expect(find.byTooltip('واتساب'), findsNWidgets(2));
      expect(find.byTooltip('فيسبوك'), findsNWidgets(2));
      expect(find.byTooltip('نسخ الرسالة'), findsNWidgets(2));
    },
  );

  testWidgets('«متابعة لاحقاً» needs a day before it is sent', (tester) async {
    // Arrange
    await register([_task(id: 1, name: 'أحمد')]);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسجيل النتيجة'));
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('متابعة لاحقاً'));
    await tester.pump();
    await tester.tap(find.text('حفظ النتيجة'));
    await tester.pump();

    // Assert
    expect(find.text('حدّد موعد المتابعة'), findsOneWidget);
    expect(repository.recorded, isNull);
  });

  testWidgets('«غداً» sets tomorrow as the day «متابعة لاحقاً» comes back', (
    tester,
  ) async {
    // Arrange
    await register([_task(id: 1, name: 'أحمد')]);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسجيل النتيجة'));
    await tester.pumpAndSettle();
    final now = DateTime.now();

    // Act
    await tester.tap(find.text('متابعة لاحقاً'));
    await tester.pump();
    await tester.tap(find.text('غداً'));
    await tester.pump();
    await tester.tap(find.text('حفظ النتيجة'));
    await tester.pumpAndSettle();

    // Assert
    expect(repository.recorded?.outcome, FollowupOutcome.followUpLater);
    expect(
      repository.recorded?.callbackOn,
      DateTime(now.year, now.month, now.day + 1),
    );

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'an outcome is sent on the task it was recorded from, with its note',
    (tester) async {
      // Arrange
      await register([_task(id: 7, name: 'أحمد')]);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await tester.tap(find.text('تسجيل النتيجة'));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('مهتم'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).last, 'يريد عرض سعر');
      await tester.tap(find.text('حفظ النتيجة'));
      await tester.pumpAndSettle();

      // Assert
      expect(repository.recorded?.taskId, 7);
      expect(repository.recorded?.outcome, FollowupOutcome.interested);
      expect(repository.recorded?.note, 'يريد عرض سعر');
      expect(repository.recorded?.callbackOn, isNull);
      expect(find.text('لا مهام متبقية اليوم'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    '«تم إنشاء طلب» lists the recent orders and sends the one picked',
    (tester) async {
      // Arrange
      await register([_task(id: 7, name: 'أحمد')]);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await tester.tap(find.text('تسجيل النتيجة'));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('تم إنشاء طلب'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ORD-55 — بدون عربون'));
      await tester.pump();
      await tester.tap(find.text('حفظ النتيجة'));
      await tester.pumpAndSettle();

      // Assert
      expect(repository.recorded?.outcome, FollowupOutcome.orderCreated);
      expect(repository.recorded?.orderId, 55);
      expect(repository.recorded?.taskId, 7);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    '«المنجزة اليوم» shows what was closed today, with its answer and note',
    (tester) async {
      // Arrange
      await register([_task(id: 1, name: 'أحمد')]);
      repository.done = [
        FollowupTask.fromJson({
          'id': 9,
          'reason': {'key': 'lapsed', 'label': 'عميل منقطع'},
          'due_on': '2026-11-28',
          'customer': {'id': 90, 'name': 'سارة', 'social_links': <Object>[]},
          'outcome': {'key': 'interested', 'label': 'مهتم'},
          'closed_at': '2026-11-28T08:30:00+00:00',
          'last_attempt': {
            'id': 3,
            'outcome': {'key': 'interested', 'label': 'مهتم'},
            'note': 'يريد عرض سعر',
            'contacted_at': '2026-11-28T08:30:00+00:00',
          },
          'message': '',
        }),
      ];
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('المنجزة اليوم (1)'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('المتبقية (1)'), findsOneWidget);
      expect(find.text('سارة'), findsOneWidget);
      expect(find.text('مهتم'), findsOneWidget);
      expect(find.text('يريد عرض سعر'), findsOneWidget);
    },
  );

  testWidgets('an empty day says so', (tester) async {
    // Arrange
    await register(const []);

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('لا مهام متبقية اليوم'), findsOneWidget);
  });

  test(
    'outcome rules match the server: a day with «متابعة لاحقاً», none against the customer',
    () {
      expect(FollowupOutcome.followUpLater.requiresCallback, isTrue);
      expect(FollowupOutcome.interested.allowsCallback, isTrue);
      expect(FollowupOutcome.noAnswer.allowsCallback, isFalse);
      expect(FollowupOutcome.notInterested.allowsCallback, isFalse);
      expect(FollowupOutcome.doNotContact.allowsCallback, isFalse);
      expect(FollowupOutcome.values.map((o) => o.wire), [
        'no_answer',
        'interested',
        'follow_up_later',
        'order_created',
        'complaint',
        'not_interested',
        'do_not_contact',
      ]);
    },
  );

  testWidgets(
    '«طلبية جديدة» records «تم إنشاء طلب» with the order, then opens the order',
    (tester) async {
      // Arrange — somebody who may take orders, and an order form that saves order 41. The
      // form's side (handing the order back and closing) is new_order_page_test's to prove.
      await register([_task(id: 7, name: 'أحمد')]);
      await sl.unregister<Session>();
      sl.registerSingleton<Session>(
        Session()..adopt(
          const AuthUser(
            id: 1,
            name: 'هدى',
            phone: '0911234567',
            permissions: ['customer_followups.work', 'orders.manage'],
          ),
        ),
      );
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const FollowupsPage()),
          GoRoute(
            path: '/customers/:id/orders/new',
            builder: (context, state) => Scaffold(
              body: TextButton(
                onPressed: () {
                  context.handBack(_order(id: 41, customerId: 70));
                  context.pop();
                },
                child: Text('حفظ طلبية ${state.pathParameters['id']}'),
              ),
            ),
          ),
          GoRoute(
            path: '/orders/:id',
            builder: (_, state) =>
                Scaffold(body: Text('الطلبية ${state.pathParameters['id']}')),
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

      // Act — «طلبية جديدة» waits behind «المزيد»
      await tester.tap(find.byTooltip('المزيد'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('طلبية جديدة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حفظ طلبية 70'));
      await tester.pumpAndSettle();

      // Assert
      expect(repository.recorded?.taskId, 7);
      expect(repository.recorded?.outcome, FollowupOutcome.orderCreated);
      expect(repository.recorded?.orderId, 41);
      expect(find.text('الطلبية 41'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );
}

/// The least an order needs to be one — only its id and customer matter here.
Order _order({required int id, required int customerId}) => Order(
  id: id,
  code: '$id',
  status: OrderStatus.taken,
  statusLabel: 'جديدة',
  isFinal: false,
  customerId: customerId,
  cityId: 1,
  designSource: 'none',
  cityName: 'طرابلس',
  fulfilmentTypeLabel: 'استلام مكتب',
  isOfficePickup: true,
  designSourceLabel: 'بدون تصميم',
  itemsTotal: '32.00',
  designFee: '0.00',
  deliveryPrice: '0.00',
  discount: '0.00',
  grandTotal: '32.00',
  paidAmount: '0.00',
  remainingAmount: '32.00',
);
