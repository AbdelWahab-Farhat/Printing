import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/attachment_picker.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/tools/models/bag_preview_painter.dart';
import 'package:dayaa/features/tools/models/ink_mode.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/bag_preview_cubit.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/preview_mockups_cubit.dart';
import 'package:dayaa/features/tools/presentation/views/bag_preview_page.dart';
import 'package:dayaa/features/tools/presentation/widgets/ink_picker.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';
import 'package:dayaa/features/tools/usecases/get_preview_mockups.dart';
import 'package:dayaa/features/tools/usecases/load_design_image.dart';
import 'package:dayaa/features/tools/usecases/load_mockup_image.dart';
import 'package:dayaa/features/tools/usecases/save_bag_preview_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'fixtures.dart';

/// شاشة معاينة التصميم على الكيس: ما تقرّره هي وحدها — أيّ زرٍّ يظهر متى، وماذا يصل الرسّام.
///
/// **القيد نفسه ليس هنا.** «لا بكسل من التصميم يقع في الهامش» حسابٌ خالص يُقاس بالبكسل في
/// `design_placement_test.dart`، بلا إيماءةٍ ولا قماشة — وهو المكان الصحيح له.
///
/// **ولا يُفكّ ترميز صورةٍ داخل `testWidgets`.** قراءة الملف وفكّ ترميزه عمليتان حقيقيتان خارج
/// الساعة المزيّفة التي يديرها اختبار الويدجت، فمستقبلٌ يبدأ داخلها لا يكتمل أبداً والاختبار
/// يعلّق. لذلك يُحضَّر الـ Cubit **قبل** أن تُبنى الشجرة، داخل `runAsync`، ثم يُسلَّم للشاشة
/// محمَّلاً — فتُختبر الشاشة على ما تراه فعلاً بلا انتظارٍ لا ينتهي.
///
/// Arrange - Act - Assert throughout.
class _FakeRepository extends Fake implements PreviewMockupRepository {
  _FakeRepository(this.answer);

  Either<Failure, List<PreviewMockup>> answer;
  int calls = 0;

  @override
  Future<Either<Failure, List<PreviewMockup>>> active() async {
    calls++;

    return answer;
  }
}

class _MockDio extends Mock implements Dio {}

class _FakePicker implements AttachmentPicker {
  List<PickedFile> answer = const [];

  @override
  Future<List<PickedFile>> pick(
    AttachmentSource source, {
    List<String> extensions = AttachmentPicker.defaultExtensions,
  }) async => answer;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;
  late PickedFile logo;
  late _FakePicker picker;
  late _FakeRepository repository;
  late _MockDio dio;
  late Uint8List mockupPng;
  late LoadMockupImage loadMockup;
  late Session session;

  final shipping = mockupFixture();
  final transparent = mockupFixture(
    id: 2,
    name: 'أكياس شفافة',
    imageUrl: 'https://cdn.test/t.webp',
  );
  final failing = mockupFixture(id: 3, name: 'صنف معطوب', imageUrl: 'https://cdn.test/broken.webp');

