import 'dart:async';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_cubit.dart';
import 'package:dayaa/features/print_schedule/usecases/print_schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetActive extends Mock implements GetActivePrintSchedule {}

class _MockGet extends Mock implements GetPrintSchedule {}

class _MockWatch extends Mock implements WatchPrintSchedule {}

class _MockResumed extends Mock implements PrintScheduleLiveResumed {}

class _MockRemove extends Mock implements RemovePrintScheduleEntry {}

class _MockReorder extends Mock implements ReorderPrintSchedule {}

class _MockRollOver extends Mock implements RollOverPrintSchedule {}

class _MockClose extends Mock implements ClosePrintSchedule {}

PrintSchedule _schedule({
  List<int> entryIds = const [1, 2],
  int version = 1,
  Set<int> completed = const {},
  int id = 5,
  PrintScheduleStatus status = PrintScheduleStatus.active,
}) => PrintSchedule(
  id: id,
  number: 12,
  status: status,
  version: version,
  figures: const PrintScheduleFigures(
    ordersTotal: 2,
    ordersCompleted: 1,
    ordersRemaining: 1,
    ordersPercent: 50,
    bagsTotal: '300.000',
    bagsPrinted: '100.000',
    bagsRemaining: '200.000',
    bagsPercent: 33,
    kilosTotal: '0.000',
    kilosPrinted: '0.000',
  ),
  entries: [
    for (final (index, id) in entryIds.indexed)
      PrintScheduleEntry(
        id: id,
        position: index + 1,
        orderId: id * 10,
        completed: completed.contains(id),
      ),
  ],
);

