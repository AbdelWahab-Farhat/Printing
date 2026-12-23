import 'dart:async';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_pick_cubit.dart';
import 'package:dayaa/features/print_schedule/usecases/print_schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCandidates extends Mock implements GetPrintScheduleCandidates {}

class _MockActive extends Mock implements GetActivePrintSchedule {}

class _MockCreate extends Mock implements CreatePrintSchedule {}

class _MockAdd extends Mock implements AddOrdersToPrintSchedule {}

class _MockRollOver extends Mock implements RollOverPrintSchedule {}

Order _order(int id) => Order(
  id: id,
  code: 'INV-$id',
  status: OrderStatus.readyToPrint,
  statusLabel: 'جاهزة للطباعة',
  isFinal: false,
  customerId: 10,
  cityId: 1,
  designSource: 'customer',
  cityName: 'طرابلس',
  fulfilmentTypeLabel: 'توصيل',
  isOfficePickup: false,
  designSourceLabel: 'من الزبون',
  itemsTotal: '110.00',
  designFee: '0.00',
  deliveryPrice: '15.00',
  discount: '0.00',
  grandTotal: '125.00',
);

PrintSchedule _schedule({int version = 3, List<PrintScheduleEntry> entries = const []}) =>
    PrintSchedule(
      id: 5,
      number: 12,
      status: PrintScheduleStatus.active,
      version: version,
      figures: const PrintScheduleFigures(
        ordersTotal: 0,
        ordersCompleted: 0,
        ordersRemaining: 0,
        ordersPercent: 0,
        bagsTotal: '0.000',
        bagsPrinted: '0.000',
        bagsRemaining: '0.000',
        bagsPercent: 0,
        kilosTotal: '0.000',
        kilosPrinted: '0.000',
      ),
      entries: entries,
    );

Paginated<Order> _page(List<Order> orders) => Paginated<Order>(
  items: orders,
  meta: PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: orders.length),
);

