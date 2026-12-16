import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:bloc_test/bloc_test.dart';
import 'package:dayaa_client/core/error/failure.dart';
import 'package:dayaa_client/core/files/picked_file.dart';
import 'package:dayaa_client/features/tools/models/ink_mode.dart';
import 'package:dayaa_client/features/tools/presentation/viewmodel/bag_preview_cubit.dart';
import 'package:dayaa_client/features/tools/usecases/load_design_image.dart';
import 'package:dayaa_client/features/tools/usecases/load_mockup_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'fixtures.dart';

class _MockDio extends Mock implements Dio {}

/// الكيس المختار والتصميم المفكوك ترميزه.
///
/// `LoadDesignImage` حقيقية لا مزيَّفة، للسبب نفسه الذي في `qr_tool_cubit_test.dart`: لا شبكة
/// تحتها، والسؤال الوحيد الذي يستحق أن يُسأل — ماذا يحدث لملفٍ لا يُفكّ ترميزه — كان التزييف
/// سيتركه بلا جواب.
///
/// Arrange - Act - Assert throughout.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;
  late BagPreviewCubit cubit;
  late _MockDio dio;

  final shipping = mockupFixture();
  final transparent = mockupFixture(
    id: 2,
    name: 'أكياس شفافة',
    imageUrl: 'https://cdn.test/t.webp',
  );
  final paper = mockupFixture(id: 3, name: 'أكياس ورقية', imageUrl: 'https://cdn.test/p.webp');

  /// A tiny real PNG the product-photo decoder can read.
  late Uint8List mockupPng;

  Future<Uint8List> pngOf(int side) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble()),
      Paint()..color = const Color(0xFF445566),
    );
    final photo = await recorder.endRecording().toImage(side, side);
    final bytes = await photo.toByteData(format: ui.ImageByteFormat.png);
    photo.dispose();

    return bytes!.buffer.asUint8List();
  }

  void answerImages() {
    when(() => dio.get<List<int>>(any(), options: any(named: 'options'))).thenAnswer(
      (_) async =>
          Response<List<int>>(data: mockupPng, requestOptions: RequestOptions(), statusCode: 200),
    );
  }

  /// A real PNG on disk, so the decoder has something it can actually read.
  Future<PickedFile> pngFile(String name) async {
    final recorder = ui.PictureRecorder();
    Canvas(
      recorder,
    ).drawRect(const Rect.fromLTWH(0, 0, 40, 40), Paint()..color = const Color(0xFF112233));
    final image = await recorder.endRecording().toImage(40, 40);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();

    final file = File('${temp.path}/$name');
    await file.writeAsBytes(bytes!.buffer.asUint8List());

    return PickedFile(path: file.path, name: name, sizeBytes: file.lengthSync());
  }

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('bag_preview_test');
    registerFallbackValue(Options());
    mockupPng = await pngOf(8);

    dio = _MockDio();
    answerImages();
    cubit = BagPreviewCubit(
      loadImage: const LoadDesignImage(),
      loadMockup: LoadMockupImage(dio),
      initial: shipping,
    );
  });

  tearDown(() async {
    await cubit.close();
    await temp.delete(recursive: true);
  });

  test('يفتح على أول كيس، بلا تصميم', () {
    // Assert — الكيس أرضية الشاشة، فهو موجودٌ قبل أن يُرفع شيء.
    expect(cubit.state, BagPreviewState.empty(bag: shipping));
    expect(cubit.state.design, isNull);
  });

  group('selectBag', () {
    blocTest<BagPreviewCubit, BagPreviewState>(
      'يبدّل الكيس فوراً، ثم تصل صورته',
      build: () => cubit,
      act: (cubit) => cubit.selectBag(transparent),
      // الاسم في القائمة يتبدّل قبل أن يُفكّ ترميز صورة — أصدق من قائمةٍ تتجمّد.
      expect: () => [
        BagPreviewState.empty(bag: transparent),
        isA<BagPreviewEmpty>()
            .having((s) => s.bag, 'bag', transparent)
            .having((s) => s.mockup, 'mockup', isNotNull),
      ],
    );

    test('mockup image failure empties the canvas and is announced once', () async {
      // Arrange
      when(() => dio.get<List<int>>(any(), options: any(named: 'options'))).thenThrow(
        DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError),
      );
      final failures = <Failure>[];
      final subscription = cubit.mockupFailures.listen(failures.add);

      // Act
      await cubit.selectBag(transparent);
      await Future<void>.delayed(Duration.zero);

      // Assert
      expect(cubit.state.bag, transparent);
      expect(cubit.state.mockup, isNull);
      expect(failures, hasLength(1));
      await subscription.cancel();
    });

    test('a reply for an item that is no longer selected is ignored (compared by id)', () async {
      // Arrange — the first photo is slow, the second is immediate.
      final slow = Completer<Response<List<int>>>();
      when(
        () => dio.get<List<int>>(transparent.imageUrl, options: any(named: 'options')),
      ).thenAnswer((_) => slow.future);

      // Act — select the slow item, then move on before it answers.
      final first = cubit.selectBag(transparent);
      await cubit.selectBag(paper);
      slow.complete(
        Response<List<int>>(
          data: await pngOf(16),
          requestOptions: RequestOptions(),
          statusCode: 200,
        ),
      );
      await first;

      // Assert — the late photo of the first item must not be drawn on the second.
      expect(cubit.state.bag.id, paper.id);
      expect(cubit.state.mockup, isNotNull);
      expect(cubit.state.mockup?.width, 8);
    });

    test('تبديل الكيس لا يُسقط التصميم المعروض', () async {
      // Arrange — تصميمٌ على الكيس الأول.
      await cubit.loadDesign(await pngFile('logo.png'));
      final loaded = cubit.state.design;
      expect(loaded, isNotNull);

      // Act — يجرّب نفس الشعار على مقاسٍ آخر.
      await cubit.selectBag(paper);

      // Assert — نفس الصورة بعينها: إعادةُ رفعها لكل مقاس هي العمل الذي جاءت الأداة لتوفّره.
      expect(cubit.state.bag, paper);
      expect(identical(cubit.state.design, loaded), isTrue);
    });
  });

  group('loadDesign', () {
    test('يعرض الصورة بمقاسها', () async {
      // Arrange & Act
      await cubit.loadDesign(await pngFile('logo.png'));

      // Assert
      expect(cubit.state, isA<BagPreviewReady>());
      expect(cubit.state.design?.image.width, 40);
      expect(cubit.state.design?.image.height, 40);
    });

    test('يرفض PDF برسالةٍ تقول ماذا يفعل، لا بشاشةٍ فارغة', () async {
      // Arrange — المكتبة تقبل الـ PDF، وهذه المعاينة لا تستطيع رسمه.
      final pdf = PickedFile(path: '${temp.path}/x.pdf', name: 'تصميم.pdf', sizeBytes: 10);

      // Act
      await cubit.loadDesign(pdf);

      // Assert
      expect(cubit.state, isA<BagPreviewFailure>());
      expect(
        (cubit.state as BagPreviewFailure).failure.message,
        'المعاينة تحتاج صورة — حوّل ملف PDF إلى PNG أو JPG ثم ارفعه',
      );
    });

    test('ملفٌ لا يُفكّ ترميزه يفشل برسالةٍ تحمل سببها', () async {
      // Arrange — امتدادٌ يكذب على محتواه.
      final broken = File('${temp.path}/broken.png')
        ..writeAsBytesSync(Uint8List.fromList([1, 2, 3, 4]));

      // Act
      await cubit.loadDesign(PickedFile(path: broken.path, name: 'broken.png', sizeBytes: 4));

      // Assert
      expect(cubit.state, isA<BagPreviewFailure>());
      expect((cubit.state as BagPreviewFailure).failure.message, 'تعذّر قراءة ملف التصميم');
    });

    test('الفشل يُبقي الكيس المختار ولا يعود إلى الأول', () async {
      // Arrange
      await cubit.selectBag(transparent);

      // Act
      await cubit.loadDesign(PickedFile(path: '${temp.path}/x.pdf', name: 'x.pdf', sizeBytes: 1));

      // Assert — رسالةٌ عن ملف يجب ألّا تُغيّر المقاس الذي اختاره الموظف قبلها.
      expect(cubit.state.bag, transparent);
    });

    test('carries the ink mode suggested for the design', () async {
      // Arrange & Act — a dark square, opaque: nothing to print as a whole shape.
      await cubit.loadDesign(await pngFile('logo.png'));

      // Assert
      expect(cubit.state.design?.suggestedMode, InkMode.darkParts);
    });

    test('تصميمٌ ثانٍ يحلّ محلّ الأول', () async {
      // Arrange
      await cubit.loadDesign(await pngFile('first.png'));
      final first = cubit.state.design;

      // Act
      await cubit.loadDesign(await pngFile('second.png'));

      // Assert
      expect(identical(cubit.state.design, first), isFalse);
    });

    test('فشلٌ بعد نجاح لا يُتلف الصورة المعروضة', () async {
      // Arrange — تصميمٌ معروضٌ، ثم محاولةٌ فاشلة بعده.
      await cubit.loadDesign(await pngFile('logo.png'));

      // Act
      await cubit.loadDesign(PickedFile(path: '${temp.path}/x.pdf', name: 'x.pdf', sizeBytes: 1));

      // Assert — الشاشة تعود إلى «ارفع تصميماً» ولا تحمل صورةً أُفرج عن ذاكرتها؛ الرسم بصورةٍ
      // مُتلَفة انهيارٌ لا رسالة.
      expect(cubit.state, isA<BagPreviewFailure>());
      expect(cubit.state.design, isNull);
    });
  });

  group('withBag', () {
    test('لا يحمل رسالة الفشل إلى كيسٍ جديد', () {
      // Arrange
      final failed = BagPreviewState.failure(
        bag: shipping,
        failure: const Failure.unexpected(message: 'أياً كان'),
      );

      // Act
      final moved = failed.withBag(transparent);

      // Assert — تبديل المقاس ليس محاولةً ثانية لقراءة الملف، فلا تبقى الرسالة معلّقة تحته.
      expect(moved, isA<BagPreviewEmpty>());
    });
  });
}
