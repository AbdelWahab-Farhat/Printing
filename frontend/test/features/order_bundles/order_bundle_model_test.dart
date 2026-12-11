import 'package:dayaa/features/order_bundles/models/new_order_bundle.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/orders/models/new_order.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _order(int id, {Map<String, dynamic>? extra}) => {
  'id': id,
  'code': '$id',
  'status': 'new',
  'status_label': 'جديدة',
  'is_final': false,
  'customer_id': 3,
  'city_id': 1,
  'city_name': 'طرابلس',
  'design_source': 'none',
  'design_source_label': 'بدون تصميم',
  'fulfilment_type_label': 'توصيل',
  'is_office_pickup': false,
  'items_total': '330.00',
  'design_fee': '0.00',
  'delivery_price': '20.00',
  'discount': '0.00',
  'grand_total': '350.00',
  'paid_amount': '0.00',
  'remaining_amount': '350.00',
  'payment_status': 'unpaid',
  'payment_status_label': 'غير مدفوعة',
  ...?extra,
};

void main() {
  group('OrderBundle.fromJson', () {
    test('reads the totals as strings, the status map and the orders', () {
      final bundle = OrderBundle.fromJson({
        'id': 12,
        'code': 'G12',
        'customer_id': 3,
        'notes': 'تسليم واحد',
        'created_at': '2026-12-09T10:00:00.000000Z',
        'orders_count': 2,
        'status_counts': {'new': 1, 'printing': 1},
        'totals': {'grand_total': '700.00', 'paid_amount': '100.00', 'remaining_amount': '600.00'},
        'orders': [
          _order(
            1,
            extra: {
              'bundle': {'id': 12, 'code': 'G12', 'orders_count': 2},
            },
          ),
          _order(2),
        ],
      });

      expect(bundle.id, 12);
      expect(bundle.code, 'G12');
      expect(bundle.customerId, 3);
      expect(bundle.customer, isNull);
      expect(bundle.notes, 'تسليم واحد');
      expect(bundle.ordersCount, 2);
      expect(bundle.statusCounts, {'new': 1, 'printing': 1});
      expect(bundle.totals.grandTotal, '700.00');
      expect(bundle.totals.paidAmount, '100.00');
      expect(bundle.totals.remainingAmount, '600.00');
      expect(bundle.orders, hasLength(2));
      expect(bundle.orders.first.bundle?.code, 'G12');
    });

    test('an empty status_counts object and absent orders decode to empty', () {
      final bundle = OrderBundle.fromJson({
        'id': 1,
        'code': 'G1',
        'customer_id': 3,
        'notes': null,
        'orders_count': 0,
        'status_counts': <String, dynamic>{},
        'totals': {'grand_total': '0.00', 'paid_amount': '0.00', 'remaining_amount': '0.00'},
      });

      expect(bundle.statusCounts, isEmpty);
      expect(bundle.orders, isEmpty);
      expect(bundle.notes, isNull);
    });
  });

  group('Order.bundle', () {
    test('is read when present', () {
      final order = Order.fromJson(
        _order(
          5,
          extra: {
            'bundle': {'id': 9, 'code': 'G9', 'orders_count': 3},
          },
        ),
      );

      expect(order.bundle?.id, 9);
      expect(order.bundle?.code, 'G9');
      expect(order.bundle?.ordersCount, 3);
    });

    test('is null when null or when the key is absent', () {
      expect(Order.fromJson(_order(5, extra: {'bundle': null})).bundle, isNull);
      expect(Order.fromJson(_order(5)).bundle, isNull);
    });
  });

  group('NewOrderBundle.toJson', () {
    const item = NewOrderItem(productId: 7, productVariantId: 12, quantity: '300');

    test('omits every null and nests the orders with their items', () {
      final json = const NewOrderBundle(
        customerId: 3,
        cityId: 1,
        orders: [
          BundledOrder(designSource: 'none', items: [item]),
        ],
      ).toJson();

      expect(json.keys.toSet(), {'customer_id', 'city_id', 'orders'});
      final orders = json['orders'] as List;
      expect(orders, hasLength(1));
      final first = orders.first as Map<String, dynamic>;
      expect(first.keys.toSet(), {'design_source', 'items'});
      expect(((first['items'] as List).first as Map)['product_id'], 7);
    });

    test('carries the shared keys and the per-order keys under the order-form names', () {
      final json = const NewOrderBundle(
        customerId: 3,
        cityId: 1,
        regionId: 2,
        customerShopId: 4,
        recipientName: 'سالم',
        recipientPhone: '0912345678',
        addressDetails: 'شارع 1',
        deliveryPaidBy: 'us',
        notes: 'ملاحظة',
        clientToken: 'tok',
        orders: [
          BundledOrder(
            designSource: 'in_house',
            items: [item],
            designFee: '10.00',
            designIds: [1],
            designColors: [
              {'design_id': 1, 'print_colors': <String>[]},
            ],
            discount: '5.00',
            additionalCost: '2.00',
            additionalCostReason: null,
            additionalCostNote: 'x',
            vendorId: 8,
            notes: 'n',
            isUrgent: true,
          ),
        ],
      ).toJson();

      expect(json['recipient_name'], 'سالم');
      expect(json['address_details'], 'شارع 1');
      expect(json['client_token'], 'tok');
      expect(json['delivery_paid_by'], 'us');
      expect(json['customer_shop_id'], 4);
      final order = (json['orders'] as List).first as Map<String, dynamic>;
      expect(order['design_fee'], '10.00');
      expect(order['design_ids'], [1]);
      expect(order['additional_cost_note'], 'x');
      expect(order['vendor_id'], 8);
      expect(order['is_urgent'], true);
      expect(order.containsKey('is_compensation'), isFalse);
      expect(order.containsKey('compensation_reason'), isFalse);
      expect(order.containsKey('compensation_note'), isFalse);
      expect(order.containsKey('compensates_order_id'), isFalse);
    });
  });

  test('NewOrder without a bundle sends no order_bundle_id', () {
    const order = NewOrder(customerId: 3, cityId: 1, designSource: 'none', items: []);

    expect(order.toJson().containsKey('order_bundle_id'), isFalse);
    expect(order.copyWith(orderBundleId: 4).toJson()['order_bundle_id'], 4);
  });
}
