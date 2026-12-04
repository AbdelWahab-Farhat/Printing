import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/widgets/app_button.dart';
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

/// «إعدادات المتابعة» — the steppers and the save bar, the one-work-day rule, and the shortcut to
/// the message texts.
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

void main() {
  late _MockRepository repository;

  setUpAll(() => registerFallbackValue(<String, Object>{}));

  Future<void> register(List<String> permissions) async {
    await sl.reset();
    repository = _MockRepository();
    when(repository.settings).thenAnswer(
      (_) async => const Right<Failure, FollowupSettings>(_settings),
    );
    when(() => repository.updateSettings(any())).thenAnswer(
      (_) async => const Right<Failure, FollowupSettings>(_settings),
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

  /// A screen tall enough to hold every group without scrolling.
  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 6000);
    addTearDown(tester.view.reset);
  }

  /// Scrolls the settings to their last row — the list is built lazily.
  Future<void> toTheEnd(WidgetTester tester) async {
    await tester.drag(find.byType(ListView), const Offset(0, -20000));
    await tester.pumpAndSettle();
  }

  AppButton saveButton(WidgetTester tester) => tester.widget<AppButton>(
    find.widgetWithText(AppButton, 'حفظ'),
  );

  tearDown(sl.reset);

  testWidgets('nothing to save until a number changes', (tester) async {
    // Arrange
    tall(tester);
    await register(['customer_followups.manage']);

    // Act
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('كل الإعدادات محفوظة'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('a stepper changes one number, and «حفظ» sends only that number', (
    tester,
  ) async {
    // Arrange
    tall(tester);
    await register(['customer_followups.manage']);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Act — one more lapsed customer a day
    await tester.tap(find.byTooltip('زيادة').first);
    await tester.pumpAndSettle();

    // Assert — the bar says what changed
    expect(find.text('تغيير واحد لم يُحفظ'), findsOneWidget);
    expect(find.text('العملاء المنقطعون يومياً: 5 ← 6'), findsOneWidget);

    // Act — save
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    // Assert — the rest stays out, so it cannot undo another manager's change
    final sent =
        verify(() => repository.updateSettings(captureAny())).captured.single
            as Map<String, Object>;
    expect(sent, {'daily_quota': 6});

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('a new day off is sent alone, in ISO weekdays', (tester) async {
    // Arrange — Friday (5) is already off
    tall(tester);
    await register(['customer_followups.manage']);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Act — Saturday off as well
    await toTheEnd(tester);
    await tester.tap(find.text('السبت'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    // Assert
    final sent =
        verify(() => repository.updateSettings(captureAny())).captured.single
            as Map<String, Object>;
    expect(sent, {
      'off_days': [5, 6],
    });

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('a week with no work day is refused before anything is sent', (
    tester,
  ) async {
    // Arrange — Friday is already off
    tall(tester);
    await register(['customer_followups.manage']);
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // Act — every other day off too
    await toTheEnd(tester);
    for (final day in ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس']) {
      await tester.tap(find.text(day));
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    // Assert
    expect(
      find.text('لا بدّ من يوم عمل واحد على الأقل في الأسبوع'),
      findsOneWidget,
    );
    verifyNever(() => repository.updateSettings(any()));

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'the message shortcut shows only with the company settings grant',
    (tester) async {
      // Arrange
      tall(tester);
      await register(['customer_followups.manage', 'settings.view']);

      // Act
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await toTheEnd(tester);

      // Assert
      expect(find.text('تعديل رسائل المتابعة'), findsOneWidget);

      // And without it
      await register(['customer_followups.manage']);
      await tester.pumpWidget(Container());
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await toTheEnd(tester);
      expect(find.text('أيام العطلة'), findsOneWidget);
      expect(find.text('تعديل رسائل المتابعة'), findsNothing);
    },
  );
}
