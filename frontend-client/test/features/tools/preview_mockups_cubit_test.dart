import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dayaa_client/core/error/failure.dart';
import 'package:dayaa_client/features/tools/models/preview_mockup.dart';
import 'package:dayaa_client/features/tools/presentation/viewmodel/preview_mockups_cubit.dart';
import 'package:dayaa_client/features/tools/repositories/preview_mockup_repository.dart';
import 'package:dayaa_client/features/tools/usecases/get_preview_mockups.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

class _FakeRepository extends Fake implements PreviewMockupRepository {
  _FakeRepository(this.answer);

  Either<Failure, List<PreviewMockup>> answer;

  @override
  Future<Either<Failure, List<PreviewMockup>>> active() async => answer;
}

/// Arrange - Act - Assert throughout.
void main() {
  final items = [mockupFixture(), mockupFixture(id: 2, name: 'ورقي')];

  late _FakeRepository fake;

  PreviewMockupsCubit build(Either<Failure, List<PreviewMockup>> answer) {
    fake = _FakeRepository(answer);

    return PreviewMockupsCubit(GetPreviewMockups(fake));
  }

  blocTest<PreviewMockupsCubit, PreviewMockupsState>(
    'items arrive as loading then ready',
    build: () => build(Right(items)),
    act: (cubit) => cubit.load(),
    expect: () => [const PreviewMockupsState.loading(), PreviewMockupsState.ready(items)],
  );

  blocTest<PreviewMockupsCubit, PreviewMockupsState>(
    'a retry after a failure goes loading then ready',
    build: () => build(const Left(Failure.network(message: 'لا اتصال'))),
    act: (cubit) async {
      await cubit.load();
      fake.answer = Right(items);
      await cubit.load();
    },
    expect: () => [
      const PreviewMockupsState.loading(),
      const PreviewMockupsState.failed(Failure.network(message: 'لا اتصال')),
      const PreviewMockupsState.loading(),
      PreviewMockupsState.ready(items),
    ],
  );

  blocTest<PreviewMockupsCubit, PreviewMockupsState>(
    'no items is empty, not ready',
    build: () => build(const Right([])),
    act: (cubit) => cubit.load(),
    expect: () => [const PreviewMockupsState.loading(), const PreviewMockupsState.empty()],
  );

  blocTest<PreviewMockupsCubit, PreviewMockupsState>(
    'a failure is carried to the state',
    build: () => build(const Left(Failure.network(message: 'لا اتصال'))),
    act: (cubit) => cubit.load(),
    expect: () => [
      const PreviewMockupsState.loading(),
      const PreviewMockupsState.failed(Failure.network(message: 'لا اتصال')),
    ],
  );

  test('a failing reload over a ready list keeps it and reports the failure as an event', () async {
    // Arrange
    final cubit = build(Right(items));
    await cubit.load();
    final states = <PreviewMockupsState>[];
    final failures = <Failure>[];
    final stateSub = cubit.stream.listen(states.add);
    final failureSub = cubit.reloadFailures.listen(failures.add);

    // Act
    fake.answer = const Left(Failure.network(message: 'لا اتصال'));
    await cubit.load();
    await Future<void>.delayed(Duration.zero);

    // Assert
    expect(states, isEmpty);
    expect(cubit.state, PreviewMockupsState.ready(items));
    expect(failures, [const Failure.network(message: 'لا اتصال')]);

    await stateSub.cancel();
    await failureSub.cancel();
    await cubit.close();
  });

  test('an empty reload over a ready list shows the empty state', () async {
    // Arrange
    final cubit = build(Right(items));
    await cubit.load();

    // Act
    fake.answer = const Right([]);
    await cubit.load();

    // Assert
    expect(cubit.state, const PreviewMockupsState.empty());
    await cubit.close();
  });
}
