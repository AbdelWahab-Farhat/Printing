import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';

/// «متابعة العملاء» on the server.
abstract interface class FollowupRepository {
  Future<Either<Failure, FollowupToday>> today({int? assigneeId});

  /// Records an outcome — on [taskId] when given, else from the customer page.
  Future<Either<Failure, void>> record({
    required int customerId,
    required FollowupOutcome outcome,
    int? taskId,
    String? note,
    DateTime? callbackOn,
    int? orderId,
  });

  /// The orders «تم إنشاء طلب» may name for this customer.
  Future<Either<Failure, List<FollowupLinkableOrder>>> linkableOrders(
    int customerId,
  );

  /// «لوحة المتابعة» for a period, optionally for one employee.
  Future<Either<Failure, FollowupBoard>> board({
    required DateTime from,
    required DateTime to,
    int? userId,
  });

  /// The attempts behind a board number, newest first, a page at a time.
  Future<Either<Failure, Paginated<FollowupAttempt>>> boardAttempts(
    FollowupAttemptsFilter filter, {
    required int page,
  });

  /// Moves one open task onto another worker.
  Future<Either<Failure, void>> reassignOne({
    required int taskId,
    required int toUserId,
  });

  Future<Either<Failure, FollowupLog>> log(int customerId);

  Future<Either<Failure, bool>> setOptOut(
    int customerId, {
    required bool optOut,
  });

  Future<Either<Failure, FollowupSettings>> settings();

  Future<Either<Failure, FollowupSettings>> updateSettings(
    Map<String, Object> values,
  );

  Future<Either<Failure, List<FollowupWorker>>> workers();

  /// Returns how many tasks moved.
  ///
  /// Only [taskIds] when given; every open task of the employee when null.
  Future<Either<Failure, int>> reassignAll({
    required int fromUserId,
    required int toUserId,
    List<int>? taskIds,
  });

  /// Every open task of one employee — late, today's and callbacks ahead — to choose which move.
  Future<Either<Failure, List<FollowupTask>>> openTasksOf(int userId);
}
