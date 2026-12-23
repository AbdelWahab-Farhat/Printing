import 'package:dayaa/features/order_bundles/models/bundle_readiness.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:flutter_test/flutter_test.dart';

/// What a bundle's readiness says, and how it is read from an older or newer server.
void main() {
  BundleReadiness of(BundleState state, {int ready = 0, int active = 3}) =>
      BundleReadiness(state: state, readyCount: ready, activeCount: active, deliveredCount: 0);

  test('each state has its words', () {
    expect(of(BundleState.notReady).label, '0/3 جاهزة');
    expect(of(BundleState.partiallyReady, ready: 2).label, '2/3 جاهزة');
    expect(of(BundleState.ready, ready: 3).label, '3/3 جاهزة');
    expect(of(BundleState.delivered, ready: 3).label, 'مكتملة التسليم');
    expect(of(BundleState.allCancelled, active: 0).label, 'كل الطلبيات ملغاة');
    expect(of(BundleState.empty, active: 0).label, 'لا توجد طلبيات');
    expect(of(BundleState.unknown, ready: 1).label, '1/3 جاهزة');
  });

  test('each state is read from its wire value', () {
    const wire = {
      'empty': BundleState.empty,
      'all_cancelled': BundleState.allCancelled,
      'not_ready': BundleState.notReady,
      'partially_ready': BundleState.partiallyReady,
      'ready': BundleState.ready,
      'delivered': BundleState.delivered,
    };

    for (final MapEntry(:key, :value) in wire.entries) {
      final readiness = BundleReadiness.fromJson({
        'state': key,
        'ready_count': 2,
        'active_count': 3,
        'delivered_count': 1,
      });

      expect(
        readiness,
        BundleReadiness(state: value, readyCount: 2, activeCount: 3, deliveredCount: 1),
      );
    }
  });

  test('a state this app does not know, and an answer without readiness, are both read', () {
    final json = {'id': 7, 'code': 'G7', 'orders_count': 3};
    expect(OrderBundleRef.fromJson(json).readiness, isNull);

    final ref = OrderBundleRef.fromJson({
      ...json,
      'readiness': {'state': 'later', 'ready_count': 1, 'active_count': 3, 'delivered_count': 0},
    });
    expect(ref.readiness!.state, BundleState.unknown);
  });

  test('a bundle carries its readiness too', () {
    final bundle = OrderBundle.fromJson({
      'id': 7,
      'code': 'G7',
      'customer_id': 1,
      'orders_count': 1,
      'totals': {'grand_total': '1.00', 'paid_amount': '0.00', 'remaining_amount': '1.00'},
      'readiness': {'state': 'ready', 'ready_count': 1, 'active_count': 1, 'delivered_count': 0},
    });

    expect(bundle.readiness!.state, BundleState.ready);
  });
}
