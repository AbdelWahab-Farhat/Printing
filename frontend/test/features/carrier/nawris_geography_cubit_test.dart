import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/carrier/models/nawris_geography.dart';
import 'package:dayaa/features/carrier/presentation/viewmodel/nawris_geography_cubit.dart';
import 'package:dayaa/features/carrier/repositories/carrier_repository.dart';
import 'package:dayaa/features/carrier/usecases/nawris_geography.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCarrierRepository extends Mock implements CarrierRepository {}

Paginated<T> _page<T>(List<T> items) => Paginated<T>(
  items: items,
  meta: PageMeta(currentPage: 1, perPage: 50, lastPage: 1, total: items.length),
);

NawrisGeographyRun _run({
  int id = 1,
  String status = 'finished',
  bool dryRun = false,
  String? error,
  NawrisGeographyReport? report,
}) => NawrisGeographyRun(
  id: id,
  trigger: 'manual',
  dryRun: dryRun,
  status: status,
  startedAt: DateTime.utc(2026, 12, 3, 2),
  finishedAt: status == 'running' ? null : DateTime.utc(2026, 12, 3, 2, 1),
  error: error,
  report: report,
);

NawrisGeographyChange _change(
  int id, {
  String kind = 'region_missing',
  int cityId = 3,
  String status = 'pending',
}) => NawrisGeographyChange(
  id: id,
  kind: kind,
  kindLabel: kind,
  status: status,
  city: NamedRef(id: cityId, name: 'مدينة $cityId'),
  region: NamedRef(id: id, name: 'منطقة $id'),
  oldName: 'قديم',
  newName: 'جديد',
  detectedAt: DateTime.utc(2026, 12, 3),
);

