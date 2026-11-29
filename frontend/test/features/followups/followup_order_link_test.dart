import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_log_cubit.dart';
import 'package:dayaa/features/followups/presentation/views/customer_followup_log_page.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_done_card.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// «الطلبية 1338» on «سجل المتابعة» and on «المنجزة اليوم» opens that order — for somebody who
/// may see orders. Inside a real router, so the navigation is the app's and not described.
///
/// Arrange - Act - Assert throughout.
class _LogRepository extends Fake implements FollowupRepository {
  @override
  Future<Either<Failure, FollowupLog>> log(int customerId) async =>
      Right(FollowupLog.fromJson(_logJson));
}

/// One «تم إنشاء طلب» linked to order 1338 (id 42), as the server sends it.
const _attemptJson = <String, dynamic>{
  'id': 6,
  'reason': {'key': 'lapsed', 'label': 'عميل منقطع'},
  'outcome': {'key': 'order_created', 'label': 'تم إنشاء طلب'},
  'note': null,
  'callback_on': null,
  'contacted_at': '2026-11-29T18:23:00+00:00',
  'user': {'id': 18, 'name': 'هدى'},
  'order': {'id': 42, 'code': '1338'},
};

const _logJson = <String, dynamic>{
  'attempts': [_attemptJson],
  'open_task': null,
  'marketing_opt_out': false,
};

void main() {
  void signIn(List<String> permissions) => sl.registerSingleton<Session>(
    Session()..adopt(
      AuthUser(
        id: 18,
        name: 'هدى',
        phone: '0911234567',
        permissions: permissions,
      ),
    ),
  );

  setUp(() async {
    await sl.reset();
    sl.registerFactoryParam<FollowupLogCubit, int, void>(
      (customerId, _) =>
          FollowupLogCubit(repository: _LogRepository(), customerId: customerId),
    );
  });

  tearDown(sl.reset);

  Widget routed(Widget home) => ScreenUtilInit(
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
          GoRoute(path: '/', builder: (_, _) => home),
          GoRoute(
            path: '/orders/:id',
            builder: (_, state) =>
                Scaffold(body: Text('شاشة الطلبية ${state.pathParameters['id']}')),
          ),
          GoRoute(
            path: '/log',
            builder: (_, _) => const Scaffold(body: Text('سجل العميل')),
          ),
        ],
      ),
    ),
  );

  group('«سجل المتابعة»', () {
    testWidgets('the linked order number opens that order', (tester) async {
      // Arrange
      signIn(['customer_followups.work', 'orders.view']);
      await tester.pumpWidget(routed(const CustomerFollowupLogPage(customerId: 70)));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('الطلبية 1338'));
      await tester.pumpAndSettle();

      // Assert — by its id, not its number.
      expect(find.text('شاشة الطلبية 42'), findsOneWidget);
    });

    testWidgets('without «عرض الطلبيات» the number is shown and goes nowhere', (tester) async {
      // Arrange
      signIn(['customer_followups.work']);
      await tester.pumpWidget(routed(const CustomerFollowupLogPage(customerId: 70)));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('الطلبية 1338'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('شاشة الطلبية 42'), findsNothing);
      expect(find.text('الطلبية 1338'), findsOneWidget);
    });
  });

  group('«المنجزة اليوم»', () {
    final task = FollowupTask.fromJson({
      'id': 21,
      'reason': {'key': 'lapsed', 'label': 'عميل منقطع'},
      'due_on': '2026-11-29',
      'customer': {'id': 70, 'name': 'سارة', 'social_links': <Object>[]},
      'outcome': {'key': 'order_created', 'label': 'تم إنشاء طلب'},
      'closed_at': '2026-11-29T18:23:00+00:00',
      'last_attempt': _attemptJson,
    });

    Widget card() => Builder(
      builder: (context) => Scaffold(
        body: FollowupDoneCard(
          task: task,
          onOpen: () => context.push<void>('/log'),
        ),
      ),
    );

    testWidgets('the order number opens the order', (tester) async {
      // Arrange
      signIn(['customer_followups.work', 'orders.view']);
      await tester.pumpWidget(routed(card()));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('الطلبية 1338'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('شاشة الطلبية 42'), findsOneWidget);
      expect(find.text('سجل العميل'), findsNothing);
    });

    testWidgets('the rest of the card still opens the customer’s log', (tester) async {
      // Arrange
      signIn(['customer_followups.work', 'orders.view']);
      await tester.pumpWidget(routed(card()));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('سارة'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('سجل العميل'), findsOneWidget);
    });
  });
}