  // خارج `testWidgets`، فالساعة هنا حقيقية ويكتمل ما يُنتظر.
  setUp(() async {
    await Injector.reset();
    temp = await Directory.systemTemp.createTemp('bag_preview_page_test');
    picker = _FakePicker();

    final recorder = ui.PictureRecorder();
    Canvas(
      recorder,
    ).drawRect(const Rect.fromLTWH(0, 0, 40, 40), Paint()..color = const Color(0xFF112233));
    final image = await recorder.endRecording().toImage(40, 40);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();

    final file = File('${temp.path}/logo.png')..writeAsBytesSync(bytes!.buffer.asUint8List());
    logo = PickedFile(path: file.path, name: 'logo.png', sizeBytes: file.lengthSync());

    registerFallbackValue(Options());
    final photo = await (() async {
      final r = ui.PictureRecorder();
      Canvas(
        r,
      ).drawRect(const Rect.fromLTWH(0, 0, 12, 12), Paint()..color = const Color(0xFF445566));
      return r.endRecording().toImage(12, 12);
    })();
    mockupPng = (await photo.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    photo.dispose();

    dio = _MockDio();
    when(() => dio.get<List<int>>(any(), options: any(named: 'options'))).thenAnswer(
      (_) async =>
          Response<List<int>>(data: mockupPng, requestOptions: RequestOptions(), statusCode: 200),
    );
    when(() => dio.get<List<int>>(failing.imageUrl, options: any(named: 'options'))).thenThrow(
      DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError),
    );
    loadMockup = LoadMockupImage(dio);

    repository = _FakeRepository(Right([shipping, transparent, failing]));

    session = Session();

    sl
      ..registerSingleton<Session>(session)
      ..registerSingleton<AttachmentPicker>(picker)
      ..registerLazySingleton<LoadDesignImage>(LoadDesignImage.new)
      ..registerSingleton<LoadMockupImage>(loadMockup)
      ..registerLazySingleton<SaveBagPreviewImage>(SaveBagPreviewImage.new)
      ..registerFactory<PreviewMockupsCubit>(
        () => PreviewMockupsCubit(GetPreviewMockups(repository)),
      )
      ..registerFactoryParam<BagPreviewCubit, PreviewMockup, void>(
        (initial, _) => BagPreviewCubit(
          loadImage: sl<LoadDesignImage>(),
          loadMockup: sl<LoadMockupImage>(),
          initial: initial,
        ),
      );
  });

