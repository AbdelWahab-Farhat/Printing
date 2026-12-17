// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Order _$OrderFromJson(Map<String, dynamic> json) => _Order(
  id: (json['id'] as num).toInt(),
  code: json['code'] as String,
  status: $enumDecode(
    _$OrderStatusEnumMap,
    json['status'],
    unknownValue: OrderStatus.unknown,
  ),
  statusLabel: json['status_label'] as String,
  productionFlowLabel: json['production_flow_label'] as String? ?? '',
  productionFlow:
      $enumDecodeNullable(
        _$OrderFlowEnumMap,
        json['production_flow'],
        unknownValue: OrderFlow.unknown,
      ) ??
      OrderFlow.unknown,
  isFinal: json['is_final'] as bool,
  isClosed: json['is_closed'] as bool? ?? false,
  isUrgent: json['is_urgent'] as bool? ?? false,
  orderType: json['order_type'] as String? ?? 'normal',
  orderTypeLabel: json['order_type_label'] as String? ?? '',
  isLate: json['is_late'] as bool? ?? false,
  readyMessageApplies: json['ready_message_applies'] as bool? ?? false,
  isReadyMessageSent: json['is_ready_message_sent'] as bool? ?? false,
  readyMessageSentAt: json['ready_message_sent_at'] == null
      ? null
      : DateTime.parse(json['ready_message_sent_at'] as String),
  readyMessageSentBy: json['ready_message_sent_by'] == null
      ? null
      : OrderActor.fromJson(
          json['ready_message_sent_by'] as Map<String, dynamic>,
        ),
  readyMessageText: json['ready_message_text'] as String?,
  returnMessageApplies: json['return_message_applies'] as bool? ?? false,
  isReturnMessageSent: json['is_return_message_sent'] as bool? ?? false,
  returnMessageSentAt: json['return_message_sent_at'] == null
      ? null
      : DateTime.parse(json['return_message_sent_at'] as String),
  returnMessageSentBy: json['return_message_sent_by'] == null
      ? null
      : OrderActor.fromJson(
          json['return_message_sent_by'] as Map<String, dynamic>,
        ),
  returnMessageText: json['return_message_text'] as String?,
  vendorMessageApplies: json['vendor_message_applies'] as bool? ?? false,
  isVendorMessageSent: json['is_vendor_message_sent'] as bool? ?? false,
  vendorMessageSentAt: json['vendor_message_sent_at'] == null
      ? null
      : DateTime.parse(json['vendor_message_sent_at'] as String),
  vendorMessageSentBy: json['vendor_message_sent_by'] == null
      ? null
      : OrderActor.fromJson(
          json['vendor_message_sent_by'] as Map<String, dynamic>,
        ),
  vendorMessageText: json['vendor_message_text'] as String?,
  courierMessageText: json['courier_message_text'] as String?,
  depositExpectedAmount: json['deposit_expected_amount'] as String?,
  depositExpectedMethod: json['deposit_expected_method'] as String?,
  depositExpectedMethodLabel: json['deposit_expected_method_label'] as String?,
  depositPaidAt: json['deposit_paid_at'] == null
      ? null
      : DateTime.parse(json['deposit_paid_at'] as String),
  isDepositReceived: json['is_deposit_received'] as bool? ?? false,
  depositConfirmedAt: json['deposit_confirmed_at'] == null
      ? null
      : DateTime.parse(json['deposit_confirmed_at'] as String),
  canConfirmDeposit: json['can_confirm_deposit'] as bool? ?? false,
  awaitsDepositConfirmation:
      json['awaits_deposit_confirmation'] as bool? ?? false,
  depositClaimedBy: json['deposit_claimed_by'] == null
      ? null
      : OrderActor.fromJson(json['deposit_claimed_by'] as Map<String, dynamic>),
  depositConfirmedBy: json['deposit_confirmed_by'] == null
      ? null
      : OrderActor.fromJson(
          json['deposit_confirmed_by'] as Map<String, dynamic>,
        ),
  isPartiallyDelivered: json['is_partially_delivered'] as bool?,
  availableTransitions:
      (json['available_transitions'] as List<dynamic>?)
          ?.map((e) => OrderTransition.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <OrderTransition>[],
  customerId: (json['customer_id'] as num).toInt(),
  cityId: (json['city_id'] as num).toInt(),
  designSource: json['design_source'] as String,
  cityName: json['city_name'] as String,
  fulfilmentTypeLabel: json['fulfilment_type_label'] as String,
  isOfficePickup: json['is_office_pickup'] as bool,
  designSourceLabel: json['design_source_label'] as String,
  itemsTotal: json['items_total'] as String,
  designFee: json['design_fee'] as String,
  invoiceDesignFee: json['invoice_design_fee'] as String?,
  designFeeIsAuto: json['design_fee_is_auto'] as bool? ?? false,
  deliveryPrice: json['delivery_price'] as String,
  deliveryPaidBy: json['delivery_paid_by'] as String? ?? 'recipient',
  deliveryPaidByLabel: json['delivery_paid_by_label'] as String? ?? 'المستلم',
  deliveryCost: json['delivery_cost'] as String? ?? '0.00',
  discount: json['discount'] as String,
  additionalCost: json['additional_cost'] as String? ?? '0.00',
  additionalCostReason: $enumDecodeNullable(
    _$AdditionalCostReasonEnumMap,
    json['additional_cost_reason'],
    unknownValue: AdditionalCostReason.unknown,
  ),
  additionalCostReasonLabel: json['additional_cost_reason_label'] as String?,
  additionalCostNote: json['additional_cost_note'] as String?,
  isCompensation: json['is_compensation'] as bool? ?? false,
  compensationReason: json['compensation_reason'] as String?,
  compensationReasonLabel: json['compensation_reason_label'] as String?,
  compensationNote: json['compensation_note'] as String?,
  compensatesOrderId: (json['compensates_order_id'] as num?)?.toInt(),
  compensatesOrderCode: json['compensates_order_code'] as String?,
  compensatedBy:
      (json['compensated_by'] as List<dynamic>?)
          ?.map((e) => SharedParcelOrder.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SharedParcelOrder>[],
  grandTotal: json['grand_total'] as String,
  paidAmount: json['paid_amount'] as String? ?? '0.00',
  writtenOffAmount: json['written_off_amount'] as String? ?? '0.00',
  carrierSettledAmount: json['carrier_settled_amount'] as String? ?? '0.00',
  excessAmount: json['excess_amount'] as String? ?? '0.00',
  excessRevenueAmount: json['excess_revenue_amount'] as String? ?? '0.00',
  remainingAmount: json['remaining_amount'] as String? ?? '0.00',
  paymentStatus:
      $enumDecodeNullable(
        _$PaymentStatusEnumMap,
        json['payment_status'],
        unknownValue: PaymentStatus.unknown,
      ) ??
      PaymentStatus.unpaid,
  paymentStatusLabel: json['payment_status_label'] as String? ?? '',
  hasUnrecordedMoney: json['has_unrecorded_money'] as bool? ?? false,
  collectedAmount: json['collected_amount'] as String?,
  customer: json['customer'] == null
      ? null
      : Customer.fromJson(json['customer'] as Map<String, dynamic>),
  regionId: (json['region_id'] as num?)?.toInt(),
  customerShopId: (json['customer_shop_id'] as num?)?.toInt(),
  regionName: json['region_name'] as String?,
  customerShopName: json['customer_shop_name'] as String?,
  recipientName: json['recipient_name'] as String?,
  recipientPhone: json['recipient_phone'] as String?,
  addressDetails: json['address_details'] as String?,
  notes: json['notes'] as String?,
  shippingCompany: json['shipping_company'] as String?,
  trackingNumber: json['tracking_number'] as String?,
  nawrisParcel: json['nawris_parcel'] == null
      ? null
      : NawrisParcelRef.fromJson(json['nawris_parcel'] as Map<String, dynamic>),
  courierPhone: json['courier_phone'] as String?,
  cancellationReason: json['cancellation_reason'] as String?,
  undoStatusTo: $enumDecodeNullable(
    _$OrderStatusEnumMap,
    json['undo_status_to'],
    unknownValue: OrderStatus.unknown,
  ),
  undoStatusToLabel: json['undo_status_to_label'] as String?,
  progress: json['progress'] == null
      ? OrderProgress.unknown
      : OrderProgress.fromJson(json['progress'] as Map<String, dynamic>),
  itemsAreEditable: json['items_are_editable'] as bool? ?? false,
  manageLines: json['manage_lines'] == null
      ? null
      : LineManagement.fromJson(json['manage_lines'] as Map<String, dynamic>),
  lineEdits: (json['line_edits'] as List<dynamic>?)
      ?.map((e) => OrderLineEdit.fromJson(e as Map<String, dynamic>))
      .toList(),
  itemEditsMoveStock: json['item_edits_move_stock'] as bool? ?? false,
  benchIsFixed: json['bench_is_fixed'] as bool? ?? false,
  designsAreEditable: json['designs_are_editable'] as bool? ?? false,
  destinationIsEditable: json['destination_is_editable'] as bool? ?? false,
  discountIsEditable: json['discount_is_editable'] as bool? ?? false,
  canChangeDeliveryPayer: json['can_change_delivery_payer'] as bool? ?? false,
  deliveryPayerWarnings:
      (json['delivery_payer_warnings'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  canChangeCompensation: json['can_change_compensation'] as bool? ?? false,
  canSetDesignFee: json['can_set_design_fee'] as bool? ?? false,
  itemsCount: (json['items_count'] as num?)?.toInt(),
  items: (json['items'] as List<dynamic>?)
      ?.map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  designs: (json['designs'] as List<dynamic>?)
      ?.map((e) => OrderDesign.fromJson(e as Map<String, dynamic>))
      .toList(),
  transitions: (json['transitions'] as List<dynamic>?)
      ?.map((e) => OrderTransitionRecord.fromJson(e as Map<String, dynamic>))
      .toList(),
  totalCogs: json['total_cogs'] as String?,
  grossProfit: json['gross_profit'] as String?,
  linesAwaitingVendorCost:
      (json['lines_awaiting_vendor_cost'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[],
  fulfillmentWarehouseId: (json['fulfillment_warehouse_id'] as num?)?.toInt(),
  stockDeductedAt: json['stock_deducted_at'] == null
      ? null
      : DateTime.parse(json['stock_deducted_at'] as String),
  vendorId: (json['vendor_id'] as num?)?.toInt(),
  vendorName: json['vendor_name'] as String?,
  manufacturingStartedAt: json['manufacturing_started_at'] == null
      ? null
      : DateTime.parse(json['manufacturing_started_at'] as String),
  totalWeight: json['total_weight'] as String?,
  placedAt: json['placed_at'] == null
      ? null
      : DateTime.parse(json['placed_at'] as String),
  deliveredAt: json['delivered_at'] == null
      ? null
      : DateTime.parse(json['delivered_at'] as String),
  settledAt: json['settled_at'] == null
      ? null
      : DateTime.parse(json['settled_at'] as String),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  deletedAt: json['deleted_at'] == null
      ? null
      : DateTime.parse(json['deleted_at'] as String),
  stockEffect: json['stock_effect'] == null
      ? null
      : StockEffect.fromJson(json['stock_effect'] as Map<String, dynamic>),
  createdBy: json['created_by'] == null
      ? null
      : OrderActor.fromJson(json['created_by'] as Map<String, dynamic>),
  bundle: json['bundle'] == null
      ? null
      : OrderBundleRef.fromJson(json['bundle'] as Map<String, dynamic>),
  printSchedule: json['print_schedule'] == null
      ? null
      : PrintScheduleTag.fromJson(
          json['print_schedule'] as Map<String, dynamic>,
        ),
  printBags: json['print_bags'] as String?,
  printKilos: json['print_kilos'] as String?,
);

Map<String, dynamic> _$OrderToJson(_Order instance) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'status': _$OrderStatusEnumMap[instance.status]!,
  'status_label': instance.statusLabel,
  'production_flow_label': instance.productionFlowLabel,
  'production_flow': _$OrderFlowEnumMap[instance.productionFlow]!,
  'is_final': instance.isFinal,
  'is_closed': instance.isClosed,
  'is_urgent': instance.isUrgent,
  'order_type': instance.orderType,
  'order_type_label': instance.orderTypeLabel,
  'is_late': instance.isLate,
  'ready_message_applies': instance.readyMessageApplies,
  'is_ready_message_sent': instance.isReadyMessageSent,
  'ready_message_sent_at': instance.readyMessageSentAt?.toIso8601String(),
  'ready_message_sent_by': instance.readyMessageSentBy?.toJson(),
  'ready_message_text': instance.readyMessageText,
  'return_message_applies': instance.returnMessageApplies,
  'is_return_message_sent': instance.isReturnMessageSent,
  'return_message_sent_at': instance.returnMessageSentAt?.toIso8601String(),
  'return_message_sent_by': instance.returnMessageSentBy?.toJson(),
  'return_message_text': instance.returnMessageText,
  'vendor_message_applies': instance.vendorMessageApplies,
  'is_vendor_message_sent': instance.isVendorMessageSent,
  'vendor_message_sent_at': instance.vendorMessageSentAt?.toIso8601String(),
  'vendor_message_sent_by': instance.vendorMessageSentBy?.toJson(),
  'vendor_message_text': instance.vendorMessageText,
  'courier_message_text': instance.courierMessageText,
  'deposit_expected_amount': instance.depositExpectedAmount,
  'deposit_expected_method': instance.depositExpectedMethod,
  'deposit_expected_method_label': instance.depositExpectedMethodLabel,
  'deposit_paid_at': instance.depositPaidAt?.toIso8601String(),
  'is_deposit_received': instance.isDepositReceived,
  'deposit_confirmed_at': instance.depositConfirmedAt?.toIso8601String(),
  'can_confirm_deposit': instance.canConfirmDeposit,
  'awaits_deposit_confirmation': instance.awaitsDepositConfirmation,
  'deposit_claimed_by': instance.depositClaimedBy?.toJson(),
  'deposit_confirmed_by': instance.depositConfirmedBy?.toJson(),
  'is_partially_delivered': instance.isPartiallyDelivered,
  'available_transitions': instance.availableTransitions
      .map((e) => e.toJson())
      .toList(),
  'customer_id': instance.customerId,
  'city_id': instance.cityId,
  'design_source': instance.designSource,
  'city_name': instance.cityName,
  'fulfilment_type_label': instance.fulfilmentTypeLabel,
  'is_office_pickup': instance.isOfficePickup,
  'design_source_label': instance.designSourceLabel,
  'items_total': instance.itemsTotal,
  'design_fee': instance.designFee,
  'invoice_design_fee': instance.invoiceDesignFee,
  'design_fee_is_auto': instance.designFeeIsAuto,
  'delivery_price': instance.deliveryPrice,
  'delivery_paid_by': instance.deliveryPaidBy,
  'delivery_paid_by_label': instance.deliveryPaidByLabel,
  'delivery_cost': instance.deliveryCost,
  'discount': instance.discount,
  'additional_cost': instance.additionalCost,
  'additional_cost_reason':
      _$AdditionalCostReasonEnumMap[instance.additionalCostReason],
  'additional_cost_reason_label': instance.additionalCostReasonLabel,
  'additional_cost_note': instance.additionalCostNote,
  'is_compensation': instance.isCompensation,
  'compensation_reason': instance.compensationReason,
  'compensation_reason_label': instance.compensationReasonLabel,
  'compensation_note': instance.compensationNote,
  'compensates_order_id': instance.compensatesOrderId,
  'compensates_order_code': instance.compensatesOrderCode,
  'compensated_by': instance.compensatedBy.map((e) => e.toJson()).toList(),
  'grand_total': instance.grandTotal,
  'paid_amount': instance.paidAmount,
  'written_off_amount': instance.writtenOffAmount,
  'carrier_settled_amount': instance.carrierSettledAmount,
  'excess_amount': instance.excessAmount,
  'excess_revenue_amount': instance.excessRevenueAmount,
  'remaining_amount': instance.remainingAmount,
  'payment_status': _$PaymentStatusEnumMap[instance.paymentStatus]!,
  'payment_status_label': instance.paymentStatusLabel,
  'has_unrecorded_money': instance.hasUnrecordedMoney,
  'collected_amount': instance.collectedAmount,
  'customer': instance.customer?.toJson(),
  'region_id': instance.regionId,
  'customer_shop_id': instance.customerShopId,
  'region_name': instance.regionName,
  'customer_shop_name': instance.customerShopName,
  'recipient_name': instance.recipientName,
  'recipient_phone': instance.recipientPhone,
  'address_details': instance.addressDetails,
  'notes': instance.notes,
  'shipping_company': instance.shippingCompany,
  'tracking_number': instance.trackingNumber,
  'nawris_parcel': instance.nawrisParcel?.toJson(),
  'courier_phone': instance.courierPhone,
  'cancellation_reason': instance.cancellationReason,
  'undo_status_to': _$OrderStatusEnumMap[instance.undoStatusTo],
  'undo_status_to_label': instance.undoStatusToLabel,
  'progress': instance.progress.toJson(),
  'items_are_editable': instance.itemsAreEditable,
  'manage_lines': instance.manageLines?.toJson(),
  'line_edits': instance.lineEdits?.map((e) => e.toJson()).toList(),
  'item_edits_move_stock': instance.itemEditsMoveStock,
  'bench_is_fixed': instance.benchIsFixed,
  'designs_are_editable': instance.designsAreEditable,
  'destination_is_editable': instance.destinationIsEditable,
  'discount_is_editable': instance.discountIsEditable,
  'can_change_delivery_payer': instance.canChangeDeliveryPayer,
  'delivery_payer_warnings': instance.deliveryPayerWarnings,
  'can_change_compensation': instance.canChangeCompensation,
  'can_set_design_fee': instance.canSetDesignFee,
  'items_count': instance.itemsCount,
  'items': instance.items?.map((e) => e.toJson()).toList(),
  'designs': instance.designs?.map((e) => e.toJson()).toList(),
  'transitions': instance.transitions?.map((e) => e.toJson()).toList(),
  'total_cogs': instance.totalCogs,
  'gross_profit': instance.grossProfit,
  'lines_awaiting_vendor_cost': instance.linesAwaitingVendorCost,
  'fulfillment_warehouse_id': instance.fulfillmentWarehouseId,
  'stock_deducted_at': instance.stockDeductedAt?.toIso8601String(),
  'vendor_id': instance.vendorId,
  'vendor_name': instance.vendorName,
  'manufacturing_started_at': instance.manufacturingStartedAt
      ?.toIso8601String(),
  'total_weight': instance.totalWeight,
  'placed_at': instance.placedAt?.toIso8601String(),
  'delivered_at': instance.deliveredAt?.toIso8601String(),
  'settled_at': instance.settledAt?.toIso8601String(),
  'created_at': instance.createdAt?.toIso8601String(),
  'deleted_at': instance.deletedAt?.toIso8601String(),
  'stock_effect': instance.stockEffect?.toJson(),
  'created_by': instance.createdBy?.toJson(),
  'bundle': instance.bundle?.toJson(),
  'print_schedule': instance.printSchedule?.toJson(),
  'print_bags': instance.printBags,
  'print_kilos': instance.printKilos,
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

const _$OrderFlowEnumMap = {
  OrderFlow.standard: 'standard',
  OrderFlow.noProduction: 'no_production',
  OrderFlow.outsourced: 'outsourced',
  OrderFlow.unknown: 'unknown',
};

const _$AdditionalCostReasonEnumMap = {
  AdditionalCostReason.specialPackaging: 'special_packaging',
  AdditionalCostReason.extraService: 'extra_service',
  AdditionalCostReason.modification: 'modification',
  AdditionalCostReason.transport: 'transport',
  AdditionalCostReason.other: 'other',
  AdditionalCostReason.unknown: 'unknown',
};

const _$PaymentStatusEnumMap = {
  PaymentStatus.unpaid: 'unpaid',
  PaymentStatus.partiallyPaid: 'partially_paid',
  PaymentStatus.paid: 'paid',
  PaymentStatus.overpaid: 'overpaid',
  PaymentStatus.writtenOff: 'written_off',
  PaymentStatus.unknown: 'unknown',
};

_NawrisParcelRef _$NawrisParcelRefFromJson(Map<String, dynamic> json) =>
    _NawrisParcelRef(
      code: json['code'] as String,
      barCode: json['bar_code'] as String?,
      isOpen: json['is_open'] as bool? ?? false,
      sharedWith:
          (json['shared_with'] as List<dynamic>?)
              ?.map(
                (e) => SharedParcelOrder.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <SharedParcelOrder>[],
      moneyOutOfSync: json['money_out_of_sync'] as bool? ?? false,
      nawrisAsks: json['nawris_asks'] as String?,
      syncError: json['sync_error'] as String?,
      nawrisPayer: json['nawris_payer'] as String?,
    );

Map<String, dynamic> _$NawrisParcelRefToJson(_NawrisParcelRef instance) =>
    <String, dynamic>{
      'code': instance.code,
      'bar_code': instance.barCode,
      'is_open': instance.isOpen,
      'shared_with': instance.sharedWith.map((e) => e.toJson()).toList(),
      'money_out_of_sync': instance.moneyOutOfSync,
      'nawris_asks': instance.nawrisAsks,
      'sync_error': instance.syncError,
      'nawris_payer': instance.nawrisPayer,
    };

_SharedParcelOrder _$SharedParcelOrderFromJson(Map<String, dynamic> json) =>
    _SharedParcelOrder(
      id: (json['id'] as num).toInt(),
      code: json['code'] as String,
    );

Map<String, dynamic> _$SharedParcelOrderToJson(_SharedParcelOrder instance) =>
    <String, dynamic>{'id': instance.id, 'code': instance.code};

_OrderProgress _$OrderProgressFromJson(Map<String, dynamic> json) =>
    _OrderProgress(
      steps:
          (json['steps'] as List<dynamic>?)
              ?.map((e) => OrderStep.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <OrderStep>[],
      isDetour: json['is_detour'] as bool? ?? false,
    );

Map<String, dynamic> _$OrderProgressToJson(_OrderProgress instance) =>
    <String, dynamic>{
      'steps': instance.steps.map((e) => e.toJson()).toList(),
      'is_detour': instance.isDetour,
    };

_OrderStep _$OrderStepFromJson(Map<String, dynamic> json) => _OrderStep(
  status: json['status'] as String,
  label: json['label'] as String,
  state: json['state'] as String,
);

Map<String, dynamic> _$OrderStepToJson(_OrderStep instance) =>
    <String, dynamic>{
      'status': instance.status,
      'label': instance.label,
      'state': instance.state,
    };

_OrderTransition _$OrderTransitionFromJson(Map<String, dynamic> json) =>
    _OrderTransition(
      status: $enumDecode(
        _$OrderStatusEnumMap,
        json['status'],
        unknownValue: OrderStatus.unknown,
      ),
      label: json['label'] as String,
      requiresReason: json['requires_reason'] as bool? ?? false,
      fields:
          (json['fields'] as List<dynamic>?)
              ?.map((e) => TransitionField.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TransitionField>[],
    );

Map<String, dynamic> _$OrderTransitionToJson(_OrderTransition instance) =>
    <String, dynamic>{
      'status': _$OrderStatusEnumMap[instance.status]!,
      'label': instance.label,
      'requires_reason': instance.requiresReason,
      'fields': instance.fields.map((e) => e.toJson()).toList(),
    };

_OrderItem _$OrderItemFromJson(Map<String, dynamic> json) => _OrderItem(
  id: (json['id'] as num).toInt(),
  productId: (json['product_id'] as num).toInt(),
  productVariantId: (json['product_variant_id'] as num).toInt(),
  productName: json['product_name'] as String,
  variantLabel: json['variant_label'] as String,
  productCode: json['product_code'] as String?,
  productImage: json['product_image'] == null
      ? null
      : ProductImage.fromJson(json['product_image'] as Map<String, dynamic>),
  pricingUnitLabel: json['pricing_unit_label'] as String,
  quantity: json['quantity'] as String,
  shortageQuantity: json['shortage_quantity'] as String?,
  shortageWarehouseQuantity: json['shortage_warehouse_quantity'] as String?,
  undeliveredQuantity: json['undelivered_quantity'] as String?,
  undeliveredDisposition: json['undelivered_disposition'] as String?,
  undeliveredDispositionLabel: json['undelivered_disposition_label'] as String?,
  restockedQuantity: json['restocked_quantity'] as String?,
  deliveryLoss: json['delivery_loss'] as String?,
  billableQuantity: json['billable_quantity'] as String?,
  warehouseQuantity: json['warehouse_quantity'] as String?,
  unitPrice: json['unit_price'] as String?,
  lineTotal: json['line_total'] as String?,
  materialCost: json['material_cost'] as String?,
  materialCostActual: json['material_cost_actual'] as String?,
  stockPurchasedAt: json['stock_purchased_at'] as String?,
  laborCost: json['labor_cost'] as String?,
  overheadCost: json['overhead_cost'] as String?,
  cogs: json['cogs'] as String?,
  unitMaterialCost: json['unit_material_cost'] as String?,
  stockUnitLabel: json['stock_unit_label'] as String?,
  isStockedInAnotherUnit: json['is_stocked_in_another_unit'] as bool?,
  weight: json['weight'] as String?,
  unitCost: json['unit_cost'] as String?,
  outsourcingCost: json['outsourcing_cost'] as String?,
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$OrderItemToJson(_OrderItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'product_id': instance.productId,
      'product_variant_id': instance.productVariantId,
      'product_name': instance.productName,
      'variant_label': instance.variantLabel,
      'product_code': instance.productCode,
      'product_image': instance.productImage?.toJson(),
      'pricing_unit_label': instance.pricingUnitLabel,
      'quantity': instance.quantity,
      'shortage_quantity': instance.shortageQuantity,
      'shortage_warehouse_quantity': instance.shortageWarehouseQuantity,
      'undelivered_quantity': instance.undeliveredQuantity,
      'undelivered_disposition': instance.undeliveredDisposition,
      'undelivered_disposition_label': instance.undeliveredDispositionLabel,
      'restocked_quantity': instance.restockedQuantity,
      'delivery_loss': instance.deliveryLoss,
      'billable_quantity': instance.billableQuantity,
      'warehouse_quantity': instance.warehouseQuantity,
      'unit_price': instance.unitPrice,
      'line_total': instance.lineTotal,
      'material_cost': instance.materialCost,
      'material_cost_actual': instance.materialCostActual,
      'stock_purchased_at': instance.stockPurchasedAt,
      'labor_cost': instance.laborCost,
      'overhead_cost': instance.overheadCost,
      'cogs': instance.cogs,
      'unit_material_cost': instance.unitMaterialCost,
      'stock_unit_label': instance.stockUnitLabel,
      'is_stocked_in_another_unit': instance.isStockedInAnotherUnit,
      'weight': instance.weight,
      'unit_cost': instance.unitCost,
      'outsourcing_cost': instance.outsourcingCost,
      'notes': instance.notes,
    };

_OrderDesign _$OrderDesignFromJson(Map<String, dynamic> json) => _OrderDesign(
  id: (json['id'] as num).toInt(),
  version: (json['version'] as num).toInt(),
  status: json['status'] as String,
  statusLabel: json['status_label'] as String,
  isReviewed: json['is_reviewed'] as bool? ?? false,
  design: json['design'] == null
      ? null
      : CustomerDesign.fromJson(json['design'] as Map<String, dynamic>),
  rejectionReason: json['rejection_reason'] as String?,
  notes: json['notes'] as String?,
  printColors: json['print_colors'] == null
      ? const <PrintColor>[]
      : PrintColor.listFromJson(json['print_colors']),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$OrderDesignToJson(_OrderDesign instance) =>
    <String, dynamic>{
      'id': instance.id,
      'version': instance.version,
      'status': instance.status,
      'status_label': instance.statusLabel,
      'is_reviewed': instance.isReviewed,
      'design': instance.design?.toJson(),
      'rejection_reason': instance.rejectionReason,
      'notes': instance.notes,
      'print_colors': PrintColor.listToJson(instance.printColors),
      'created_at': instance.createdAt?.toIso8601String(),
    };

_OrderActor _$OrderActorFromJson(Map<String, dynamic> json) =>
    _OrderActor(id: (json['id'] as num).toInt(), name: json['name'] as String);

Map<String, dynamic> _$OrderActorToJson(_OrderActor instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

_OrderTransitionRecord _$OrderTransitionRecordFromJson(
  Map<String, dynamic> json,
) => _OrderTransitionRecord(
  id: (json['id'] as num).toInt(),
  fromStatusLabel: json['from_status_label'] as String?,
  toStatus:
      $enumDecodeNullable(
        _$OrderStatusEnumMap,
        json['to_status'],
        unknownValue: OrderStatus.unknown,
      ) ??
      OrderStatus.unknown,
  toStatusLabel: json['to_status_label'] as String,
  reason: json['reason'] as String?,
  user: json['user'] == null
      ? null
      : OrderActor.fromJson(json['user'] as Map<String, dynamic>),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$OrderTransitionRecordToJson(
  _OrderTransitionRecord instance,
) => <String, dynamic>{
  'id': instance.id,
  'from_status_label': instance.fromStatusLabel,
  'to_status': _$OrderStatusEnumMap[instance.toStatus]!,
  'to_status_label': instance.toStatusLabel,
  'reason': instance.reason,
  'user': instance.user?.toJson(),
  'created_at': instance.createdAt?.toIso8601String(),
};
