import 'package:dayaa/features/order_bundles/models/ship_together.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:flutter_test/flutter_test.dart';

/// Which orders of a bundle can go out as one Nawris parcel, and why the others cannot.
///
/// Arrange - Act - Assert throughout.
void main() {
  Order order(
    int id, {
    OrderStatus status = OrderStatus.ready,
    int cityId = 1,
    bool isClosed = false,
  }) => Order(
    id: id,
    code: '$id',
    status: status,
    statusLabel: status.label,
    isFinal: false,
    isClosed: isClosed,
    customerId: 10,
    cityId: cityId,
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

  test('two ready orders to one address both go', () {
    // Act
    final plan = shipTogetherPlan([order(1), order(2)]);

    // Assert
    expect(plan.ready.map((o) => o.id), [1, 2]);
    expect(plan.leftOut, isEmpty);
    expect(plan.canShip, isTrue);
  });

  test('a ready order to another city is left out, naming the shared address', () {
    // Act
    final plan = shipTogetherPlan([order(1), order(2), order(3, cityId: 2)]);

    // Assert
    expect(plan.ready.map((o) => o.id), [1, 2]);
    expect(plan.leftOut, {3: 'الطرد المشترك يذهب إلى عنوان واحد'});
  });

  test('an order still in production is left out as not ready yet', () {
    // Act
    final plan = shipTogetherPlan([order(1), order(2), order(3, status: OrderStatus.printing)]);

    // Assert
    expect(plan.leftOut, {3: 'لم تجهز بعد'});
  });

  test('a cancelled or closed order is listed in neither', () {
    // Act
    final plan = shipTogetherPlan([
      order(1),
      order(2, status: OrderStatus.cancelled),
      order(3, status: OrderStatus.delivered, isClosed: true),
    ]);

    // Assert
    expect(plan.ready.map((o) => o.id), [1]);
    expect(plan.leftOut, isEmpty);
  });

  test('a resend order is a candidate too', () {
    // Act
    final plan = shipTogetherPlan([order(1), order(2, status: OrderStatus.resend)]);

    // Assert
    expect(plan.canShip, isTrue);
  });

  test('one ready order is not enough', () {
    // Act
    final plan = shipTogetherPlan([order(1)]);

    // Assert
    expect(plan.canShip, isFalse);
  });

  test('an odd order at the top does not sink the matching ones', () {
    // Act
    final plan = shipTogetherPlan([order(1, cityId: 2), order(2), order(3)]);

    // Assert
    expect(plan.ready.map((o) => o.id), [2, 3]);
    expect(plan.leftOut, {1: 'الطرد المشترك يذهب إلى عنوان واحد'});
  });

  test('an order already out for delivery is left out under its own status', () {
    // Act
    final plan = shipTogetherPlan([
      order(1),
      order(2),
      order(3, status: OrderStatus.outForDelivery),
    ]);

    // Assert
    expect(plan.leftOut, {3: OrderStatus.outForDelivery.label});
  });

  group('why it cannot ship', () {
    List<ShipBlock> blocks(List<Order> orders) => shipBlocks(shipTogetherPlan(orders), orders);
    List<String> messages(List<Order> orders) => [for (final b in blocks(orders)) b.message];

    test('orders still in production share one line, with their numbers behind it', () {
      final waiting = [
        for (final id in [1, 2, 3]) order(id, status: OrderStatus.printing),
      ];

      expect(messages(waiting), ['بانتظار جاهزية 3 طلبيات']);
      expect(blocks(waiting).single.codes, ['1', '2', '3']);
      expect(messages(waiting.take(2).toList()), ['بانتظار جاهزية طلبيتين']);
    });

    test('a single one is named in the line and has nothing behind it', () {
      final orders = [order(1), order(2), order(3, status: OrderStatus.printing)];

      expect(messages(orders), ['طلبية #3: لم تجهز بعد']);
      expect(blocks(orders).single.codes, isEmpty);
    });

    test('any other reason that repeats says how many it holds back', () {
      final orders = [order(1), order(2), order(3, cityId: 2), order(4, cityId: 2)];

      expect(messages(orders), ['الطرد المشترك يذهب إلى عنوان واحد · طلبيتين']);
      expect(blocks(orders).single.codes, ['3', '4']);
    });

    test('each reason keeps its own line, in the order the bundle lists its orders', () {
      expect(
        messages([
          order(1, status: OrderStatus.printing),
          order(2, status: OrderStatus.designing),
          order(3, status: OrderStatus.outForDelivery),
        ]),
        ['بانتظار جاهزية طلبيتين', 'طلبية #3: ${OrderStatus.outForDelivery.label}'],
      );
    });

    test('a button with no order left behind still says why it is off', () {
      expect(messages([order(1)]), ['الإرسال معاً يحتاج طلبيتين على الأقل']);
      expect(messages([]), ['لا توجد طلبيات قابلة للإرسال']);
      expect(
        messages([
          order(1, status: OrderStatus.delivered, isClosed: true),
          order(2, status: OrderStatus.cancelled, isClosed: true),
        ]),
        ['لا توجد طلبيات قابلة للإرسال'],
      );
    });

    test('nothing to say when everything goes', () {
      expect(blocks([order(1), order(2)]), isEmpty);
    });
  });
}