/// The Cubit alone, with the live signals driven by hand.
///
/// Arrange - Act - Assert throughout.
void main() {
  late _MockGetActive getActive;
  late _MockGet get;
  late _MockWatch watch;
  late _MockResumed resumed;
  late StreamController<void> signals;
  late StreamController<void> resumes;
  late _MockRemove remove;
  late _MockReorder reorder;
  late _MockRollOver rollOver;
  late _MockClose closeUc;

  PrintScheduleCubit build({int? id}) => PrintScheduleCubit(
    id: id,
    getActive: getActive,
    getSchedule: get,
    watch: watch,
    liveResumed: resumed,
    removeEntry: remove,
    reorder: reorder,
    rollOverSchedule: rollOver,
    closeSchedule: closeUc,
  );

  setUp(() {
    getActive = _MockGetActive();
    get = _MockGet();
    watch = _MockWatch();
    resumed = _MockResumed();
    remove = _MockRemove();
    reorder = _MockReorder();
    rollOver = _MockRollOver();
    closeUc = _MockClose();
    signals = StreamController<void>.broadcast();
    resumes = StreamController<void>.broadcast();
    when(() => watch()).thenAnswer((_) => signals.stream);
    when(() => resumed()).thenAnswer((_) => resumes.stream);
  });

  tearDown(() async {
    await signals.close();
    await resumes.close();
  });

  test('load shows entries in position order', () async {
    // Arrange
    when(() => getActive()).thenAnswer((_) async => Right(_schedule(entryIds: [7, 3, 9])));
    final cubit = build();

    // Act
    await cubit.load();

    // Assert
    final state = cubit.state as PrintScheduleLoaded;
    expect(state.schedule.entries.map((e) => e.id), [7, 3, 9]);
    expect(state.schedule.entries.map((e) => e.position), [1, 2, 3]);
    expect(state.managing, isFalse);
    expect(state.saving, isFalse);
    await cubit.close();
  });

  test('a schedule id reads that schedule, not the active one', () async {
    // Arrange
    when(() => get(9)).thenAnswer((_) async => Right(_schedule()));
    final cubit = build(id: 9);

    // Act
    await cubit.load();

    // Assert
    expect(cubit.state, isA<PrintScheduleLoaded>());
    verifyNever(() => getActive());
    await cubit.close();
  });

  test('no active schedule shows the empty state', () async {
    // Arrange
    when(() => getActive()).thenAnswer((_) async => const Right<Failure, PrintSchedule?>(null));
    final cubit = build();

    // Act
    await cubit.load();

    // Assert
    expect(cubit.state, isA<PrintScheduleEmpty>());
    await cubit.close();
  });

  test('a refused read shows the failure', () async {
    // Arrange
    when(() => getActive()).thenAnswer((_) async => const Left(Failure.network(message: 'تعذر')));
    final cubit = build();

    // Act
    await cubit.load();

    // Assert
    expect(cubit.state, isA<PrintScheduleFailure>());
    await cubit.close();
  });

  test('a realtime signal refetches without a loading flash', () async {
    // Arrange
    var calls = 0;
    when(() => getActive()).thenAnswer(
      (_) async => Right(_schedule(entryIds: calls++ == 0 ? [1, 2] : [1, 2, 3], version: calls)),
    );
    final cubit = build();
    await cubit.load();
    final seen = <PrintScheduleState>[];
    final sub = cubit.stream.listen(seen.add);

    // Act
    signals.add(null);
    await pumpEventQueue();

    // Assert
    expect(seen, isNotEmpty);
    expect(seen.any((s) => s is PrintScheduleLoading), isFalse);
    expect((cubit.state as PrintScheduleLoaded).schedule.entries, hasLength(3));
    await sub.cancel();
    await cubit.close();
  });

  test('resume refetches', () async {
    // Arrange
    when(() => getActive()).thenAnswer((_) async => Right(_schedule()));
    final cubit = build();
    await cubit.load();
    clearInteractions(getActive);

    // Act
    resumes.add(null);
    await pumpEventQueue();

    // Assert
    verify(() => getActive()).called(1);
    await cubit.close();
  });

  test('a failed silent refresh keeps the list on screen', () async {
    // Arrange
    var calls = 0;
    when(() => getActive()).thenAnswer(
      (_) async => calls++ == 0 ? Right(_schedule()) : const Left(Failure.network(message: 'تعذر')),
    );
    final cubit = build();
    await cubit.load();

    // Act
    await cubit.refresh();

    // Assert
    expect(cubit.state, isA<PrintScheduleLoaded>());
    await cubit.close();
  });

  test('toggle folds and unfolds locally, and a refresh keeps the unfolded set', () async {
    // Arrange
    when(() => getActive()).thenAnswer((_) async => Right(_schedule()));
    final cubit = build();
    await cubit.load();

    // Act / Assert
    cubit.toggle(2);
    expect((cubit.state as PrintScheduleLoaded).unfolded, {2});
    await cubit.refresh();
    expect((cubit.state as PrintScheduleLoaded).unfolded, {2});
    cubit.toggle(2);
    expect((cubit.state as PrintScheduleLoaded).unfolded, isEmpty);
    verify(() => getActive()).called(2);
    await cubit.close();
  });

  test('close cancels both subscriptions', () async {
    // Arrange
    when(() => getActive()).thenAnswer((_) async => Right(_schedule()));
    final cubit = build();
    await cubit.load();
    await cubit.close();
    clearInteractions(getActive);

    // Act
    signals.add(null);
    resumes.add(null);
    await pumpEventQueue();

    // Assert
    expect(signals.hasListener, isFalse);
    expect(resumes.hasListener, isFalse);
    verifyNever(() => getActive());
  });

  group('tabs', () {
    List<int> idsIn(PrintScheduleCubit cubit, PrintScheduleTab tab) =>
        (cubit.state as PrintScheduleLoaded).schedule.entriesOf(tab).map((e) => e.id).toList();

    test('opens on in progress, and choosing a tab sends nothing', () async {
      // Arrange
      when(() => getActive()).thenAnswer((_) async => Right(_schedule(completed: {1})));
      final cubit = build();
      await cubit.load();
      expect((cubit.state as PrintScheduleLoaded).tab, PrintScheduleTab.inProgress);

      // Act
      cubit.selectTab(PrintScheduleTab.done);
      await pumpEventQueue();

      // Assert
      expect((cubit.state as PrintScheduleLoaded).tab, PrintScheduleTab.done);
      verify(() => getActive()).called(1);
      await cubit.close();
    });

    test('an order finishing on a live signal changes list and leaves the reader there', () async {
      // Arrange
      when(
        () => getActive(),
      ).thenAnswer((_) async => Right(_schedule(entryIds: [1, 2, 3], completed: {1})));
      final cubit = build();
      await cubit.load();
      cubit.selectTab(PrintScheduleTab.done);
      when(
        () => getActive(),
      ).thenAnswer((_) async => Right(_schedule(entryIds: [1, 2, 3], completed: {1, 2})));

      // Act
      signals.add(null);
      await pumpEventQueue();

      // Assert
      expect((cubit.state as PrintScheduleLoaded).tab, PrintScheduleTab.done);
      expect(idsIn(cubit, PrintScheduleTab.done), [1, 2]);
      expect(idsIn(cubit, PrintScheduleTab.inProgress), [3]);
      await cubit.close();
    });

    test('a new schedule opened by somebody else is read from in progress', () async {
      // Arrange
      when(() => getActive()).thenAnswer((_) async => Right(_schedule(completed: {1})));
      final cubit = build();
      await cubit.load();
      cubit.selectTab(PrintScheduleTab.done);
      when(() => getActive()).thenAnswer((_) async => Right(_schedule(entryIds: [11], id: 6)));

      // Act
      signals.add(null);
      await pumpEventQueue();

      // Assert
      final state = cubit.state as PrintScheduleLoaded;
      expect(state.schedule.id, 6);
      expect(state.tab, PrintScheduleTab.inProgress);
      await cubit.close();
    });
  });

  group('manage mode', () {
    const stale = Failure.server(message: 'الجدول تغيّر، أعد التحميل', statusCode: 409);

    Future<PrintScheduleCubit> loaded({PrintSchedule? schedule}) async {
      when(() => getActive()).thenAnswer((_) async => Right(schedule ?? _schedule()));
      final cubit = build();
      await cubit.load();
      return cubit;
    }

    List<int> ids(PrintScheduleCubit cubit) =>
        (cubit.state as PrintScheduleLoaded).schedule.entries.map((e) => e.id).toList();

    test('toggleManaging flips the flag', () async {
      // Arrange
      final cubit = await loaded();

      // Act
      cubit.toggleManaging();

      // Assert
      expect((cubit.state as PrintScheduleLoaded).managing, isTrue);
      cubit.toggleManaging();
      expect((cubit.state as PrintScheduleLoaded).managing, isFalse);
      await cubit.close();
    });

    test('managing is for in progress: it goes there, and leaving it ends managing', () async {
      // Arrange
      final cubit = await loaded(schedule: _schedule(completed: {1}));
      cubit.selectTab(PrintScheduleTab.done);

      // Act - Assert
      cubit.toggleManaging();
      expect((cubit.state as PrintScheduleLoaded).tab, PrintScheduleTab.inProgress);
      expect((cubit.state as PrintScheduleLoaded).managing, isTrue);

      cubit.selectTab(PrintScheduleTab.done);
      expect((cubit.state as PrintScheduleLoaded).managing, isFalse);
      await cubit.close();
    });

    test('move among incomplete keeps completed indices', () async {
      // Arrange: [A✓, B, C, D✓, E]
      final cubit = await loaded(
        schedule: _schedule(entryIds: [1, 2, 3, 4, 5], completed: {1, 4}, version: 3),
      );
      when(() => reorder(5, 3, [1, 5, 2, 4, 3])).thenAnswer(
        (_) async => Right(_schedule(entryIds: [1, 5, 2, 4, 3], completed: {1, 4}, version: 4)),
      );

      // Act: E, third of the in-progress list [B, C, E], dropped first
      final result = await cubit.move(2, 0);

      // Assert
      expect(result!.isRight(), isTrue);
      verify(() => reorder(5, 3, [1, 5, 2, 4, 3])).called(1);
      final state = cubit.state as PrintScheduleLoaded;
      expect(ids(cubit), [1, 5, 2, 4, 3]);
      final inProgress = state.schedule.entriesOf(PrintScheduleTab.inProgress);
      expect(inProgress.map((e) => e.id), [5, 2, 3]);
      expect(inProgress.map((e) => e.position), [2, 3, 5]);
      expect(state.schedule.version, 4);
      expect(state.saving, isFalse);
      await cubit.close();
    });

    test('move applies optimistically, with positions renumbered', () async {
      // Arrange
      final cubit = await loaded(schedule: _schedule(entryIds: [1, 2, 3]));
      final gate = Completer<Either<Failure, PrintSchedule>>();
      when(() => reorder(5, 1, [2, 1, 3])).thenAnswer((_) => gate.future);

      // Act
      final pending = cubit.move(0, 1);

      // Assert: on screen before the server answers
      final state = cubit.state as PrintScheduleLoaded;
      expect(ids(cubit), [2, 1, 3]);
      expect(state.schedule.entries.map((e) => e.position), [1, 2, 3]);
      expect(state.saving, isTrue);
      gate.complete(Right(_schedule(entryIds: [2, 1, 3], version: 2)));
      await pending;
      await cubit.close();
    });

    test('an index outside the in-progress list does nothing', () async {
      // Arrange
      final cubit = await loaded(
        schedule: _schedule(entryIds: [1, 2, 3], completed: {1}),
      );

      // Act
      final result = await cubit.move(0, 2);

      // Assert
      expect(result, isNull);
      expect(ids(cubit), [1, 2, 3]);
      verifyNever(() => reorder(any(), any(), any()));
      await cubit.close();
    });

    test('failed reorder restores the previous sequence', () async {
      // Arrange
      final cubit = await loaded(schedule: _schedule(entryIds: [1, 2, 3]));
      when(
        () => reorder(5, 1, [2, 1, 3]),
      ).thenAnswer((_) async => const Left(Failure.network(message: 'تعذر')));

      // Act
      final result = await cubit.move(0, 1);

      // Assert
      expect(result!.isLeft(), isTrue);
      final state = cubit.state as PrintScheduleLoaded;
      expect(ids(cubit), [1, 2, 3]);
      expect(state.schedule.entries.map((e) => e.position), [1, 2, 3]);
      expect(state.saving, isFalse);
      await cubit.close();
    });

    test('409 refreshes', () async {
      // Arrange
      final cubit = await loaded(schedule: _schedule(entryIds: [1, 2, 3]));
      when(() => reorder(5, 1, [2, 1, 3])).thenAnswer((_) async => const Left(stale));
      when(
        () => getActive(),
      ).thenAnswer((_) async => Right(_schedule(entryIds: [3, 2, 1], version: 7)));

      // Act
      final result = await cubit.move(0, 1);

      // Assert
      expect(result!.fold((f) => f.message, (_) => ''), 'الجدول تغيّر، أعد التحميل');
      expect(ids(cubit), [3, 2, 1]);
      expect((cubit.state as PrintScheduleLoaded).schedule.version, 7);
      await cubit.close();
    });

    test('a write is ignored while another is saving', () async {
      // Arrange
      final cubit = await loaded(schedule: _schedule(entryIds: [1, 2, 3]));
      final gate = Completer<Either<Failure, PrintSchedule>>();
      when(() => reorder(5, 1, [2, 1, 3])).thenAnswer((_) => gate.future);
      final pending = cubit.move(0, 1);

      // Act
      final second = await cubit.remove(3);

      // Assert
      expect(second, isNull);
      verifyNever(() => remove(any(), any(), any()));
      gate.complete(Right(_schedule(entryIds: [2, 1, 3], version: 2)));
      await pending;
      await cubit.close();
    });

    test('remove sends the entry and shows the schedule the server returns', () async {
      // Arrange
      final cubit = await loaded(schedule: _schedule(entryIds: [1, 2, 3], version: 2));
      when(
        () => remove(5, 2, 2),
      ).thenAnswer((_) async => Right(_schedule(entryIds: [1, 3], version: 3)));

      // Act
      final result = await cubit.remove(2);

      // Assert
      expect(result!.isRight(), isTrue);
      expect(ids(cubit), [1, 3]);
      await cubit.close();
    });

    test('a refused remove keeps the list, and a 409 refreshes', () async {
      // Arrange
      final cubit = await loaded(schedule: _schedule(entryIds: [1, 2, 3]));
      when(() => remove(5, 1, 2)).thenAnswer((_) async => const Left(stale));
      when(
        () => getActive(),
      ).thenAnswer((_) async => Right(_schedule(entryIds: [1, 3], version: 4)));

      // Act
      final result = await cubit.remove(2);

      // Assert
      expect(result!.isLeft(), isTrue);
      expect(ids(cubit), [1, 3]);
      await cubit.close();
    });

    test('roll-over replaces the screen with the new schedule', () async {
      // Arrange
      final cubit = await loaded(schedule: _schedule(entryIds: [1, 2], version: 2));
      cubit.toggle(1);
      cubit.selectTab(PrintScheduleTab.done);
      when(
        () => rollOver(5, 2, <int>[]),
      ).thenAnswer((_) async => Right(_schedule(entryIds: [11, 12], id: 6, version: 1)));

      // Act
      final result = await cubit.rollOver();

      // Assert
      expect(result!.isRight(), isTrue);
      final state = cubit.state as PrintScheduleLoaded;
      expect(state.schedule.id, 6);
      expect(ids(cubit), [11, 12]);
      expect(state.unfolded, isEmpty);
      expect(state.managing, isFalse);
      expect(state.tab, PrintScheduleTab.inProgress);
      await cubit.close();
    });

    test('a signal after a roll-over in id mode keeps the new schedule on screen', () async {
      // Arrange: the screen was opened on schedule 5 by id, then rolled over into schedule 6.
      // Schedule 5 reads back as closed once rolled over, so a refetch of it would flip the
      // screen back.
      when(() => get(5)).thenAnswer((_) async => Right(_schedule(entryIds: [1, 2], version: 2)));
      when(
        () => get(6),
      ).thenAnswer((_) async => Right(_schedule(entryIds: [11, 12], id: 6, version: 1)));
      when(
        () => rollOver(5, 2, <int>[]),
      ).thenAnswer((_) async => Right(_schedule(entryIds: [11, 12], id: 6, version: 1)));
      final cubit = build(id: 5);
      await cubit.load();
      await cubit.rollOver();
      when(() => get(5)).thenAnswer(
        (_) async =>
            Right(_schedule(entryIds: [1, 2], version: 3, status: PrintScheduleStatus.closed)),
      );

      // Act
      signals.add(null);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      // Assert: the signal re-read the new schedule, never the old closed one.
      final state = cubit.state as PrintScheduleLoaded;
      expect(state.schedule.id, 6);
      expect(ids(cubit), [11, 12]);
      verify(() => get(6)).called(greaterThanOrEqualTo(1));
      await cubit.close();
    });

    test(
      'close leaves the no-active-schedule screen when the server returns a closed one',
      () async {
        // Arrange
        final cubit = await loaded(schedule: _schedule(version: 2));
        when(
          () => closeUc(5, 2),
        ).thenAnswer((_) async => Right(_schedule(version: 3, status: PrintScheduleStatus.closed)));

        // Act
        final result = await cubit.closeSchedule();

        // Assert
        expect(result!.isRight(), isTrue);
        expect(cubit.state, isA<PrintScheduleEmpty>());
        await cubit.close();
      },
    );

    test('a 409 on close refreshes', () async {
      // Arrange
      final cubit = await loaded(schedule: _schedule(version: 2));
      when(() => closeUc(5, 2)).thenAnswer((_) async => const Left(stale));
      when(() => getActive()).thenAnswer((_) async => Right(_schedule(version: 5)));

      // Act
      await cubit.closeSchedule();

      // Assert
      expect((cubit.state as PrintScheduleLoaded).schedule.version, 5);
      await cubit.close();
    });

    test('a failed signal refresh over the empty state keeps it', () async {
      // Arrange
      when(() => getActive()).thenAnswer((_) async => const Right<Failure, PrintSchedule?>(null));
      final cubit = build();
      await cubit.load();
      when(() => getActive()).thenAnswer((_) async => const Left(Failure.network(message: 'تعذر')));

      // Act
      await cubit.refresh();

      // Assert
      expect(cubit.state, isA<PrintScheduleEmpty>());
      await cubit.close();
    });
  });
}
