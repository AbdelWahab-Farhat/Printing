// dartz exports an `Order` of its own; nothing here needs it.
import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';

/// What the app can ask of the server about the print schedule.
///
/// Every write carries the [version] the app last read; a stale one comes back as a
/// `ServerFailure` with `statusCode: 409`, and any other refusal as a 422 with its Arabic message.
abstract interface class PrintScheduleRepository {
  /// The active schedule, or `Right(null)` when there is none.
  Future<Either<Failure, PrintSchedule?>> getActive();

  Future<Either<Failure, PrintSchedule>> get(int id);

  /// Closed schedules, newest first. Managers only.
  Future<Either<Failure, Paginated<PrintSchedule>>> getPast({int page = 1});

  /// Orders that could be put on the schedule. An empty [statuses] means both schedulable ones.
  Future<Either<Failure, Paginated<Order>>> getCandidates({
    List<OrderStatus> statuses = const <OrderStatus>[],
    String? search,
    int page = 1,
  });

  Future<Either<Failure, PrintSchedule>> create(List<int> orderIds);

  Future<Either<Failure, PrintSchedule>> add(int id, int version, List<int> orderIds);

  Future<Either<Failure, PrintSchedule>> remove(int id, int version, int entryId);

  /// [entryIds] must be exactly the schedule's entries, in the new order.
  Future<Either<Failure, PrintSchedule>> reorder(int id, int version, List<int> entryIds);

  /// Closes [id] and opens the next schedule with the unfinished orders, then [orderIds].
  /// Answers with the new schedule.
  Future<Either<Failure, PrintSchedule>> rollOver(int id, int version, List<int> orderIds);

  Future<Either<Failure, PrintSchedule>> close(int id, int version);

  /// A signal that the schedule changed somewhere; the screen refetches.
  Stream<void> watch();

  /// Fires when the live connection comes back, so a screen can refetch what it missed.
  Stream<void> get liveResumed;
}