/// The pick cubit: a paged candidate list, the selection, and the three writes.
///
/// Arrange - Act - Assert throughout.
void main() {
  late _MockCandidates candidates;
  late _MockActive getActive;
  late _MockCreate create;
  late _MockAdd add;
  late _MockRollOver rollOver;

  setUp(() {
    candidates = _MockCandidates();
    getActive = _MockActive();
    create = _MockCreate();
    add = _MockAdd();
    rollOver = _MockRollOver();

    when(
      () => candidates(
        statuses: any(named: 'statuses'),
        search: any(named: 'search'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async => Right(_page([_order(1), _order(2), _order(3)])));
  });

  PrintSchedulePickCubit build({PickSource source = PickSource.readyToPrint}) =>
      PrintSchedulePickCubit(
        source: source,
        getCandidates: candidates,
        getActive: getActive,
        create: create,
        add: add,
        rollOver: rollOver,
      );

  Future<PrintSchedulePickCubit> started({
    PrintSchedule? active,
    PickSource source = PickSource.readyToPrint,
  }) async {
    when(() => getActive()).thenAnswer((_) async => Right<Failure, PrintSchedule?>(active));
    final cubit = build(source: source);
    await cubit.start();

    return cubit;
  }

  test('the source decides which statuses are asked for', () async {
    // Arrange
    final fromReady = await started();
    final fromSchedule = await started(source: PickSource.schedule);

    // Assert
    verify(() => candidates(statuses: [OrderStatus.readyToPrint], search: null, page: 1)).called(1);
    verify(
      () => candidates(
        statuses: [OrderStatus.readyToPrint, OrderStatus.printing],
        search: null,
        page: 1,
      ),
    ).called(1);

    await fromReady.close();
    await fromSchedule.close();
  });

  test('toggle updates count', () async {
    // Arrange
    final cubit = await started();

    // Act / Assert
    cubit.toggle(_order(1));
    cubit.toggle(_order(2));
    expect(cubit.selection.value.count, 2);

    cubit.toggle(_order(1));
    expect(cubit.selection.value.selected, {2});

    await cubit.close();
  });

  test('create pops to the schedule only after the server answers', () async {
    // Arrange
    final answer = Completer<Either<Failure, PrintSchedule>>();
    when(() => create(any())).thenAnswer((_) => answer.future);
    final cubit = await started();
    cubit
      ..toggle(_order(2))
      ..toggle(_order(1));

    // Act
    final pending = cubit.submit(PickAction.create);
    await Future<void>.delayed(Duration.zero);

    // Assert: still in flight, nothing resolved, the button is busy.
    var resolved = false;
    unawaited(pending.then((_) => resolved = true));
    await Future<void>.delayed(Duration.zero);
    expect(resolved, isFalse);
    expect(cubit.selection.value.submitting, isTrue);

    answer.complete(Right(_schedule()));
    final result = await pending;

    expect(result.isRight(), isTrue);
    expect(cubit.selection.value.submitting, isFalse);
    verify(() => create([2, 1])).called(1);

    await cubit.close();
  });

  test('failure keeps the selection and shows the message', () async {
    // Arrange
    when(
      () => create(any()),
    ).thenAnswer((_) async => const Left(Failure.server(message: 'يوجد جدول نشط بالفعل')));
    final cubit = await started();
    cubit
      ..toggle(_order(1))
      ..toggle(_order(2));

    // Act
    final result = await cubit.submit(PickAction.create);

    // Assert
    expect(result.swap().toOption().toNullable()?.message, 'يوجد جدول نشط بالفعل');
    expect(cubit.selection.value.selected, {1, 2});
    expect(cubit.selection.value.submitting, isFalse);

    await cubit.close();
  });

  test('add sends the active schedule id and version', () async {
    // Arrange
    when(() => add(any(), any(), any())).thenAnswer((_) async => Right(_schedule(version: 4)));
    final cubit = await started(active: _schedule());
    cubit.toggle(_order(3));

    // Act
    final result = await cubit.submit(PickAction.add);

    // Assert
    expect(result.isRight(), isTrue);
    verify(() => add(5, 3, [3])).called(1);

    await cubit.close();
  });

  test('roll over sends the active schedule id, version and the selected orders', () async {
    // Arrange
    when(() => rollOver(any(), any(), any())).thenAnswer((_) async => Right(_schedule()));
    final cubit = await started(active: _schedule());
    cubit.toggle(_order(2));

    // Act
    await cubit.submit(PickAction.rollOver);

    // Assert
    verify(() => rollOver(5, 3, [2])).called(1);

    await cubit.close();
  });

  test('a stale version refreshes the active schedule and keeps the selection', () async {
    // Arrange
    when(
      () => add(any(), any(), any()),
    ).thenAnswer((_) async => const Left(Failure.server(message: 'تغيّر الجدول', statusCode: 409)));
    final cubit = await started(active: _schedule(version: 3));
    cubit.toggle(_order(1));
    when(
      () => getActive(),
    ).thenAnswer((_) async => Right<Failure, PrintSchedule?>(_schedule(version: 4)));

    // Act
    await cubit.submit(PickAction.add);

    // Assert
    expect(cubit.selection.value.active?.version, 4);
    expect(cubit.selection.value.selected, {1});

    await cubit.close();
  });

  test(
    'any refusal re-reads the active schedule, so the bar stops offering a stale button',
    () async {
      // Arrange: nothing active when the page opened; another admin then created one.
      when(() => create(any())).thenAnswer(
        (_) async => const Left(Failure.server(message: 'يوجد جدول نشط بالفعل', statusCode: 422)),
      );
      final cubit = await started();
      cubit.toggle(_order(1));
      when(() => getActive()).thenAnswer((_) async => Right<Failure, PrintSchedule?>(_schedule()));

      // Act
      await cubit.submit(PickAction.create);

      // Assert
      expect(cubit.selection.value.active?.id, 5);
      expect(cubit.selection.value.selected, {1});

      await cubit.close();
    },
  );

  test('a failed first read of the active schedule is recorded, and a retry recovers it', () async {
    // Arrange
    when(() => getActive()).thenAnswer(
      (_) async => const Left<Failure, PrintSchedule?>(Failure.network(message: 'لا اتصال')),
    );
    final cubit = build();
    await cubit.start();

    // Assert: unknown, with the reason kept.
    expect(cubit.selection.value.activeKnown, isFalse);
    expect(cubit.selection.value.activeFailure?.message, 'لا اتصال');

    // Act
    when(() => getActive()).thenAnswer((_) async => const Right<Failure, PrintSchedule?>(null));
    await cubit.loadActive();

    // Assert
    expect(cubit.selection.value.activeKnown, isTrue);
    expect(cubit.selection.value.activeFailure, isNull);

    await cubit.close();
  });

  test('reload reads both the list and the active schedule', () async {
    // Arrange
    final cubit = await started();
    clearInteractions(candidates);
    clearInteractions(getActive);

    // Act
    await cubit.reload();

    // Assert
    verify(() => getActive()).called(1);
    verify(() => candidates(statuses: any(named: 'statuses'), search: null, page: 1)).called(1);

    await cubit.close();
  });

  test('a write without an active schedule is refused locally', () async {
    // Arrange
    final cubit = await started();
    cubit.toggle(_order(1));

    // Act
    final result = await cubit.submit(PickAction.add);

    // Assert
    expect(result.isLeft(), isTrue);
    verifyNever(() => add(any(), any(), any()));

    await cubit.close();
  });

  test('submitting nothing sends nothing', () async {
    // Arrange
    final cubit = await started();

    // Act
    final result = await cubit.submit(PickAction.create);

    // Assert
    expect(result.isLeft(), isTrue);
    verifyNever(() => create(any()));

    await cubit.close();
  });

  test('roll over counts split the incomplete entries by whether they can be carried', () async {
    // Arrange
    PrintScheduleEntry entry(int id, OrderStatus status, {bool completed = false}) =>
        PrintScheduleEntry(id: id, position: id, orderId: id, status: status, completed: completed);
    final cubit = await started(
      active: _schedule(
        entries: [
          entry(1, OrderStatus.readyToPrint),
          entry(2, OrderStatus.printing),
          entry(3, OrderStatus.designing),
          entry(4, OrderStatus.delivered, completed: true),
        ],
      ),
    );

    // Assert
    expect(cubit.selection.value.carriedCount, 2);
    expect(cubit.selection.value.leftBehind.map((entry) => entry.id), [3]);

    await cubit.close();
  });
}
