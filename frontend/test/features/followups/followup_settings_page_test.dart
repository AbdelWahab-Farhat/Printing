import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/widgets/app_dropdown.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_settings_cubit.dart';
import 'package:dayaa/features/followups/presentation/views/followup_settings_page.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// «إعدادات المتابعة» — the shortcut to the message texts, and «نقل المهام», where the employee the
/// tasks leave is never offered as the one they go to.
///
/// Arrange - Act - Assert throughout.
class _MockRepository extends Mock implements FollowupRepository {}

const _settings = FollowupSettings(
  dailyQuota: 5,
  lapsedDays: 60,
  deliveredAfterDays: 2,
  lapsedCooldownDays: 30,
  notInterestedCooldownDays: 90,
  deliveredCooldownDays: 3,
  noAnswerTries: 3,
  ownerDays: 90,
  offDays: [5],
);

FollowupTask _task(int id, String name) => FollowupTask.fromJson({
  'id': id,
  'reason': {'key': 'lapsed', 'label': 'عميل منقطع'},
  'due_on': '2026-11-28',
  'customer': {'id': id * 10, 'name': name, 'social_links': <Object>[]},
  'message': '',
});

void main() {
  late _MockRepository repository;

  Future<void> register(List<String> permissions) async {
    await sl.reset();
    repository = _MockRepository();
    when(() => repository.openTasksOf(any())).thenAnswer(
      (_) async => Right<Failure, List<FollowupTask>>([
        _task(71, 'أحمد'),
        _task(72, 'سارة'),
      ]),
    );
    when(
      () => repository.reassignAll(
        fromUserId: any(named: 'fromUserId'),
        toUserId: any(named: 'toUserId'),
        taskIds: any(named: 'taskIds'),
      ),
    ).thenAnswer((_) async => const Right<Failure, int>(1));
    when(repository.settings).thenAnswer(
      (_) async => const Right<Failure, FollowupSettings>(_settings),
    );
    when(repository.workers).thenAnswer(
      (_) async => const Right<Failure, List<FollowupWorker>>([
        FollowupWorker(id: 4, name: 'أشرف', openFollowups: 5),
        FollowupWorker(id: 5, name: 'هدى', openFollowups: 3),
      ]),
    );
    sl
      ..registerSingleton<Session>(
        Session()..adopt(
          AuthUser(
            id: 1,
            name: 'المدير',
            phone: '0911234567',
            permissions: permissions,
          ),
        ),
      )
      ..registerFactory<FollowupSettingsCubit>(
        () => FollowupSettingsCubit(repository: repository),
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
      home: FollowupSettingsPage(),
    ),
  );

  tearDown(sl.reset);

  testWidgets('«إلى» never offers the employee chosen in «من»', (tester) async {
    // Arrange
    await register(['customer_followups.manage']);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.textContaining('ثم حدّد المهام'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    final dropdowns = find.byType(AppDropdown<FollowupWorker>);
    final before = tester.widget<AppDropdown<FollowupWorker>>(dropdowns.last);

    // Act — «أشرف» chosen as «من»
    tester
        .widget<AppDropdown<FollowupWorker>>(dropdowns.first)
        .onChanged(before.items.firstWhere((w) => w.name == 'أشرف'));
    await tester.pumpAndSettle();

    // Assert — «إلى» offered both before, and only «هدى» after
    final after = tester.widget<AppDropdown<FollowupWorker>>(dropdowns.last);
    expect(before.items.map((w) => w.name), ['أشرف', 'هدى']);
    expect(after.items.map((w) => w.name), ['هدى']);
  });

  testWidgets('only the ticked tasks are moved', (tester) async {
    // Arrange — «من» أشرف, whose two open tasks are listed unticked; «إلى» هدى
    await register(['customer_followups.manage']);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.textContaining('ثم حدّد المهام'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    final dropdowns = find.byType(AppDropdown<FollowupWorker>);
    final from = tester.widget<AppDropdown<FollowupWorker>>(dropdowns.first);
    from.onChanged(from.items.firstWhere((w) => w.name == 'أشرف'));
    await tester.pumpAndSettle();
    final to = tester.widget<AppDropdown<FollowupWorker>>(dropdowns.last);
    to.onChanged(to.items.single);
    await tester.pumpAndSettle();

    // Act — tick «سارة» only, then move
    await tester.dragUntilVisible(
      find.text('سارة'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.ensureVisible(find.text('سارة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('سارة'));
    await tester.pumpAndSettle();
    expect(find.text('المهام المفتوحة (2) — المحدد 1'), findsOneWidget);
    await tester.ensureVisible(find.text('نقل المحدد (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نقل المحدد (1)'));
    await tester.pumpAndSettle();

    // Assert
    verify(
      () => repository.reassignAll(fromUserId: 4, toUserId: 5, taskIds: [72]),
    ).called(1);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'the message shortcut shows only with the company settings grant',
    (tester) async {
      // Arrange
      await register(['customer_followups.manage', 'settings.view']);

      // Act
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.textContaining('ثم حدّد المهام'),
        find.byType(ListView),
        const Offset(0, -300),
      );

      // Assert
      expect(find.text('تعديل رسائل المتابعة'), findsOneWidget);

      // And without it
      await register(['customer_followups.manage']);
      await tester.pumpWidget(Container());
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.textContaining('ثم حدّد المهام'),
        find.byType(ListView),
        const Offset(0, -300),
      );
      expect(find.text('تعديل رسائل المتابعة'), findsNothing);
    },
  );
}
