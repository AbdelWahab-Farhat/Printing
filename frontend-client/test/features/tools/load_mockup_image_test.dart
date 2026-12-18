import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dartz/dartz.dart' show Either;
import 'package:dayaa_client/core/error/failure.dart';
import 'package:dayaa_client/features/tools/usecases/load_mockup_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'fixtures.dart';

class _MockDio extends Mock implements Dio {}

/// Arrange - Act - Assert throughout.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockDio dio;
  late LoadMockupImage load;
  late Uint8List png;
  late Uint8List bigPng;

  setUpAll(() async {
    registerFallbackValue(Options());
    final recorder = ui.PictureRecorder();
    Canvas(
      recorder,
    ).drawRect(const Rect.fromLTWH(0, 0, 24, 12), Paint()..color = const Color(0xFF112233));
    final image = await recorder.endRecording().toImage(24, 12);
    png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    image.dispose();

    final bigRecorder = ui.PictureRecorder();
    Canvas(
      bigRecorder,
    ).drawRect(const Rect.fromLTWH(0, 0, 3000, 1500), Paint()..color = const Color(0xFF112233));
    final big = await bigRecorder.endRecording().toImage(3000, 1500);
    bigPng = (await big.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    big.dispose();
  });

  setUp(() {
    dio = _MockDio();
    load = LoadMockupImage(dio);
  });

  ui.Image? imageOf(Either<Failure, ui.Image> r) => r.fold((_) => null, (i) => i);

  Failure? failureOf(Either<Failure, ui.Image> r) => r.fold((f) => f, (_) => null);

  Response<List<int>> bytesResponse(List<int> data) =>
      Response<List<int>>(data: data, requestOptions: RequestOptions(), statusCode: 200);

  test('downloads the absolute image url with the given dio and decodes it', () async {
    // Arrange
    final mockup = mockupFixture();
    when(
      () => dio.get<List<int>>(any(), options: any(named: 'options')),
    ).thenAnswer((_) async => bytesResponse(png));

    // Act
    final result = await load(mockup);

    // Assert
    expect(result.isRight(), isTrue);
    result.forEach((image) {
      expect(image.width, 24);
      expect(image.height, 12);
    });
    verify(() => dio.get<List<int>>(mockup.imageUrl, options: any(named: 'options'))).called(1);
  });

  test('the second call for the same url does not hit dio', () async {
    // Arrange
    final mockup = mockupFixture();
    when(
      () => dio.get<List<int>>(any(), options: any(named: 'options')),
    ).thenAnswer((_) async => bytesResponse(png));

    // Act
    final first = await load(mockup);
    final second = await load(mockup);

    // Assert
    verify(() => dio.get<List<int>>(any(), options: any(named: 'options'))).called(1);
    expect(identical(imageOf(first), imageOf(second)), isTrue);
  });

  test('a 404 becomes a failure', () async {
    // Arrange
    final request = RequestOptions(path: 'x');
    when(() => dio.get<List<int>>(any(), options: any(named: 'options'))).thenThrow(
      DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response<List<int>>(requestOptions: request, statusCode: 404),
      ),
    );

    // Act
    final result = await load(mockupFixture());

    // Assert
    expect(result.isLeft(), isTrue);
  });

  test('bytes that are not an image become the standard failure', () async {
    // Arrange
    when(
      () => dio.get<List<int>>(any(), options: any(named: 'options')),
    ).thenAnswer((_) async => bytesResponse([1, 2, 3, 4]));

    // Act
    final result = await load(mockupFixture());

    // Assert
    expect(failureOf(result), isA<UnexpectedFailure>());
    expect(failureOf(result)?.message, 'تعذّر تحميل صورة الصنف');
  });

  test('a photo larger than 2048 on its longest side decodes at 2048 keeping the aspect', () async {
    // Arrange
    when(
      () => dio.get<List<int>>(any(), options: any(named: 'options')),
    ).thenAnswer((_) async => bytesResponse(bigPng));

    // Act
    final result = await load(mockupFixture());

    // Assert
    final image = imageOf(result)!;
    expect(image.width, 2048);
    expect(image.height, 1024);
  });

  test('two concurrent calls for one url share one download and one image', () async {
    // Arrange
    final mockup = mockupFixture();
    when(
      () => dio.get<List<int>>(any(), options: any(named: 'options')),
    ).thenAnswer((_) async => bytesResponse(png));

    // Act
    final results = await Future.wait([load(mockup), load(mockup)]);

    // Assert
    verify(() => dio.get<List<int>>(any(), options: any(named: 'options'))).called(1);
    expect(identical(imageOf(results[0]), imageOf(results[1])), isTrue);
  });

  test('a failed load is not cached and a later call tries again', () async {
    // Arrange
    when(
      () => dio.get<List<int>>(any(), options: any(named: 'options')),
    ).thenAnswer((_) async => bytesResponse([1, 2, 3, 4]));
    expect((await load(mockupFixture())).isLeft(), isTrue);
    when(
      () => dio.get<List<int>>(any(), options: any(named: 'options')),
    ).thenAnswer((_) async => bytesResponse(png));

    // Act
    final result = await load(mockupFixture());

    // Assert
    expect(result.isRight(), isTrue);
  });
}
