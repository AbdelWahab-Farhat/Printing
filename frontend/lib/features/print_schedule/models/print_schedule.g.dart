// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'print_schedule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PrintSchedule _$PrintScheduleFromJson(Map<String, dynamic> json) =>
    _PrintSchedule(
      id: (json['id'] as num).toInt(),
      number: (json['number'] as num).toInt(),
      status: $enumDecode(
        _$PrintScheduleStatusEnumMap,
        json['status'],
        unknownValue: PrintScheduleStatus.closed,
      ),
      version: (json['version'] as num).toInt(),
      openedAt: json['opened_at'] == null
          ? null
          : DateTime.parse(json['opened_at'] as String),
      openedBy: json['opened_by'] == null
          ? null
          : OrderActor.fromJson(json['opened_by'] as Map<String, dynamic>),
      closedAt: json['closed_at'] == null
          ? null
          : DateTime.parse(json['closed_at'] as String),
      closedBy: json['closed_by'] == null
          ? null
          : OrderActor.fromJson(json['closed_by'] as Map<String, dynamic>),
      figures: PrintScheduleFigures.fromJson(
        json['figures'] as Map<String, dynamic>,
      ),
      entries:
          (json['entries'] as List<dynamic>?)
              ?.map(
                (e) => PrintScheduleEntry.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <PrintScheduleEntry>[],
    );

Map<String, dynamic> _$PrintScheduleToJson(_PrintSchedule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'status': _$PrintScheduleStatusEnumMap[instance.status]!,
      'version': instance.version,
      'opened_at': instance.openedAt?.toIso8601String(),
      'opened_by': instance.openedBy?.toJson(),
      'closed_at': instance.closedAt?.toIso8601String(),
      'closed_by': instance.closedBy?.toJson(),
      'figures': instance.figures.toJson(),
      'entries': instance.entries.map((e) => e.toJson()).toList(),
    };

const _$PrintScheduleStatusEnumMap = {
  PrintScheduleStatus.active: 'active',
  PrintScheduleStatus.closed: 'closed',
};

_PrintScheduleFigures _$PrintScheduleFiguresFromJson(
  Map<String, dynamic> json,
) => _PrintScheduleFigures(
  ordersTotal: (json['orders_total'] as num).toInt(),
  ordersCompleted: (json['orders_completed'] as num).toInt(),
  ordersRemaining: (json['orders_remaining'] as num).toInt(),
  ordersPercent: (json['orders_percent'] as num).toDouble(),
  bagsTotal: json['bags_total'] as String,
  bagsPrinted: json['bags_printed'] as String,
  bagsRemaining: json['bags_remaining'] as String,
  bagsPercent: (json['bags_percent'] as num).toDouble(),
  kilosTotal: json['kilos_total'] as String,
  kilosPrinted: json['kilos_printed'] as String,
  carriedOver: (json['carried_over'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PrintScheduleFiguresToJson(
  _PrintScheduleFigures instance,
) => <String, dynamic>{
  'orders_total': instance.ordersTotal,
  'orders_completed': instance.ordersCompleted,
  'orders_remaining': instance.ordersRemaining,
  'orders_percent': instance.ordersPercent,
  'bags_total': instance.bagsTotal,
  'bags_printed': instance.bagsPrinted,
  'bags_remaining': instance.bagsRemaining,
  'bags_percent': instance.bagsPercent,
  'kilos_total': instance.kilosTotal,
  'kilos_printed': instance.kilosPrinted,
  'carried_over': instance.carriedOver,
};

_PrintScheduleEntry _$PrintScheduleEntryFromJson(Map<String, dynamic> json) =>
    _PrintScheduleEntry(
      id: (json['id'] as num).toInt(),
      position: (json['position'] as num).toInt(),
      orderId: (json['order_id'] as num).toInt(),
      orderCode: json['order_code'] as String?,
      customerCode: json['customer_code'] as String?,
      status: $enumDecodeNullable(
        _$OrderStatusEnumMap,
        json['status'],
        unknownValue: OrderStatus.unknown,
      ),
      completed: json['completed'] as bool? ?? false,
      archived: json['archived'] as bool? ?? false,
      bags: json['bags'] as String? ?? '0.000',
      kilos: json['kilos'] as String? ?? '0.000',
      carriedIn: json['carried_in'] as bool? ?? false,
      carriedOver: json['carried_over'] as bool? ?? false,
      order: json['order'] == null
          ? null
          : Order.fromJson(json['order'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PrintScheduleEntryToJson(_PrintScheduleEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'position': instance.position,
      'order_id': instance.orderId,
      'order_code': instance.orderCode,
      'customer_code': instance.customerCode,
      'status': _$OrderStatusEnumMap[instance.status],
      'completed': instance.completed,
      'archived': instance.archived,
      'bags': instance.bags,
      'kilos': instance.kilos,
      'carried_in': instance.carriedIn,
      'carried_over': instance.carriedOver,
      'order': instance.order?.toJson(),
    };

const _$OrderStatusEnumMap = {
  OrderStatus.requested: 'requested',
  OrderStatus.requestRejected: 'request_rejected',
  OrderStatus.taken: 'new',
  OrderStatus.shortage: 'shortage',
  OrderStatus.awaitingDeposit: 'awaiting_deposit',
  OrderStatus.depositPaid: 'deposit_paid',
  OrderStatus.noDeposit: 'no_deposit',
  OrderStatus.designing: 'designing',
  OrderStatus.preparing: 'preparing',
  OrderStatus.readyToPrint: 'ready_to_print',
  OrderStatus.printing: 'printing',
  OrderStatus.manufacturing: 'manufacturing',
  OrderStatus.ready: 'ready',
  OrderStatus.officePickup: 'office_pickup',
  OrderStatus.outForDelivery: 'out_for_delivery',
  OrderStatus.returnedCourier: 'returned_courier',
  OrderStatus.returnedCarrier: 'returned_carrier',
  OrderStatus.returnedOffice: 'returned_office',
  OrderStatus.resend: 'resend',
  OrderStatus.cancelled: 'cancelled',
  OrderStatus.delivered: 'delivered',
  OrderStatus.settled: 'settled',
  OrderStatus.unknown: 'unknown',
};
