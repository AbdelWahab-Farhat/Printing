import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/features/tools/models/new_preview_mockup.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/manage_preview_mockups_cubit.dart';
import 'package:dayaa/features/tools/presentation/views/preview_mockups_page.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';
import 'package:dayaa/features/tools/usecases/delete_preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/get_all_preview_mockups.dart';
import 'package:dayaa/features/tools/usecases/reorder_preview_mockups.dart';
import 'package:dayaa/features/tools/usecases/update_preview_mockup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'fixtures.dart';

class _MockRepository extends Mock implements PreviewMockupRepository {}

/// The manage list: what it shows and what its switch sends.
///
/// Arrange - Act - Assert throughout.
void main() {
  late _MockRepository repository;

  final active = mockupFixture(id: 1, name: 'أكياس شحن');
  final stopped = mockupFixture(id: 2, name: 'أكياس ورقية', isActive: false);

  setUpAll(() => registerFallbackValue(const NewPreviewMockup()));

  setUp(() async {
    await Injector.reset();
    repository = _MockRepository();
    when(() => repository.all()).thenAnswer((_) async => Right([active, stopped]));

    sl.registerFactory<ManagePreviewMockupsCubit>(
      () => ManagePreviewMockupsCubit(
        getAll: GetAllPreviewMockups(repository),
        update: UpdatePreviewMockup(repository),
        reorder: ReorderPreviewMockups(repository),
        delete: DeletePreviewMockup(repository),
      ),
    );
  });

  tearDown(Injector.reset);

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(430 * 3, 900 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => const MaterialApp(
          locale: Locale('ar'),
          supportedLocales: [Locale('ar')],
          localizationsDelegates: [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: PreviewMockupsPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('every item shows with its print area, and a stopped one is badged', (tester) async {
    // Arrange & Act
    await pumpPage(tester);

    // Assert
    expect(find.text('أكياس شحن'), findsOneWidget);
    expect(find.text('أكياس ورقية'), findsOneWidget);
    expect(find.text('مساحة الطباعة 31×41 سم'), findsNWidgets(2));
    expect(find.text('موقوف'), findsOneWidget);
    expect(find.text('إضافة صنف'), findsOneWidget);
  });

  testWidgets('the switch calls update with isActive false and nothing else', (tester) async {
    // Arrange
    when(
      () => repository.update(1, any()),
    ).thenAnswer((_) async => Right(active.copyWith(isActive: false)));
    await pumpPage(tester);

    // Act
    await tester.tap(find.byType(Switch).first);
    await tester.pump();

    // Assert
    final sent =
        verify(() => repository.update(1, captureAny())).captured.single as NewPreviewMockup;
    expect(sent, const NewPreviewMockup(isActive: false));
    expect(find.text('موقوف'), findsNWidgets(2));
  });

  testWidgets('no items shows the empty line', (tester) async {
    // Arrange
    when(() => repository.all()).thenAnswer((_) async => const Right([]));

    // Act
    await pumpPage(tester);

    // Assert
    expect(find.text('لا توجد أصناف بعد'), findsOneWidget);
  });
}
