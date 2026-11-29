import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_workers_cubit.dart';
import 'package:dayaa/features/followups/presentation/views/followup_workers_page.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// «موظفو المتابعة» — who gets a daily list, with today's load, and how to add somebody.
///
/// Arrange - Act - Assert throughout.
class _MockRepository extends Mock implements FollowupRepository {}

void main() {
  late _MockRepository repository;

  Future<void> register(List<FollowupWorker> workers) async {
    await sl.reset();
    repository = _MockRepository();
    when(
      () => repository.workers(),
    ).thenAnswer((_) async => Right<Failure, List<FollowupWorker>>(workers));
    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          const AuthUser(
            id: 1,
            name: 'المدير',
            phone: '0911234567',
            permissions: [
              'customer_followups.manage',
              'roles.manage',
              'users.view',
            ],
          ),
        ),
      )
      ..registerFactory<FollowupWorkersCubit>(
        () => FollowupWorkersCubit(repository: repository),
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
      home: FollowupWorkersPage(),
    ),
  );

  tearDown(sl.reset);

  testWidgets('each follow-up employee is listed with today’s load', (
    tester,
  ) async {
    // Arrange
    await register(const [
      FollowupWorker(
        id: 4,
        name: 'هدى',
        openFollowups: 6,
        lateFollowups: 2,
        doneToday: 3,
      ),
      FollowupWorker(id: 5, name: 'ريم', openFollowups: 5),
    ]);

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('هدى'), findsOneWidget);
    expect(find.text('المتبقي اليوم: 6 · المنجز اليوم: 3'), findsOneWidget);
    expect(find.text('متأخرة 2'), findsOneWidget);
    expect(find.text('ريم'), findsOneWidget);
  });

  testWidgets(
    'with nobody yet it says so, and «إضافة موظف» explains the role',
    (tester) async {
      // Arrange
      await register(const []);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('إضافة موظف'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.textContaining('لا يوجد موظفو متابعة بعد'), findsOneWidget);
      expect(find.text('إضافة موظف للمتابعة'), findsOneWidget);
      expect(find.text('الأدوار'), findsOneWidget);
      expect(find.text('الموظفون'), findsOneWidget);
    },
  );
}
