import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/repositories/print_schedule_repository.dart';

/// The active schedule, or null when there is none.
class GetActivePrintSchedule {
  const GetActivePrintSchedule(this._repository);

  final PrintScheduleRepository _repository;

  Future<Either<Failure, PrintSchedule?>> call() => _repository.getActive();
}

/// One schedule with its entries.
class GetPrintSchedule {
  const GetPrintSchedule(this._repository);

  final PrintScheduleRepository _repository;

  Future<Either<Failure, PrintSchedule>> call(int id) => _repository.get(id);
}

/// One page of closed schedules.
class GetPastPrintSchedules {
  const GetPastPrintSchedules(this._repository);

  final PrintScheduleRepository _repository;

  Future<Either<Failure, Paginated<PrintSchedule>>> call({int page = 1}) =>
      _repository.getPast(page: page);
}

/// One page of orders that could join the schedule.
class GetPrintScheduleCandidates {
  const GetPrintScheduleCandidates(this._repository);

  final PrintScheduleRepository _repository;

  Future<Either<Failure, Paginated<Order>>> call({
    List<OrderStatus> statuses = const <OrderStatus>[],
    String? search,
    int page = 1,
  }) => _repository.getCandidates(statuses: statuses, search: search, page: page);
}

/// Opens the schedule with the chosen orders, in the order given.
class CreatePrintSchedule {
  const CreatePrintSchedule(this._repository);

  final PrintScheduleRepository _repository;

  Future<Either<Failure, PrintSchedule>> call(List<int> orderIds) => _repository.create(orderIds);
}

/// Appends orders to the active schedule.
class AddOrdersToPrintSchedule {
  const AddOrdersToPrintSchedule(this._repository);

  final PrintScheduleRepository _repository;

  Future<Either<Failure, PrintSchedule>> call(int id, int version, List<int> orderIds) =>
      _repository.add(id, version, orderIds);
}

/// Takes one entry out of the active schedule.
class RemovePrintScheduleEntry {
  const RemovePrintScheduleEntry(this._repository);

  final PrintScheduleRepository _repository;

  Future<Either<Failure, PrintSchedule>> call(int id, int version, int entryId) =>
      _repository.remove(id, version, entryId);
}

/// Saves the entries' new sequence.
class ReorderPrintSchedule {
  const ReorderPrintSchedule(this._repository);

  final PrintScheduleRepository _repository;

  Future<Either<Failure, PrintSchedule>> call(int id, int version, List<int> entryIds) =>
      _repository.reorder(id, version, entryIds);
}

/// Closes the schedule and opens the next with its unfinished orders.
class RollOverPrintSchedule {
  const RollOverPrintSchedule(this._repository);

  final PrintScheduleRepository _repository;

  Future<Either<Failure, PrintSchedule>> call(int id, int version, List<int> orderIds) =>
      _repository.rollOver(id, version, orderIds);
}

/// Closes the schedule, freezing its figures.
class ClosePrintSchedule {
  const ClosePrintSchedule(this._repository);

  final PrintScheduleRepository _repository;

  Future<Either<Failure, PrintSchedule>> call(int id, int version) =>
      _repository.close(id, version);
}

/// A signal that the schedule changed; the screen refetches.
class WatchPrintSchedule {
  const WatchPrintSchedule(this._repository);

  final PrintScheduleRepository _repository;

  Stream<void> call() => _repository.watch();
}

/// Fires when the live connection comes back, so a screen can refetch what it missed.
class PrintScheduleLiveResumed {
  const PrintScheduleLiveResumed(this._repository);

  final PrintScheduleRepository _repository;

  Stream<void> call() => _repository.liveResumed;
}
