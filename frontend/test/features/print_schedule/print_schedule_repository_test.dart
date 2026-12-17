import 'dart:convert';
import 'dart:typed_data';

import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/realtime/realtime_client.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/print_schedule/repositories/print_schedule_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// What goes down the wire for the print schedule endpoints, and how their answers are read.
///
/// Arrange - Act - Assert throughout.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.response, {this.status = 200});

  final Map<String, dynamic> response;
  final int status;
  String? body;
  String? path;
  String? method;
  Map<String, dynamic>? query;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    path = options.path;
    method = options.method;
    query = options.queryParameters;
    if (requestStream != null) {
      final chunks = await requestStream.toList();
      body = utf8.decode(chunks.expand((chunk) => chunk).toList());
    }
    return ResponseBody.fromString(
      jsonEncode(response),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _NoRealtime implements RealtimeClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> get _scheduleJson => {
  'id': 5,
  'number': 24,
  'status': 'active',
  'version': 4,
  'opened_at': null,
  'opened_by': null,
  'closed_at': null,
  'closed_by': null,
  'figures': {
    'orders_total': 0,
    'orders_completed': 0,
    'orders_remaining': 0,
    'orders_percent': 0,
    'bags_total': '0.000',
    'bags_printed': '0.000',
    'bags_remaining': '0.000',
    'bags_percent': 0,
    'kilos_total': '0.000',
    'kilos_printed': '0.000',
    'carried_over': 0,
  },
  'entries': <dynamic>[],
};

PrintScheduleRepositoryImpl _repo(_Adapter adapter) => PrintScheduleRepositoryImpl(
  Dio(BaseOptions(baseUrl: 'http://localhost/api/v1'))..httpClientAdapter = adapter,
  _NoRealtime(),
);

void main() {
  test('getActive maps {data: null} to Right(null)', () async {
    final adapter = _Adapter({'status': true, 'message': 'ok', 'data': null});

    final result = await _repo(adapter).getActive();

    expect(result.isRight(), isTrue);
    expect(result.getOrElse(() => throw StateError('left')), isNull);
    expect(adapter.path, '/print-schedules/active');
  });

  test('getActive reads a schedule', () async {
    final adapter = _Adapter({'status': true, 'message': 'ok', 'data': _scheduleJson});

    final result = await _repo(adapter).getActive();

    expect(result.getOrElse(() => throw StateError('left'))?.number, 24);
  });

  test('reorder PUTs version and entry_ids to the sequence endpoint', () async {
    final adapter = _Adapter({'status': true, 'message': 'ok', 'data': _scheduleJson});

    final result = await _repo(adapter).reorder(5, 4, [3, 1, 2]);

    expect(result.isRight(), isTrue);
    expect(adapter.method, 'PUT');
    expect(adapter.path, '/print-schedules/5/sequence');
    expect(jsonDecode(adapter.body!), {
      'version': 4,
      'entry_ids': [3, 1, 2],
    });
  });

  test('remove DELETEs the entry with the version in the query', () async {
    final adapter = _Adapter({'status': true, 'message': 'ok', 'data': _scheduleJson});

    await _repo(adapter).remove(5, 4, 9);

    expect(adapter.method, 'DELETE');
    expect(adapter.path, '/print-schedules/5/entries/9');
    expect(adapter.query, {'version': 4});
  });

  test('add, create, close and rollOver send what the server reads', () async {
    final adapter = _Adapter({'status': true, 'message': 'ok', 'data': _scheduleJson});
    final repo = _repo(adapter);

    await repo.create([1, 2]);
    expect(adapter.path, '/print-schedules');
    expect(jsonDecode(adapter.body!), {
      'order_ids': [1, 2],
    });

    await repo.add(5, 4, [7]);
    expect(adapter.path, '/print-schedules/5/entries');
    expect(jsonDecode(adapter.body!), {
      'version': 4,
      'order_ids': [7],
    });

    await repo.close(5, 4);
    expect(adapter.path, '/print-schedules/5/close');
    expect(jsonDecode(adapter.body!), {'version': 4});

    await repo.rollOver(5, 4, const []);
    expect(adapter.path, '/print-schedules/5/roll-over');
    expect(jsonDecode(adapter.body!), {'version': 4});
  });

  test('getCandidates sends repeated status wire values and omits an empty search', () async {
    final adapter = _Adapter({
      'status': true,
      'message': 'ok',
      'data': <dynamic>[],
      'meta': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 0},
    });

    await _repo(adapter).getCandidates(statuses: [OrderStatus.printing], search: '');

    expect(adapter.path, '/print-schedules/candidates');
    expect(adapter.query, {
      'page': 1,
      'status': ['printing'],
    });
  });

  test('a stale version maps to ServerFailure(statusCode: 409)', () async {
    final adapter = _Adapter({'status': false, 'message': 'تغيّر الجدول'}, status: 409);

    final result = await _repo(adapter).close(5, 1);

    final failure = result.swap().getOrElse(() => throw StateError('right'));
    expect(failure, isA<ServerFailure>());
    expect((failure as ServerFailure).statusCode, 409);
  });
}
