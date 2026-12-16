import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/tools/models/new_preview_mockup.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/manage_preview_mockups_cubit.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';
import 'package:dayaa/features/tools/usecases/delete_preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/get_all_preview_mockups.dart';
import 'package:dayaa/features/tools/usecases/reorder_preview_mockups.dart';
import 'package:dayaa/features/tools/usecases/update_preview_mockup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'fixtures.dart';

class _MockRepository extends Mock implements PreviewMockupRepository {}

/// Arrange - Act - Assert throughout.
void main() {
  const offline = Failure.network(message: 'لا اتصال');

  late _MockRepository repository;
  late ManagePreviewMockupsCubit cubit;

  final a = mockupFixture(id: 1, name: 'أ');
  final b = mockupFixture(id: 2, name: 'ب');
  final c = mockupFixture(id: 3, name: 'ج');

  setUpAll(() => registerFallbackValue(const NewPreviewMockup()));

  setUp(() {
    repository = _MockRepository();
    cubit = ManagePreviewMockupsCubit(
      getAll: GetAllPreviewMockups(repository),
      update: UpdatePreviewMockup(repository),
      reorder: ReorderPreviewMockups(repository),
      delete: DeletePreviewMockup(repository),
    );
    when(() => repository.all()).thenAnswer((_) async => Right([a, b, c]));
  });

  tearDown(() => cubit.close());

  List<PreviewMockup> shown() => (cubit.state as ManagePreviewMockupsReady).mockups;

  test('load shows every item, then keeps the list when a reload fails', () async {
    // Act
    await cubit.load();
    when(() => repository.all()).thenAnswer((_) async => const Left(offline));
    final failure = await cubit.load();

    // Assert
    expect(failure, offline);
    expect(shown(), [a, b, c]);
  });

  test('a first load that fails is the failed state', () async {
    // Arrange
    when(() => repository.all()).thenAnswer((_) async => const Left(offline));

    // Act
    final failure = await cubit.load();

    // Assert
    expect(failure, isNull);
    expect(cubit.state, const ManagePreviewMockupsState.failed(offline));
  });

  test('switching off sends only is_active and keeps the server copy', () async {
    // Arrange
    await cubit.load();
    final off = b.copyWith(isActive: false);
    when(() => repository.update(2, any())).thenAnswer((_) async => Right(off));

    // Act
    final failure = await cubit.setActive(b, isActive: false);

    // Assert
    expect(failure, isNull);
    expect(shown()[1], off);
    final sent =
        verify(() => repository.update(2, captureAny())).captured.single as NewPreviewMockup;
    expect(sent.toJson(), {'is_active': 0});
  });

  test('a failed switch puts the item back and answers the failure', () async {
    // Arrange
    await cubit.load();
    when(() => repository.update(2, any())).thenAnswer((_) async => const Left(offline));

    // Act
    final failure = await cubit.setActive(b, isActive: false);

    // Assert
    expect(failure, offline);
    expect(shown()[1].isActive, isTrue);
  });

  test('a failed switch restores only that row', () async {
    // Arrange
    await cubit.load();
    when(() => repository.update(2, any())).thenAnswer((_) async {
      // Another row changes while this call is in flight.
      await cubit.setActive(c, isActive: false);

      return const Left(offline);
    });
    when(
      () => repository.update(3, any()),
    ).thenAnswer((_) async => Right(c.copyWith(isActive: false)));

    // Act
    await cubit.setActive(b, isActive: false);

    // Assert
    expect(shown()[1].isActive, isTrue);
    expect(shown()[2].isActive, isFalse);
  });

  test('reorder moves the item at once and sends every id in the new order', () async {
    // Arrange
    await cubit.load();
    when(() => repository.reorder(any())).thenAnswer((_) async => const Right('ok'));

    // Act
    final failure = await cubit.reorder(0, 2);

    // Assert
    expect(failure, isNull);
    expect(shown(), [b, c, a]);
    verify(() => repository.reorder([2, 3, 1])).called(1);
  });

  test('a failed reorder reloads the server order and answers the failure', () async {
    // Arrange
    await cubit.load();
    when(() => repository.reorder(any())).thenAnswer((_) async => const Left(offline));

    // Act
    final failure = await cubit.reorder(0, 2);

    // Assert
    expect(failure, offline);
    expect(shown(), [a, b, c]);
    verify(() => repository.all()).called(2);
  });

  test('delete removes the item from the list', () async {
    // Arrange
    await cubit.load();
    when(() => repository.delete(2)).thenAnswer((_) async => const Right('تم'));

    // Act
    final failure = await cubit.remove(b);

    // Assert
    expect(failure, isNull);
    expect(shown(), [a, c]);
  });

  test('a failed delete keeps the list', () async {
    // Arrange
    await cubit.load();
    when(() => repository.delete(2)).thenAnswer((_) async => const Left(offline));

    // Act
    final failure = await cubit.remove(b);

    // Assert
    expect(failure, offline);
    expect(shown(), [a, b, c]);
  });
}
