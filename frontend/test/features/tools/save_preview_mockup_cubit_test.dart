import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/features/tools/models/new_preview_mockup.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/save_preview_mockup_cubit.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';
import 'package:dayaa/features/tools/usecases/create_preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/delete_preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/replace_preview_mockup_image.dart';
import 'package:dayaa/features/tools/usecases/update_preview_mockup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'fixtures.dart';

class _MockRepository extends Mock implements PreviewMockupRepository {}

/// Arrange - Act - Assert throughout.
void main() {
  const image = PickedFile(path: '/tmp/bag.png', name: 'bag.png', sizeBytes: 10);
  const data = NewPreviewMockup(name: 'كيس', width: 35, height: 45);
  final saved = mockupFixture();

  late _MockRepository repository;
  late SavePreviewMockupCubit cubit;

  setUpAll(() {
    registerFallbackValue(const NewPreviewMockup());
    registerFallbackValue(image);
  });

  setUp(() {
    repository = _MockRepository();
    cubit = SavePreviewMockupCubit(
      create: CreatePreviewMockup(repository),
      update: UpdatePreviewMockup(repository),
      replaceImage: ReplacePreviewMockupImage(repository),
      delete: DeletePreviewMockup(repository),
    );
  });

  tearDown(() => cubit.close());

  test('a new item is created with its image and the image is not replaced again', () async {
    // Arrange
    when(() => repository.create(any(), any())).thenAnswer((_) async => Right(saved));

    // Act
    await cubit.submit(data: data, image: image);

    // Assert
    expect(cubit.state, SavePreviewMockupState.success(saved));
    verify(() => repository.create(data, image)).called(1);
    verifyNever(() => repository.replaceImage(any(), any()));
    verifyNever(() => repository.update(any(), any()));
  });

  test('a new item without an image is refused before any call', () async {
    // Act
    await cubit.submit(data: data);

    // Assert
    expect(cubit.state, isA<SavePreviewMockupFailure>());
    verifyZeroInteractions(repository);
  });

  test('editing with a new image updates, then replaces the image', () async {
    // Arrange
    when(() => repository.update(1, any())).thenAnswer((_) async => Right(saved));
    when(() => repository.replaceImage(1, any())).thenAnswer((_) async => Right(saved));

    // Act
    await cubit.submit(id: 1, data: data, image: image);

    // Assert
    expect(cubit.state, SavePreviewMockupState.success(saved));
    verifyInOrder([() => repository.update(1, data), () => repository.replaceImage(1, image)]);
  });

  test('fields saved but the photo failed is its own state, carrying what was stored', () async {
    // Arrange
    const offline = Failure.network(message: 'لا اتصال');
    when(() => repository.update(1, any())).thenAnswer((_) async => Right(saved));
    when(() => repository.replaceImage(1, any())).thenAnswer((_) async => const Left(offline));

    // Act
    await cubit.submit(id: 1, data: data, image: image);

    // Assert
    expect(cubit.state, SavePreviewMockupState.imageFailed(saved, offline));
  });

  test('editing without a new image only updates', () async {
    // Arrange
    when(() => repository.update(1, any())).thenAnswer((_) async => Right(saved));

    // Act
    await cubit.submit(id: 1, data: data);

    // Assert
    expect(cubit.state, SavePreviewMockupState.success(saved));
    verifyNever(() => repository.replaceImage(any(), any()));
  });

  test('a failed update does not send the image', () async {
    // Arrange
    when(
      () => repository.update(1, any()),
    ).thenAnswer((_) async => const Left(Failure.network(message: 'لا اتصال')));

    // Act
    await cubit.submit(id: 1, data: data, image: image);

    // Assert
    expect(cubit.state, isA<SavePreviewMockupFailure>());
    verifyNever(() => repository.replaceImage(any(), any()));
  });

  test('server field errors are readable by field name', () async {
    // Arrange
    when(() => repository.create(any(), any())).thenAnswer(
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

    // Act
    await cubit.submit(data: data, image: image);

    // Assert
    expect(cubit.state.fieldError('name'), 'يوجد صنف بهذا الاسم');
    expect(cubit.state.fieldError('width_cm'), isNull);
  });

  test('delete answers deleted', () async {
    // Arrange
    when(() => repository.delete(1)).thenAnswer((_) async => const Right('تم'));

    // Act
    await cubit.remove(1);

    // Assert
    expect(cubit.state, const SavePreviewMockupState.deleted());
  });
}
