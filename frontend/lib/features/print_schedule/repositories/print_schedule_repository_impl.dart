import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/api_endpoints.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/network/safe_request.dart';
import 'package:dayaa/core/realtime/realtime_client.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/repositories/print_schedule_repository.dart';
import 'package:dio/dio.dart';

/// Fulfils [PrintScheduleRepository] over HTTP and the private realtime channel.
class PrintScheduleRepositoryImpl implements PrintScheduleRepository {
  const PrintScheduleRepositoryImpl(this._dio, this._realtime);

  final Dio _dio;
  final RealtimeClient _realtime;

  @override
  Future<Either<Failure, PrintSchedule?>> getActive() {
    return safeRequest<PrintSchedule?>(
      () => _dio.get(PrintScheduleEndpoints.active),
      // `{data: null}` is a normal answer: nothing is scheduled right now.
      parse: (data) => data == null ? null : PrintSchedule.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, PrintSchedule>> get(int id) {
    return _schedule(() => _dio.get(PrintScheduleEndpoints.schedule(id)));
  }

  @override
  Future<Either<Failure, Paginated<PrintSchedule>>> getPast({int page = 1}) {
    return safePaginatedRequest<PrintSchedule>(
      () => _dio.get(PrintScheduleEndpoints.schedules, queryParameters: {'page': page}),
      parseItem: PrintSchedule.fromJson,
    );
  }

  @override
  Future<Either<Failure, Paginated<Order>>> getCandidates({
    List<OrderStatus> statuses = const <OrderStatus>[],
    String? search,
    int page = 1,
  }) {
    return safePaginatedRequest<Order>(
      () => _dio.get(
        PrintScheduleEndpoints.candidates,
        queryParameters: <String, dynamic>{
          'page': page,
          // Omitted rather than sent as null: a null in a query string becomes the literal
          // "null" and the API would filter on it.
          if (search != null && search.isNotEmpty) 'search': search,
          // Repeated, because the API takes a list.
          if (statuses.isNotEmpty) 'status': statuses.map((s) => s.wire).toList(),
        },
      ),
      parseItem: Order.fromJson,
    );
  }

  @override
  Future<Either<Failure, PrintSchedule>> create(List<int> orderIds) {
    return _schedule(
      () => _dio.post(PrintScheduleEndpoints.schedules, data: {'order_ids': orderIds}),
    );
  }

  @override
  Future<Either<Failure, PrintSchedule>> add(int id, int version, List<int> orderIds) {
    return _schedule(
      () => _dio.post(
        PrintScheduleEndpoints.entries(id),
        data: {'version': version, 'order_ids': orderIds},
      ),
    );
  }

  @override
  Future<Either<Failure, PrintSchedule>> remove(int id, int version, int entryId) {
    // The server reads `version` from the input bag, query string included; a DELETE body is
    // dropped by some proxies, so it goes in the query.
    return _schedule(
      () => _dio.delete(
        PrintScheduleEndpoints.entry(id, entryId),
        queryParameters: {'version': version},
      ),
    );
  }

  @override
  Future<Either<Failure, PrintSchedule>> reorder(int id, int version, List<int> entryIds) {
    return _schedule(
      () => _dio.put(
        PrintScheduleEndpoints.sequence(id),
        data: {'version': version, 'entry_ids': entryIds},
      ),
    );
  }

  @override
  Future<Either<Failure, PrintSchedule>> rollOver(int id, int version, List<int> orderIds) {
    return _schedule(
      () => _dio.post(
        PrintScheduleEndpoints.rollOver(id),
        data: {'version': version, if (orderIds.isNotEmpty) 'order_ids': orderIds},
      ),
    );
  }

  @override
  Future<Either<Failure, PrintSchedule>> close(int id, int version) {
    return _schedule(() => _dio.post(PrintScheduleEndpoints.close(id), data: {'version': version}));
  }

  @override
  Stream<void> watch() => _realtime
      .privateEvents(PrintScheduleEndpoints.channel, PrintScheduleEndpoints.changedEvent)
      .map((_) {});

  @override
  Stream<void> get liveResumed => _realtime.resumed;

  Future<Either<Failure, PrintSchedule>> _schedule(Future<Response<dynamic>> Function() send) {
    return safeRequest<PrintSchedule>(
      send,
      parse: (data) => PrintSchedule.fromJson(data as Map<String, dynamic>),
    );
  }
}
