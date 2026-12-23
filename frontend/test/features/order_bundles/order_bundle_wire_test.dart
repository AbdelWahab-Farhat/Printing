import 'dart:convert';
import 'dart:typed_data';

import 'package:dayaa/features/order_bundles/models/new_order_bundle.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository_impl.dart';
import 'package:dayaa/features/orders/models/new_order.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// What goes down the wire for the bundle endpoints, and how their answers are read.
///
/// Arrange - Act - Assert throughout.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.response);

  final Map<String, dynamic> response;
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
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> get _bundleJson => {
  'id': 12,
  'code': 'G12',
  'customer_id': 3,
  'notes': null,
  'orders_count': 0,
  'status_counts': <String, dynamic>{},
  'totals': {'grand_total': '0.00', 'paid_amount': '0.00', 'remaining_amount': '0.00'},
};

OrderBundleRepositoryImpl _repo(_Adapter adapter) => OrderBundleRepositoryImpl(
  Dio(BaseOptions(baseUrl: 'http://localhost/api/v1'))..httpClientAdapter = adapter,
);

void main() {
  const item = NewOrderItem(productId: 7, productVariantId: 12, quantity: '300');

  test('create posts the encoded bundle to /order-bundles', () async {
    final adapter = _Adapter({'status': true, 'message': 'ok', 'data': _bundleJson});

    final result = await _repo(adapter).create(
      const NewOrderBundle(
        customerId: 3,
        cityId: 1,
        orders: [
          BundledOrder(designSource: 'none', items: [item]),
        ],
      ),
    );

    expect(result.isRight(), isTrue);
    expect(adapter.method, 'POST');
    expect(adapter.path, '/order-bundles');
    final sent = jsonDecode(adapter.body!) as Map<String, dynamic>;
    expect(((sent['orders'] as List).first as Map)['items'], isA<List<dynamic>>());
    expect(sent.containsKey('notes'), isFalse);
  });

  test('addOrders posts to /order-bundles/{id}/orders', () async {
    final adapter = _Adapter({'status': true, 'message': 'ok', 'data': _bundleJson});

    await _repo(adapter).addOrders(
      12,
      const NewOrderBundle(
        orders: [
          BundledOrder(designSource: 'none', items: [item]),
        ],
      ),
    );

    expect(adapter.path, '/order-bundles/12/orders');
    expect(adapter.method, 'POST');
  });

  test('addOrders never sends customer_id, client_token or notes, but keeps the rest', () async {
    final adapter = _Adapter({'status': true, 'message': 'ok', 'data': _bundleJson});

    await _repo(adapter).addOrders(
      12,
      const NewOrderBundle(
        customerId: 3,
        clientToken: 'tok',
        notes: 'n',
        cityId: 1,
        recipientName: 'سالم',
        orders: [
          BundledOrder(designSource: 'none', items: [item]),
        ],
      ),
    );

    final sent = jsonDecode(adapter.body!) as Map<String, dynamic>;
    expect(sent.containsKey('customer_id'), isFalse);
    expect(sent.containsKey('client_token'), isFalse);
    expect(sent.containsKey('notes'), isFalse);
    expect(sent['city_id'], 1);
    expect(sent['recipient_name'], 'سالم');
    expect(sent['orders'], hasLength(1));
  });

  test('updateNotes with null sends exactly {notes: null}', () async {
    final adapter = _Adapter({'status': true, 'message': 'ok', 'data': _bundleJson});

    await _repo(adapter).updateNotes(12, null);

    expect(jsonDecode(adapter.body!), {'notes': null});
  });

  test('attach sends order_ids; detach and delete use DELETE; notes use PATCH', () async {
    var adapter = _Adapter({'status': true, 'message': 'ok', 'data': _bundleJson});
    await _repo(adapter).attach(12, [4, 5]);
    expect(adapter.path, '/order-bundles/12/attach');
    expect(jsonDecode(adapter.body!), {
      'order_ids': [4, 5],
    });

    adapter = _Adapter({'status': true, 'message': 'ok', 'data': _bundleJson});
    await _repo(adapter).detach(12, 4);
    expect(adapter.method, 'DELETE');
    expect(adapter.path, '/order-bundles/12/orders/4');

    adapter = _Adapter({'status': true, 'message': 'ok', 'data': _bundleJson});
    await _repo(adapter).updateNotes(12, 'x');
    expect(adapter.method, 'PATCH');
    expect(adapter.path, '/order-bundles/12');
    expect(jsonDecode(adapter.body!), {'notes': 'x'});

    adapter = _Adapter({'status': true, 'message': 'ok', 'data': null});
    final deleted = await _repo(adapter).delete(12);
    expect(deleted.isRight(), isTrue);
    expect(adapter.method, 'DELETE');
    expect(adapter.path, '/order-bundles/12');
  });

  test('attach sends the yes to moving orders to resend only when given', () async {
    final adapter = _Adapter({'status': true, 'message': 'ok', 'data': _bundleJson});
    await _repo(adapter).attach(12, [4], confirmBundleResend: true);

    expect(jsonDecode(adapter.body!), {
      'order_ids': [4],
      'confirm_bundle_resend': true,
    });
  });

  test('getBundles reads a page and sends only the filters given', () async {
    final adapter = _Adapter({
      'status': true,
      'message': 'ok',
      'data': [_bundleJson],
      'meta': {'current_page': 1, 'last_page': 1, 'per_page': 20, 'total': 1},
    });

    final result = await _repo(adapter).getBundles(search: 'G1', hasOpenOrders: true);

    expect(adapter.path, '/order-bundles');
    expect(adapter.query!['search'], 'G1');
    expect(adapter.query!['has_open_orders'], 1);
    expect(adapter.query!.containsKey('customer_id'), isFalse);
    expect(result.getOrElse(() => throw StateError('left')).items.single.code, 'G12');
  });

  test('getBundles sends a state only when there is one', () async {
    final answer = {
      'status': true,
      'message': 'ok',
      'data': [_bundleJson],
      'meta': {'current_page': 1, 'last_page': 1, 'per_page': 20, 'total': 1},
    };

    final narrowed = _Adapter(answer);
    await _repo(narrowed).getBundles(state: 'ready');
    expect(narrowed.query!['state'], 'ready');

    final all = _Adapter(answer);
    await _repo(all).getBundles();
    expect(all.query!.containsKey('state'), isFalse);
  });

  test('getBundle reads one bundle', () async {
    final adapter = _Adapter({'status': true, 'message': 'ok', 'data': _bundleJson});

    final result = await _repo(adapter).getBundle(12);

    expect(adapter.path, '/order-bundles/12');
    expect(result.isRight(), isTrue);
  });
}
