import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule_tag.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _order(int id, {Map<String, dynamic>? extra}) => {
  'id': id,
  'code': '$id',
  'status': 'printing',
  'status_label': 'قيد الطباعة',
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

Map<String, dynamic> _figures({int carried = 0}) => {
  'orders_total': 2,
  'orders_completed': 1,
  'orders_remaining': 1,
  'orders_percent': 50,
  'bags_total': '300.000',
  'bags_printed': '100.000',
  'bags_remaining': '200.000',
  'bags_percent': 33,
  'kilos_total': '60.000',
  'kilos_printed': '20.000',
  'carried_over': carried,
};

void main() {
  group('PrintSchedule.fromJson', () {
    test('reads an active schedule with a completed entry carrying its order', () {
      final schedule = PrintSchedule.fromJson({
        'id': 5,
        'number': 24,
        'status': 'active',
        'version': 3,
        'opened_at': '2026-12-17T08:00:00+00:00',
        'opened_by': {'id': 1, 'name': 'مدير'},
        'closed_at': null,
        'closed_by': null,
        'figures': _figures(),
        'entries': [
          {
            'id': 11,
            'position': 1,
            'order_id': 7,
            'order_code': '7',
            'customer_code': 'C3',
            'status': 'ready',
            'status_label': 'جاهزة',
            'completed': true,
            'bags': '100.000',
            'kilos': '20.000',
            'carried_in': true,
            'carried_over': false,
            'order': _order(7),
          },
        ],
      });

      expect(schedule.displayNumber, '024');
      expect(schedule.status, PrintScheduleStatus.active);
      expect(schedule.isActive, isTrue);
      expect(schedule.version, 3);
      expect(schedule.openedBy?.name, 'مدير');
      expect(schedule.closedAt, isNull);
      expect(schedule.figures.bagsPercent, 33);
      expect(schedule.figures.bagsTotal, '300.000');
      final entry = schedule.entries.single;
      expect(entry.status, OrderStatus.ready);
      expect(entry.completed, isTrue);
      expect(entry.carriedIn, isTrue);
      expect(entry.order?.id, 7);
    });

    test('reads a closed schedule whose entries carry no order', () {
      final schedule = PrintSchedule.fromJson({
        'id': 4,
        'number': 3,
        'status': 'closed',
        'version': 9,
        'opened_at': '2026-12-10T08:00:00+00:00',
        'opened_by': {'id': 1, 'name': 'مدير'},
        'closed_at': '2026-12-12T08:00:00+00:00',
        'closed_by': {'id': 2, 'name': 'آخر'},
        'figures': _figures(carried: 1),
        'entries': [
          {
            'id': 12,
            'position': 1,
            'order_id': 8,
            'order_code': '8',
            'customer_code': 'C3',
            'status': 'printing',
            'status_label': 'قيد الطباعة',
            'completed': false,
            'bags': '200.000',
            'kilos': '40.000',
            'carried_in': false,
            'carried_over': true,
          },
        ],
      });

      expect(schedule.displayNumber, '003');
      expect(schedule.isActive, isFalse);
      expect(schedule.closedBy?.id, 2);
      expect(schedule.figures.carriedOver, 1);
      expect(schedule.entries.single.order, isNull);
      expect(schedule.entries.single.carriedOver, isTrue);
    });
  });

  group('percentages', () {
    test('a decimal is kept, and an older server sending a whole number still reads', () {
      final decimal = PrintScheduleFigures.fromJson({..._figures(), 'orders_percent': 28.6});
      final whole = PrintScheduleFigures.fromJson({..._figures(), 'orders_percent': 28});

      expect(decimal.ordersPercent, 28.6);
      expect(whole.ordersPercent, 28.0);
    });

    test('the label shows a decimal only when there is one', () {
      expect(percentLabel(28.6), '28.6%');
      expect(percentLabel(67), '67%');
      expect(percentLabel(0), '0%');
      expect(percentLabel(99.9), '99.9%');
    });

    test('kilos remaining is the total less the printed', () {
      expect(
        thousandths(PrintScheduleFigures.fromJson(_figures()).kilosRemaining),
        BigInt.from(40000),
      );
    });
  });

  group('the split of the entries', () {
    PrintScheduleEntry entry(
      int id, {
      bool completed = false,
      OrderStatus status = OrderStatus.printing,
      bool archived = false,
    }) => PrintScheduleEntry(
      id: id,
      position: id,
      orderId: id * 10,
      status: status,
      completed: completed,
      archived: archived,
    );

    PrintSchedule scheduleOf(List<PrintScheduleEntry> entries) => PrintSchedule(
      id: 5,
      number: 24,
      status: PrintScheduleStatus.active,
      version: 1,
      figures: PrintScheduleFigures.fromJson(_figures()),
      entries: entries,
    );

    test('each entry is in exactly one tab and keeps its saved position', () {
      final schedule = scheduleOf([
        entry(1, completed: true),
        entry(2),
        entry(3),
        entry(4, completed: true),
        entry(5),
      ]);

      expect(schedule.entriesOf(PrintScheduleTab.inProgress).map((e) => e.position), [2, 3, 5]);
      expect(schedule.entriesOf(PrintScheduleTab.done).map((e) => e.position), [1, 4]);
    });

    test('an archived order is left behind although its status says ready to print', () {
      final schedule = scheduleOf([
        entry(1, completed: true),
        entry(2, status: OrderStatus.readyToPrint),
        entry(3, status: OrderStatus.readyToPrint, archived: true),
        entry(4, status: OrderStatus.designing),
      ]);

      expect(schedule.carriedCount, 1);
      expect(schedule.leftBehindEntries.map((e) => e.id), [3, 4]);
    });

    test('archived is false when an older server does not send it', () {
      final entry = PrintScheduleEntry.fromJson({'id': 1, 'position': 1, 'order_id': 7});

      expect(entry.archived, isFalse);
    });
  });

  group('Order.printSchedule', () {
    test('is null when the key is null or missing', () {
      expect(Order.fromJson(_order(1, extra: {'print_schedule': null})).printSchedule, isNull);
      expect(Order.fromJson(_order(1)).printSchedule, isNull);
    });

    test('reads the tag object', () {
      final order = Order.fromJson(
        _order(
          1,
          extra: {
            'print_schedule': {'id': 5, 'number': 24, 'position': 2},
          },
        ),
      );

      expect(order.printSchedule, const PrintScheduleTag(id: 5, number: 24, position: 2));
      expect(order.printSchedule!.displayNumber, '024');
    });
  });
}
