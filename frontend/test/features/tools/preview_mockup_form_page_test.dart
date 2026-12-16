import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/tools/models/new_preview_mockup.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/save_preview_mockup_cubit.dart';
import 'package:dayaa/features/tools/presentation/views/preview_mockup_form_page.dart';
import 'package:dayaa/features/tools/presentation/widgets/face_box_editor.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';
import 'package:dayaa/features/tools/usecases/create_preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/delete_preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/load_design_image.dart';
import 'package:dayaa/features/tools/usecases/load_mockup_image.dart';
import 'package:dayaa/features/tools/usecases/replace_preview_mockup_image.dart';
import 'package:dayaa/features/tools/usecases/update_preview_mockup.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'fixtures.dart';

class _MockRepository extends Mock implements PreviewMockupRepository {}

class _MockDio extends Mock implements Dio {}

/// The form: what it checks before saving, how server complaints surface, and delete.
///
/// The product photo is decoded outside the fake clock (see `bag_preview_page_test.dart`), so
/// it is awaited in `runAsync` before the assertions.
///
/// Arrange - Act - Assert throughout.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockRepository repository;
  late Uint8List png;

  final mockup = mockupFixture();

  setUpAll(() {
    registerFallbackValue(const NewPreviewMockup());
    registerFallbackValue(Options());
  });

  setUp(() async {
    await Injector.reset();
    repository = _MockRepository();

    final recorder = ui.PictureRecorder();
    Canvas(
      recorder,
    ).drawRect(const Rect.fromLTWH(0, 0, 12, 12), Paint()..color = const Color(0xFF445566));
    final image = await recorder.endRecording().toImage(12, 12);
    png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    image.dispose();

    final dio = _MockDio();
    when(() => dio.get<List<int>>(any(), options: any(named: 'options'))).thenAnswer(
      (_) async =>
          Response<List<int>>(data: png, requestOptions: RequestOptions(), statusCode: 200),
    );

    sl
      ..registerSingleton<LoadMockupImage>(LoadMockupImage(dio))
      ..registerLazySingleton<LoadDesignImage>(LoadDesignImage.new)
      ..registerFactory<SavePreviewMockupCubit>(
        () => SavePreviewMockupCubit(
          create: CreatePreviewMockup(repository),
          update: UpdatePreviewMockup(repository),
          replaceImage: ReplacePreviewMockupImage(repository),
          delete: DeletePreviewMockup(repository),
        ),
      );
  });

  tearDown(Injector.reset);

  Future<void> pumpForm(WidgetTester tester, {bool editing = true, PreviewMockup? item}) async {
    tester.view
      ..physicalSize = const Size(430 * 3, 2200 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (context, _) => MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: PreviewMockupFormPage(mockup: editing ? (item ?? mockup) : null),
        ),
      ),
    );
    await tester.pump();

    // The stored photo downloads and decodes outside the fake clock.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
  }

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate((w) => w is AppTextField && w.label == label),
    matching: find.byType(TextField),
  );

  testWidgets('editing shows the stored values and the face editor', (tester) async {
    // Arrange & Act
    await pumpForm(tester);

    // Assert
    expect(find.text('الصورة'), findsOneWidget);
    expect(find.text('صورة مربعة من الأمام، ١٠٠٠ بكسل أو أكثر'), findsOneWidget);
    expect(find.text('وجه المنتج على الصورة'), findsOneWidget);
    expect(find.byType(FaceBoxEditor), findsOneWidget);
    expect(find.text('حذف'), findsOneWidget);
    expect(tester.widget<TextField>(field('العرض')).controller!.text, '35');
  });

  testWidgets('typing a size key by key does not collapse the box', (tester) async {
    // Arrange
    await pumpForm(tester);
    Rect face() => tester.widget<FaceBoxEditor>(find.byType(FaceBoxEditor)).face;
    final original = face();

    // Act — "3" on the way to "30".
    await tester.enterText(field('العرض'), '3');
    await tester.pump();
    await tester.enterText(field('العرض'), '30');
    await tester.pump();

    // Assert — re-fit from the original box, with the new ratio (30 x 45 on a square photo).
    expect(face().width, closeTo(original.width, 1e-9));
    expect(face().width / face().height, closeTo(30 / 45, 1e-6));
  });

  testWidgets('margins that eat the width are refused as the server does', (tester) async {
    // Arrange
    await pumpForm(tester);

    // Act
    await tester.enterText(field('يمين'), '20');
    await tester.enterText(field('يسار'), '20');
    await tester.pump();

    // Assert
    expect(find.text('الهوامش أكبر من عرض المنتج'), findsOneWidget);
    expect(find.text('الهوامش أكبر من ارتفاع المنتج'), findsNothing);
  });

  testWidgets('a save that the checks refuse sends nothing', (tester) async {
    // Arrange
    await pumpForm(tester);
    await tester.enterText(field('أعلى'), '30');
    await tester.enterText(field('أسفل'), '30');
    await tester.pump();

    // Act
    await tester.tap(find.text('حفظ'));
    await tester.pump();

    // Assert
    expect(find.text('الهوامش أكبر من ارتفاع المنتج'), findsOneWidget);
    verifyNever(() => repository.update(any(), any()));
  });

  testWidgets('a new item cannot be saved without a photo', (tester) async {
    // Arrange
    await pumpForm(tester, editing: false);
    await tester.enterText(field('الاسم'), 'كيس جديد');
    await tester.enterText(field('العرض'), '30');
    await tester.enterText(field('الارتفاع'), '40');
    for (final label in ['أعلى', 'أسفل', 'يمين', 'يسار']) {
      await tester.enterText(field(label), '1');
    }

    // Act
    await tester.tap(find.text('حفظ'));
    await tester.pump();

    // Assert
    expect(find.text('هذا الحقل مطلوب'), findsOneWidget);
    verifyZeroInteractions(repository);
  });

  testWidgets('the server complaint about the name shows under the name', (tester) async {
    // Arrange
    when(() => repository.update(1, any())).thenAnswer(
      (_) async => const Left(
        Failure.server(
          message: 'x',
          statusCode: 422,
          fieldErrors: {
            'name': ['يوجد صنف بهذا الاسم'],
          },
        ),
      ),
    );
    await pumpForm(tester);

    // Act
    await tester.tap(find.text('حفظ'));
    await tester.pump();
    await tester.pump();

    // Assert
    expect(find.text('يوجد صنف بهذا الاسم'), findsOneWidget);
  });

  testWidgets('delete asks for confirmation, and cancelling sends nothing', (tester) async {
    // Arrange
    when(() => repository.delete(1)).thenAnswer((_) async => const Right('تم'));
    await pumpForm(tester);

    // Act
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();

    // Assert — the dialog, and nothing sent yet.
    expect(find.text('حذف «أكياس شحن»؟'), findsOneWidget);
    expect(find.text('لن يظهر في المعاينة بعد الآن.'), findsOneWidget);
    verifyNever(() => repository.delete(any()));

    // Act — cancel.
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    verifyNever(() => repository.delete(any()));
  });

  testWidgets('a size saved before the photo arrives still fits the stored photo ratio', (
    tester,
  ) async {
    // Arrange — the photo download never finishes; the stored size says 2000 x 1000 px.
    final pending = Completer<Response<List<int>>>();
    final dio = _MockDio();
    when(
      () => dio.get<List<int>>(any(), options: any(named: 'options')),
    ).thenAnswer((_) => pending.future);
    await sl.unregister<LoadMockupImage>();
    sl.registerSingleton<LoadMockupImage>(LoadMockupImage(dio));
    // A field complaint, which shows under the field and leaves no snackbar running.
    when(() => repository.update(1, any())).thenAnswer(
      (_) async => const Left(
        Failure.server(
          message: 'x',
          statusCode: 422,
          fieldErrors: {
            'name': ['x'],
          },
        ),
      ),
    );
    await pumpForm(tester, item: mockup.copyWith(imageWidth: 2000, imageHeight: 1000));

    // Act
    await tester.enterText(field('العرض'), '30');
    await tester.pump();
    await tester.tap(find.text('حفظ'));
    await tester.pump();

    // Assert — the saved face is 30 x 45 cm on the 2:1 photo.
    final data =
        verify(() => repository.update(1, captureAny())).captured.single as NewPreviewMockup;
    final widthPx = (data.faceRight! - data.faceLeft!) * 2000;
    final heightPx = (data.faceBottom! - data.faceTop!) * 1000;
    expect(widthPx / heightPx, closeTo(30 / 45, 1e-6));
  });
}
