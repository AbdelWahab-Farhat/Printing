import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/api_endpoints.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/network/safe_request.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:dio/dio.dart';

class FollowupRepositoryImpl implements FollowupRepository {
  const FollowupRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Either<Failure, FollowupToday>> today({int? assigneeId}) {
    return safeRequest<FollowupToday>(
      () => _dio.get(
        FollowupEndpoints.today,
        queryParameters: {'assignee_id': ?assigneeId},
      ),
      parse: (data) => FollowupToday.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, void>> record({
    required int customerId,
    required FollowupOutcome outcome,
    int? taskId,
    String? note,
    DateTime? callbackOn,
    int? orderId,
  }) {
    final trimmed = note?.trim() ?? '';

    return safeRequest<void>(
      () => _dio.post(
        taskId != null
            ? FollowupEndpoints.attempts(taskId)
            : FollowupEndpoints.customerAttempts(customerId),
        data: <String, dynamic>{
          'outcome': outcome.wire,
          if (trimmed.isNotEmpty) 'note': trimmed,
          if (callbackOn != null) 'callback_on': _day(callbackOn),
          'order_id': ?orderId,
        },
      ),
      parse: (_) {},
    );
  }

  @override
  Future<Either<Failure, List<FollowupLinkableOrder>>> linkableOrders(
    int customerId,
  ) {
    return safeRequest<List<FollowupLinkableOrder>>(
      () => _dio.get(FollowupEndpoints.linkableOrders(customerId)),
      parse: (data) => [
        for (final order in data as List<dynamic>)
          FollowupLinkableOrder.fromJson(order as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<Either<Failure, FollowupBoard>> board({
    required DateTime from,
    required DateTime to,
    int? userId,
  }) {
    return safeRequest<FollowupBoard>(
      () => _dio.get(
        FollowupEndpoints.board,
        queryParameters: {
          'from': _day(from),
          'to': _day(to),
          'user_id': ?userId,
        },
      ),
      parse: (data) => FollowupBoard.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, Paginated<FollowupAttempt>>> boardAttempts(
    FollowupAttemptsFilter filter, {
    required int page,
  }) {
    return safePaginatedRequest<FollowupAttempt>(
      () => _dio.get(
        FollowupEndpoints.boardAttempts,
        queryParameters: {
          'from': _day(filter.from),
          'to': _day(filter.to),
          'scope': filter.scope.wire,
          'user_id': ?filter.userId,
          'outcome': ?filter.outcome,
          'page': page,
        },
      ),
      parseItem: FollowupAttempt.fromJson,
    );
  }

  @override
  Future<Either<Failure, void>> reassignOne({
    required int taskId,
    required int toUserId,
  }) {
    return safeRequest<void>(
      () => _dio.patch(
        FollowupEndpoints.assignee(taskId),
        data: {'assignee_id': toUserId},
      ),
      parse: (_) {},
    );
  }

  @override
  Future<Either<Failure, FollowupLog>> log(int customerId) {
    return safeRequest<FollowupLog>(
      () => _dio.get(FollowupEndpoints.customerLog(customerId)),
      parse: (data) => FollowupLog.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, bool>> setOptOut(
    int customerId, {
    required bool optOut,
  }) {
    return safeRequest<bool>(
      () => _dio.patch(
        FollowupEndpoints.optOut(customerId),
        data: {'opt_out': optOut},
      ),
      parse: (data) =>
          (data as Map<String, dynamic>)['marketing_opt_out'] as bool? ??
          optOut,
    );
  }

  @override
  Future<Either<Failure, FollowupSettings>> settings() {
    return safeRequest<FollowupSettings>(
      () => _dio.get(FollowupEndpoints.settings),
      parse: (data) => FollowupSettings.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, FollowupSettings>> updateSettings(
    Map<String, Object> values,
  ) {
    return safeRequest<FollowupSettings>(
      () => _dio.put(FollowupEndpoints.settings, data: values),
      parse: (data) => FollowupSettings.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, List<FollowupWorker>>> workers() {
    return safeRequest<List<FollowupWorker>>(
      () => _dio.get(FollowupEndpoints.workers),
      parse: (data) => [
        for (final worker in data as List<dynamic>)
          FollowupWorker.fromJson(worker as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<Either<Failure, int>> reassignAll({
    required int fromUserId,
    required int toUserId,
    List<int>? taskIds,
  }) {
    return safeRequest<int>(
      () => _dio.post(
        FollowupEndpoints.reassignAll,
        data: {
          'from_user_id': fromUserId,
          'to_user_id': toUserId,
          'followup_ids': ?taskIds,
        },
      ),
      parse: (data) => (data as Map<String, dynamic>)['moved'] as int? ?? 0,
    );
  }

  @override
  Future<Either<Failure, List<FollowupTask>>> openTasksOf(int userId) {
    return safeRequest<List<FollowupTask>>(
      () => _dio.get(FollowupEndpoints.openTasksOf(userId)),
      parse: (data) => [
        for (final task in data as List<dynamic>)
          FollowupTask.fromJson(task as Map<String, dynamic>),
      ],
    );
  }

  /// A calendar day as the server reads it — `2026-12-04`, no time, no zone.
  static String _day(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
}