void main() {
  late _MockCarrierRepository repository;

  NawrisGeographyCubit build({int maxPolls = 90}) => NawrisGeographyCubit(
    getRuns: GetNawrisGeographyRuns(repository),
    getRun: GetNawrisGeographyRun(repository),
    sync: SyncNawrisGeography(repository),
    getChanges: GetNawrisGeographyChanges(repository),
    approve: ApproveNawrisGeographyChange(repository),
    reject: RejectNawrisGeographyChange(repository),
    rejectNewAreas: RejectNawrisNewAreas(repository),
    pollInterval: Duration.zero,
    maxPolls: maxPolls,
  );

  void changesAre({
    List<NawrisGeographyChange> pending = const [],
    List<NawrisGeographyChange> applied = const [],
  }) {
    when(
      () => repository.geographyChanges(
        status: 'pending',
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    ).thenAnswer((_) async => Right(_page(pending)));
    when(
      () => repository.geographyChanges(
        status: 'applied',
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    ).thenAnswer((_) async => Right(_page(applied)));
  }

  void runsAre(List<NawrisGeographyRun> runs) {
    when(
      () => repository.geographyRuns(page: any(named: 'page')),
    ).thenAnswer((_) async => Right(_page(runs)));
  }

  setUp(() {
    repository = _MockCarrierRepository();
    runsAre([_run(id: 5)]);
    changesAre();
  });

  test('load takes the first non-dry run as the latest one', () async {
    // Arrange
    runsAre([_run(id: 9, dryRun: true), _run(id: 8), _run(id: 7)]);
    changesAre(pending: [_change(1)], applied: [_change(2, status: 'applied')]);
    final cubit = build();

    // Act
    await cubit.load();

    // Assert
    expect(cubit.state.latestRun?.id, 8);
    expect(cubit.state.pending.map((c) => c.id), [1]);
    expect(cubit.state.history.map((c) => c.id), [2]);
    expect(cubit.state.loading, isFalse);
    await cubit.close();
  });

  test('a dry run polls until finished and fills preview without reloading pending', () async {
    // Arrange
    const report = NawrisGeographyReport(
      findings: [NawrisGeographyFinding(kind: 'area_new', newName: 'س')],
    );
    when(
      () => repository.syncGeography(dryRun: true),
    ).thenAnswer((_) async => Right(_run(id: 11, status: 'running', dryRun: true)));
    var polls = 0;
    when(() => repository.geographyRun(11)).thenAnswer((_) async {
      polls++;
      return Right(
        polls < 3
            ? _run(id: 11, status: 'running', dryRun: true)
            : _run(id: 11, dryRun: true, report: report),
      );
    });
    final cubit = build();

    // Act
    await cubit.sync(dryRun: true);

    // Assert
    expect(polls, 3);
    expect(cubit.state.preview?.report?.findings, hasLength(1));
    expect(cubit.state.syncing, isFalse);
    verifyNever(
      () => repository.geographyChanges(
        status: 'pending',
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    );
    await cubit.close();
  });

  test('a failed run sets latestRun to failed and keeps the error', () async {
    // Arrange
    final failed = _run(id: 12, status: 'failed', error: 'تعذّر الاتصال بنورس');
    when(
      () => repository.syncGeography(dryRun: false),
    ).thenAnswer((_) async => Right(_run(id: 12, status: 'running')));
    when(() => repository.geographyRun(12)).thenAnswer((_) async => Right(failed));
    runsAre([failed]);
    final cubit = build();

    // Act
    await cubit.sync(dryRun: false);

    // Assert
    expect(cubit.state.latestRun?.status, 'failed');
    expect(cubit.state.error, 'تعذّر الاتصال بنورس');
    expect(cubit.state.syncing, isFalse);
    await cubit.close();
  });

  test('polling stops after the cap and says the sync is still going', () async {
    // Arrange
    when(
      () => repository.syncGeography(dryRun: false),
    ).thenAnswer((_) async => Right(_run(id: 13, status: 'running')));
    when(
      () => repository.geographyRun(13),
    ).thenAnswer((_) async => Right(_run(id: 13, status: 'running')));
    final cubit = build(maxPolls: 4);

    // Act
    await cubit.sync(dryRun: false);

    // Assert
    verify(() => repository.geographyRun(13)).called(4);
    expect(cubit.state.syncing, isFalse);
    expect(cubit.state.error, 'المزامنة ما زالت جارية — حدّث الصفحة لاحقاً');
    await cubit.close();
  });

  test('approve removes the row from pending and reloads history', () async {
    // Arrange
    changesAre(pending: [_change(1), _change(2)]);
    when(
      () => repository.approveGeographyChange(1, name: any(named: 'name')),
    ).thenAnswer((_) async => Right(_change(1, status: 'approved')));
    final cubit = build();
    await cubit.load();

    // Act
    await cubit.approve(1);

    // Assert
    expect(cubit.state.pending.map((c) => c.id), [2]);
    verify(() => repository.geographyChanges(status: 'applied', page: 1)).called(2);
    await cubit.close();
  });

  test('reject removes the row from pending', () async {
    // Arrange
    changesAre(pending: [_change(1), _change(2)]);
    when(
      () => repository.rejectGeographyChange(2),
    ).thenAnswer((_) async => Right(_change(2, status: 'rejected')));
    final cubit = build();
    await cubit.load();

    // Act
    await cubit.reject(2);

    // Assert
    expect(cubit.state.pending.map((c) => c.id), [1]);
    await cubit.close();
  });

  test('a refused approval keeps the row and shows the message', () async {
    // Arrange
    changesAre(pending: [_change(1)]);
    when(
      () => repository.approveGeographyChange(1, name: any(named: 'name')),
    ).thenAnswer((_) async => const Left(Failure.server(message: 'مرفوض')));
    final cubit = build();
    await cubit.load();

    // Act
    await cubit.approve(1);

    // Assert
    expect(cubit.state.pending, hasLength(1));
    expect(cubit.state.error, 'مرفوض');
    await cubit.close();
  });

  test('rejectNewAreas removes exactly that city new-area rows and reloads history', () async {
    // Arrange
    changesAre(
      pending: [
        _change(1, kind: 'area_new'),
        _change(2, kind: 'area_new'),
        _change(3, kind: 'area_new', cityId: 4),
        _change(4),
      ],
    );
    when(() => repository.rejectNewAreas(3)).thenAnswer((_) async => const Right(2));
    final cubit = build();
    await cubit.load();

    // Act
    await cubit.rejectNewAreas(3);

    // Assert
    expect(cubit.state.pending.map((c) => c.id), [3, 4]);
    verify(() => repository.geographyChanges(status: 'applied', page: 1)).called(2);
    await cubit.close();
  });

  test('load reads pending 100 at a time and keeps the server total', () async {
    // Arrange - the server holds 340 pending rows; only the first page is answered here.
    when(
      () => repository.geographyChanges(
        status: 'pending',
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    ).thenAnswer(
      (_) async => Right(
        Paginated<NawrisGeographyChange>(
          items: [_change(1), _change(2)],
          meta: const PageMeta(currentPage: 1, perPage: 100, lastPage: 1, total: 340),
        ),
      ),
    );
    final cubit = build();

    // Act
    await cubit.load();

    // Assert
    verify(() => repository.geographyChanges(status: 'pending', page: 1, perPage: 100)).called(1);
    expect(cubit.state.pendingTotal, 340);
    await cubit.close();
  });

  test('a decided row leaves the total one lower', () async {
    // Arrange
    changesAre(pending: [_change(1), _change(2)]);
    when(
      () => repository.rejectGeographyChange(1),
    ).thenAnswer((_) async => Right(_change(1, status: 'rejected')));
    final cubit = build();
    await cubit.load();

    // Act
    await cubit.reject(1);

    // Assert
    expect(cubit.state.pendingTotal, 1);
    await cubit.close();
  });

  test('an approval refused as already decided reloads pending without the stale row', () async {
    // Arrange - another admin decided row 1 meanwhile.
    var loads = 0;
    when(
      () => repository.geographyChanges(
        status: 'pending',
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    ).thenAnswer((_) async => Right(_page(loads++ == 0 ? [_change(1), _change(2)] : [_change(2)])));
    when(() => repository.approveGeographyChange(1, name: any(named: 'name'))).thenAnswer(
      (_) async => const Left(Failure.server(message: 'هذا التغيير حُسم من قبل', statusCode: 422)),
    );
    final cubit = build();
    await cubit.load();

    // Act
    await cubit.approve(1);

    // Assert
    expect(cubit.state.pending.map((c) => c.id), [2]);
    expect(cubit.state.pendingTotal, 1);
    expect(cubit.state.error, 'هذا التغيير حُسم من قبل');
    await cubit.close();
  });

  test('a rejection that never reached the server does not reload pending', () async {
    // Arrange
    changesAre(pending: [_change(1)]);
    when(
      () => repository.rejectGeographyChange(1),
    ).thenAnswer((_) async => const Left(Failure.network(message: 'لا اتصال')));
    final cubit = build();
    await cubit.load();

    // Act
    await cubit.reject(1);

    // Assert
    verify(
      () => repository.geographyChanges(
        status: 'pending',
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    ).called(1);
    expect(cubit.state.pending.map((c) => c.id), [1]);
    expect(cubit.state.error, 'لا اتصال');
    await cubit.close();
  });

  blocTest<NawrisGeographyCubit, NawrisGeographyState>(
    'a failed load shows the message and stops loading',
    setUp: () {
      when(
        () => repository.geographyRuns(page: any(named: 'page')),
      ).thenAnswer((_) async => const Left(Failure.network(message: 'لا اتصال')));
    },
    build: build,
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.state.error, 'لا اتصال');
      expect(cubit.state.loading, isFalse);
    },
  );
}