  tearDown(() async {
    await Injector.reset();
    await temp.delete(recursive: true);
  });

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
      home: BagPreviewPage(),
    ),
  );

  /// Pumps the screen on a phone-shaped window.
  ///
  /// **٨٠٠×٦٠٠ الافتراضية لا تصلح هنا:** الكيس يُرسم بنسبته الحقيقية، فعلى نافذةٍ عريضة قصيرة
  /// يصير أطول من الشاشة كلها — وما تحته لا يُبنى، فتفشل الاختبارات على أزرارٍ موجودةٍ في
  /// الشيفرة وغائبةٍ عن الشجرة.
  Future<void> pumpScreen(WidgetTester tester, {bool withDesign = false}) async {
    tester.view
      ..physicalSize = const Size(430 * 3, 1400 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    if (withDesign) {
      // يُحمَّل قبل أن تُبنى الشجرة — انظر رأس الملف.
      final loaded = BagPreviewCubit(
        loadImage: const LoadDesignImage(),
        loadMockup: loadMockup,
        initial: shipping,
      );
      await tester.runAsync(() async {
        await loaded.load();
        await loaded.loadDesign(logo);
      });
      expect(loaded.state, isA<BagPreviewReady>(), reason: 'التحضير نفسه فشل');

      await sl.unregister<BagPreviewCubit>();
      sl.registerFactoryParam<BagPreviewCubit, PreviewMockup, void>((_, _) => loaded);
    }

    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    // The product photo is downloaded and decoded: real work outside the fake clock. It is
    // awaited here like the design, otherwise the first frame draws an empty canvas.
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// The painter currently drawing the bag.
  BagPreviewPainter painterOf(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.painter)
      .whereType<BagPreviewPainter>()
      .first;

  testWidgets('يفتح على كيسٍ مرسوم بلا تصميم، ولا زرَّ مشاركةٍ لما ليس موجوداً', (tester) async {
    // Arrange & Act
    await pumpScreen(tester);

    // Assert — الكيس أرضية الشاشة لا نتيجةٌ تُنتظر.
    expect(painterOf(tester).design, isNull);
    expect(painterOf(tester).bag, shipping);
    expect(painterOf(tester).mockup, isNotNull, reason: 'صورة الكيس لم تصل');
    expect(find.text('رفع التصميم'), findsOneWidget);
    expect(find.text('مشاركة المعاينة'), findsNothing);
  });

  testWidgets('لا زرَّ للإرشاد قبل أن يوجد تصميم', (tester) async {
    // Arrange & Act
    await pumpScreen(tester);

    // Assert — لا شيء يُرشد إليه بعد.
    expect(find.byTooltip('إخفاء حدود الطباعة'), findsNothing);
  });

  testWidgets('قائمة الأكياس تقول مساحة الطباعة لا المقاس وحده', (tester) async {
    // Arrange
    await pumpScreen(tester);

    // Act
    await tester.tap(find.text(shipping.name).last);
    await tester.pumpAndSettle();

    // Assert — ٣٥ ‎−‎ ٢ ‎−‎ ٢ = ٣١، وهو الرقم الذي يفرّق بين مقاسين عند الاختيار؛ والمقاس وحده
    // لا يقوله لأن الهوامش تختلف بين نوعٍ وآخر.
    expect(find.textContaining('مساحة الطباعة 31×41'), findsWidgets);
  });

  testWidgets('تصميمٌ محمَّل يظهر على الكيس، ومعه المشاركة وتبديل التصميم', (tester) async {
    // Arrange & Act
    await pumpScreen(tester, withDesign: true);

    // Assert
    expect(painterOf(tester).design, isNotNull);
    expect(find.text('مشاركة المعاينة'), findsOneWidget);
    expect(find.text('تبديل التصميم'), findsOneWidget);
    expect(find.text('رفع التصميم'), findsNothing);
  });

  testWidgets('choosing an ink recolors the design and shows the mode chips', (tester) async {
    // Arrange
    await pumpScreen(tester, withDesign: true);
    expect(painterOf(tester).ink, isNull);
    expect(find.text('تلوين:'), findsNothing);

    // Act
    await tester.ensureVisible(find.byKey(InkPicker.codeFieldKey));
    await tester.enterText(
      find.descendant(of: find.byKey(InkPicker.codeFieldKey), matching: find.byType(TextField)),
      'e4002b',
    );
    await tester.pumpAndSettle();

    // Assert
    expect(painterOf(tester).ink, const Color(0xFFE4002B));
    expect(painterOf(tester).inkMode, InkMode.darkParts);
    expect(find.text('تلوين:'), findsOneWidget);

    // Act — the other reading of the design.
    await tester.tap(find.text(InkMode.wholeShape.label));
    await tester.pumpAndSettle();

    // Assert
    expect(painterOf(tester).inkMode, InkMode.wholeShape);

    // Act — back to the original colors.
    await tester.tap(find.text('الألوان الأصلية'));
    await tester.pumpAndSettle();

    // Assert
    expect(painterOf(tester).ink, isNull);
    expect(find.text('تلوين:'), findsNothing);
  });

  testWidgets('uploading a new design keeps the ink', (tester) async {
    // Arrange — an ink chosen on the first design.
    await pumpScreen(tester, withDesign: true);
    await tester.ensureVisible(find.byKey(InkPicker.codeFieldKey));
    await tester.enterText(
      find.descendant(of: find.byKey(InkPicker.codeFieldKey), matching: find.byType(TextField)),
      'e4002b',
    );
    await tester.pumpAndSettle();
    final first = painterOf(tester).design;

    // Act — a second file through the picker, decoded outside the fake clock.
    picker.answer = [logo];
    await tester.tap(find.text('تبديل التصميم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('صور'));
    // The sheet closes, the picker answers, the file is read and decoded: real work, so the
    // fake clock and the real one take turns until the spinner is gone.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    }
    await tester.pump(const Duration(milliseconds: 100));

    // Assert
    expect(identical(painterOf(tester).design, first), isFalse);
    expect(painterOf(tester).ink, const Color(0xFFE4002B));
  });

  testWidgets('a new design takes its own suggested mode and keeps the ink', (tester) async {
    // Arrange — a dark design is loaded, so the mode starts as darkParts.
    await pumpScreen(tester, withDesign: true);
    final code = find.descendant(
      of: find.byKey(InkPicker.codeFieldKey),
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(find.byKey(InkPicker.codeFieldKey));
    await tester.enterText(code, 'e4002b');
    await tester.pumpAndSettle();
    expect(painterOf(tester).inkMode, InkMode.darkParts);

    // The clerk switches to wholeShape by hand.
    await tester.tap(find.text(InkMode.wholeShape.label));
    await tester.pumpAndSettle();
    expect(painterOf(tester).inkMode, InkMode.wholeShape);

    // Act — a light design on transparency, which suggests wholeShape... after the clerk went
    // back to darkParts, so the reset is observable.
    await tester.tap(find.text(InkMode.darkParts.label));
    await tester.pumpAndSettle();
    expect(painterOf(tester).inkMode, InkMode.darkParts);

    // Real encoding and file work: outside the fake clock.
    final light = (await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(
        recorder,
      ).drawRect(const Rect.fromLTWH(20, 0, 20, 40), Paint()..color = const Color(0xFFFFFFFF));
      final image = await recorder.endRecording().toImage(40, 40);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      return File('${temp.path}/light.png')..writeAsBytesSync(bytes!.buffer.asUint8List());
    }))!;
    picker.answer = [
      PickedFile(path: light.path, name: 'light.png', sizeBytes: light.lengthSync()),
    ];

    await tester.tap(find.text('تبديل التصميم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('صور'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    }
    await tester.pump(const Duration(milliseconds: 100));

    // Assert — the new design's suggestion replaces the chosen mode; the ink stays.
    expect(painterOf(tester).inkMode, InkMode.wholeShape);
    expect(painterOf(tester).ink, const Color(0xFFE4002B));
  });

  testWidgets('خطوط الإرشاد ظاهرة أثناء العمل، وتُخفى بضغطة', (tester) async {
    // Arrange
    await pumpScreen(tester, withDesign: true);
    expect(painterOf(tester).showGuides, isTrue);

    // Act
    await tester.tap(find.byTooltip('إخفاء حدود الطباعة'));
    await tester.pumpAndSettle();

    // Assert — «كيف ستبدو نظيفة؟» سؤالٌ يُسأل كل عشر ثوانٍ، وجوابه يجب أن يكون بعرض إبهام.
    expect(painterOf(tester).showGuides, isFalse);
    expect(find.byTooltip('إظهار حدود الطباعة'), findsOneWidget);
  });

  testWidgets('تبديل الكيس يصل الرسّام ولا يُسقط التصميم', (tester) async {
    // Arrange
    await pumpScreen(tester, withDesign: true);
    final design = painterOf(tester).design;

    // Act
    await tester.tap(find.text(shipping.name).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(transparent.name).last);
    await tester.pumpAndSettle();

    // Assert — نفس الصورة بعينها على مقاسٍ آخر: تجريب الشعار على ثلاثة مقاسات هو الاستعمال،
    // وإعادةُ رفعه في كل مرة هي العمل الذي جاءت الأداة لتوفّره.
    expect(painterOf(tester).bag, transparent);
    expect(identical(painterOf(tester).design, design), isTrue);
  });

  testWidgets('a failed list shows the retry button, and tapping it asks again', (tester) async {
    // Arrange
    repository.answer = const Left(Failure.network(message: 'لا اتصال'));
    await pumpScreen(tester);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
    expect(repository.calls, 1);

    // Act
    repository.answer = Right([shipping]);
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();

    // Assert
    expect(repository.calls, 2);
    expect(find.text('إعادة المحاولة'), findsNothing);
    expect(find.text('رفع التصميم'), findsOneWidget);
  });

  testWidgets('an empty list says there is nothing to preview', (tester) async {
    // Arrange & Act
    repository.answer = const Right([]);
    await pumpScreen(tester);

    // Assert
    expect(find.text('لا توجد أصناف للمعاينة بعد'), findsOneWidget);
    expect(find.text('رفع التصميم'), findsNothing);
  });

  testWidgets('mockup image failure keeps the page usable', (tester) async {
    // Arrange — open on the item whose photo cannot be fetched.
    repository.answer = Right([failing, transparent]);
    await pumpScreen(tester);

    // Assert — empty canvas, a single standard failure, the controls still there.
    expect(painterOf(tester).bag, failing);
    expect(painterOf(tester).mockup, isNull);
    expect(find.text(FailureMessages.noConnection), findsOneWidget);
    expect(find.text('رفع التصميم'), findsOneWidget);

    // Act — switch to a healthy item.
    await tester.tap(find.text(failing.name).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(transparent.name).last);
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Assert
    expect(painterOf(tester).bag, transparent);
    expect(painterOf(tester).mockup, isNotNull);

    // Let the failure snack-bar's timer run out.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('reload without the selected item selects the first', (tester) async {
    // Arrange — the list cubit is shared so the test can reload it, as the manage screen will.
    final listCubit = PreviewMockupsCubit(GetPreviewMockups(repository));
    await sl.unregister<PreviewMockupsCubit>();
    sl.registerFactory<PreviewMockupsCubit>(() => listCubit);
    await pumpScreen(tester);
    await tester.tap(find.text(shipping.name).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(transparent.name).last);
    await tester.pumpAndSettle();
    expect(painterOf(tester).bag, transparent);

    // Act — the selected item was deleted on the server.
    final other = mockupFixture(id: 9, name: 'صنف آخر', imageUrl: 'https://cdn.test/o.webp');
    repository.answer = Right([other, shipping]);
    await tester.runAsync(listCubit.load);
    await tester.pumpAndSettle();

    // Assert
    expect(painterOf(tester).bag, other);
  });

  testWidgets('reload keeps the selection and takes its fresh copy', (tester) async {
    // Arrange
    final listCubit = PreviewMockupsCubit(GetPreviewMockups(repository));
    await sl.unregister<PreviewMockupsCubit>();
    sl.registerFactory<PreviewMockupsCubit>(() => listCubit);
    await pumpScreen(tester);
    await tester.tap(find.text(shipping.name).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(transparent.name).last);
    await tester.pumpAndSettle();

    // Act — same item, renamed on the server, and a new first item.
    final renamed = mockupFixture(id: 2, name: 'اسم جديد', imageUrl: transparent.imageUrl);
    repository.answer = Right([shipping, renamed]);
    await tester.runAsync(listCubit.load);
    await tester.pumpAndSettle();

    // Assert
    expect(painterOf(tester).bag, renamed);
  });

  testWidgets('a failing reload keeps the canvas and design and shows the failure once', (
    tester,
  ) async {
    // Arrange — a list on screen with a design loaded.
    final listCubit = PreviewMockupsCubit(GetPreviewMockups(repository));
    await sl.unregister<PreviewMockupsCubit>();
    sl.registerFactory<PreviewMockupsCubit>(() => listCubit);
    await pumpScreen(tester, withDesign: true);
    final design = painterOf(tester).design;
    expect(design, isNotNull);

    // Act
    repository.answer = const Left(Failure.network(message: 'لا اتصال'));
    await tester.runAsync(listCubit.load);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Assert
    expect(find.text('إعادة المحاولة'), findsNothing);
    expect(identical(painterOf(tester).design, design), isTrue);
    expect(painterOf(tester).mockup, isNotNull);
    expect(find.text('لا اتصال'), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  void grantManage() => session.adopt(
    const AuthUser(
      id: 1,
      name: 'موظف',
      phone: '0911234567',
      permissions: ['preview_mockups.manage'],
    ),
  );

  testWidgets('the manage icon is hidden without the permission', (tester) async {
    // Arrange & Act
    await pumpScreen(tester);

    // Assert
    expect(find.byTooltip('إدارة الأصناف'), findsNothing);
  });

  testWidgets('the manage icon shows for holders of the permission', (tester) async {
    // Arrange
    grantManage();

    // Act
    await pumpScreen(tester);

    // Assert
    expect(find.byTooltip('إدارة الأصناف'), findsOneWidget);
  });

  testWidgets('an empty list offers adding an item only to holders of the permission', (
    tester,
  ) async {
    // Arrange
    repository.answer = const Right([]);

    // Act & Assert — without the permission.
    await pumpScreen(tester);
    expect(find.text('لا توجد أصناف للمعاينة بعد'), findsOneWidget);
    expect(find.text('إضافة صنف'), findsNothing);
  });

  testWidgets('an empty list shows the add button with the permission', (tester) async {
    // Arrange
    repository.answer = const Right([]);
    grantManage();

    // Act
    await pumpScreen(tester);

    // Assert
    expect(find.text('إضافة صنف'), findsOneWidget);
  });
}
