// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PurchaseOrder _$PurchaseOrderFromJson(
  Map<String, dynamic> json,
) => _PurchaseOrder(
  id: (json['id'] as num).toInt(),
  vendorId: (json['vendor_id'] as num).toInt(),
  vendor: json['vendor'] == null
      ? null
      : ArrivalRef.fromJson(json['vendor'] as Map<String, dynamic>),
  warehouseId: (json['warehouse_id'] as num?)?.toInt(),
  warehouse: json['warehouse'] == null
      ? null
      : ArrivalRef.fromJson(json['warehouse'] as Map<String, dynamic>),
  status: $enumDecode(
    _$PurchaseOrderStatusEnumMap,
    json['status'],
    unknownValue: PurchaseOrderStatus.unknown,
  ),
  statusLabel: json['status_label'] as String,
  currencyCode: json['currency'] as String? ?? 'LYD',
  arrivalRate: json['arrival_rate'] as String?,
  systemUsdRate: json['system_usd_rate'] as String?,
  fundingRate: json['funding_rate'] as String?,
  rateDifference: json['rate_difference'] == null
      ? null
      : PurchaseOrderRateDifference.fromJson(
          json['rate_difference'] as Map<String, dynamic>,
        ),
  orderDate: json['order_date'] as String,
  expectedDate: json['expected_date'] as String?,
  notes: json['notes'] as String?,
  totalAmount: json['total_amount'] as String?,
  totalAdditionalCost: json['total_additional_cost'] as String?,
  vendorAmount: json['vendor_amount'] as String?,
  additionalCosts:
      (json['additional_costs'] as List<dynamic>?)
          ?.map(
            (e) =>
                PurchaseOrderAdditionalCost.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <PurchaseOrderAdditionalCost>[],
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => PurchaseOrderItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PurchaseOrderItem>[],
  investorFunding:
      (json['investor_funding'] as List<dynamic>?)
          ?.map((e) => PurchaseOrderFunding.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PurchaseOrderFunding>[],
  defaultInvestorProfitSharePercent:
      json['default_investor_profit_share_percent'] as String?,
  receiptReversibleUntil: json['receipt_reversible_until'] == null
      ? null
      : DateTime.parse(json['receipt_reversible_until'] as String),
  canReverseReceipt: json['can_reverse_receipt'] as bool? ?? false,
  returns:
      (json['returns'] as List<dynamic>?)
          ?.map((e) => PurchaseOrderReturn.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PurchaseOrderReturn>[],
  returnState: json['return_state'] as String? ?? 'none',
  canReturn: json['can_return'] as bool? ?? false,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$PurchaseOrderToJson(
  _PurchaseOrder instance,
) => <String, dynamic>{
  'id': instance.id,
  'vendor_id': instance.vendorId,
  'vendor': instance.vendor?.toJson(),
  'warehouse_id': instance.warehouseId,
  'warehouse': instance.warehouse?.toJson(),
  'status': _$PurchaseOrderStatusEnumMap[instance.status]!,
  'status_label': instance.statusLabel,
  'currency': instance.currencyCode,
  'arrival_rate': instance.arrivalRate,
  'system_usd_rate': instance.systemUsdRate,
  'funding_rate': instance.fundingRate,
  'rate_difference': instance.rateDifference?.toJson(),
  'order_date': instance.orderDate,
  'expected_date': instance.expectedDate,
  'notes': instance.notes,
  'total_amount': instance.totalAmount,
  'total_additional_cost': instance.totalAdditionalCost,
  'vendor_amount': instance.vendorAmount,
  'additional_costs': instance.additionalCosts.map((e) => e.toJson()).toList(),
  'items': instance.items.map((e) => e.toJson()).toList(),
  'investor_funding': instance.investorFunding.map((e) => e.toJson()).toList(),
  'default_investor_profit_share_percent':
      instance.defaultInvestorProfitSharePercent,
  'receipt_reversible_until': instance.receiptReversibleUntil
      ?.toIso8601String(),
  'can_reverse_receipt': instance.canReverseReceipt,
  'returns': instance.returns.map((e) => e.toJson()).toList(),
  'return_state': instance.returnState,
  'can_return': instance.canReturn,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

const _$PurchaseOrderStatusEnumMap = {
  PurchaseOrderStatus.fresh: 'new',
  PurchaseOrderStatus.arrived: 'arrived',
  PurchaseOrderStatus.completed: 'completed',
  PurchaseOrderStatus.cancelled: 'cancelled',
  PurchaseOrderStatus.unknown: 'unknown',
};

_PurchaseOrderRateDifference _$PurchaseOrderRateDifferenceFromJson(
  Map<String, dynamic> json,
) => _PurchaseOrderRateDifference(
  fundingRate: json['funding_rate'] as String,
  arrivalRate: json['arrival_rate'] as String,
  perDollar: json['per_dollar'] as String,
  direction: json['direction'] as String,
  fundedDollars: json['funded_dollars'] as String,
  dinars: json['dinars'] as String,
);

Map<String, dynamic> _$PurchaseOrderRateDifferenceToJson(
  _PurchaseOrderRateDifference instance,
) => <String, dynamic>{
  'funding_rate': instance.fundingRate,
  'arrival_rate': instance.arrivalRate,
  'per_dollar': instance.perDollar,
  'direction': instance.direction,
  'funded_dollars': instance.fundedDollars,
  'dinars': instance.dinars,
};

_PurchaseOrderAdditionalCost _$PurchaseOrderAdditionalCostFromJson(
  Map<String, dynamic> json,
) => _PurchaseOrderAdditionalCost(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  amount: json['amount'] as String,
  currencyCode: json['currency'] as String? ?? 'LYD',
  stockArrivalId: (json['stock_arrival_id'] as num?)?.toInt(),
  treasuryAccountId: (json['treasury_account_id'] as num?)?.toInt(),
  treasuryAccount: json['treasury_account'] == null
      ? null
      : PaymentAccountRef.fromJson(
          json['treasury_account'] as Map<String, dynamic>,
        ),
  refundableAmount: json['refundable_amount'] as String?,
  refunds:
      (json['refunds'] as List<dynamic>?)
          ?.map(
            (e) => PurchaseOrderCostRefund.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <PurchaseOrderCostRefund>[],
);

Map<String, dynamic> _$PurchaseOrderAdditionalCostToJson(
  _PurchaseOrderAdditionalCost instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'amount': instance.amount,
  'currency': instance.currencyCode,
  'stock_arrival_id': instance.stockArrivalId,
  'treasury_account_id': instance.treasuryAccountId,
  'treasury_account': instance.treasuryAccount?.toJson(),
  'refundable_amount': instance.refundableAmount,
  'refunds': instance.refunds.map((e) => e.toJson()).toList(),
};

_PurchaseOrderCostRefund _$PurchaseOrderCostRefundFromJson(
  Map<String, dynamic> json,
) => _PurchaseOrderCostRefund(
  id: (json['id'] as num).toInt(),
  amount: json['amount'] as String,
  reason: json['reason'] as String,
  recordedByName: json['recorded_by_name'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  isReversed: json['is_reversed'] as bool? ?? false,
  reversalReason: json['reversal_reason'] as String?,
);

Map<String, dynamic> _$PurchaseOrderCostRefundToJson(
  _PurchaseOrderCostRefund instance,
) => <String, dynamic>{
  'id': instance.id,
  'amount': instance.amount,
  'reason': instance.reason,
  'recorded_by_name': instance.recordedByName,
  'created_at': instance.createdAt?.toIso8601String(),
  'is_reversed': instance.isReversed,
  'reversal_reason': instance.reversalReason,
};

_PurchaseOrderReturn _$PurchaseOrderReturnFromJson(Map<String, dynamic> json) =>
    _PurchaseOrderReturn(
      id: (json['id'] as num).toInt(),
      warehouse: json['warehouse'] == null
          ? null
          : ArrivalRef.fromJson(json['warehouse'] as Map<String, dynamic>),
      refundMode: json['refund_mode'] as String,
      refundModeLabel: json['refund_mode_label'] as String?,
      refundAmount: json['refund_amount'] as String,
      stockValue: json['stock_value'] as String? ?? '0.00',
      lostValue: json['lost_value'] as String? ?? '0.00',
      fundLostValue: json['fund_lost_value'] as String?,
      lossBorneByLabel: json['loss_borne_by_label'] as String?,
      rate: json['rate'] as String?,
      reason: json['reason'] as String,
      returnedAt: json['returned_at'] == null
          ? null
          : DateTime.parse(json['returned_at'] as String),
      recordedByName: json['recorded_by_name'] as String?,
      isReversed: json['is_reversed'] as bool? ?? false,
      reversalReason: json['reversal_reason'] as String?,
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (e) =>
                    PurchaseOrderReturnLine.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <PurchaseOrderReturnLine>[],
    );

Map<String, dynamic> _$PurchaseOrderReturnToJson(
  _PurchaseOrderReturn instance,
) => <String, dynamic>{
  'id': instance.id,
  'warehouse': instance.warehouse?.toJson(),
  'refund_mode': instance.refundMode,
  'refund_mode_label': instance.refundModeLabel,
  'refund_amount': instance.refundAmount,
  'stock_value': instance.stockValue,
  'lost_value': instance.lostValue,
  'fund_lost_value': instance.fundLostValue,
  'loss_borne_by_label': instance.lossBorneByLabel,
  'rate': instance.rate,
  'reason': instance.reason,
  'returned_at': instance.returnedAt?.toIso8601String(),
  'recorded_by_name': instance.recordedByName,
  'is_reversed': instance.isReversed,
  'reversal_reason': instance.reversalReason,
  'items': instance.items.map((e) => e.toJson()).toList(),
};

_PurchaseOrderReturnLine _$PurchaseOrderReturnLineFromJson(
  Map<String, dynamic> json,
) => _PurchaseOrderReturnLine(
  purchaseOrderItemId: (json['purchase_order_item_id'] as num).toInt(),
  stockItemId: (json['stock_item_id'] as num).toInt(),
  stockItemName: json['stock_item_name'] as String?,
  quantity: json['quantity'] as String,
  refundAmount: json['refund_amount'] as String,
);

Map<String, dynamic> _$PurchaseOrderReturnLineToJson(
  _PurchaseOrderReturnLine instance,
) => <String, dynamic>{
  'purchase_order_item_id': instance.purchaseOrderItemId,
  'stock_item_id': instance.stockItemId,
  'stock_item_name': instance.stockItemName,
  'quantity': instance.quantity,
  'refund_amount': instance.refundAmount,
};

_PurchaseOrderItem _$PurchaseOrderItemFromJson(Map<String, dynamic> json) =>
    _PurchaseOrderItem(
      id: (json['id'] as num).toInt(),
      stockItemId: (json['stock_item_id'] as num).toInt(),
      stockItem: json['stock_item'] == null
          ? null
          : StockItemRef.fromJson(json['stock_item'] as Map<String, dynamic>),
      quantityOrdered: json['quantity_ordered'] as String,
      quantityReceived: json['quantity_received'] as String,
      quantityRemaining: json['quantity_remaining'] as String,
      quantityOverReceived:
          json['quantity_over_received'] as String? ?? '0.000',
      baseTotalCost: json['base_total_cost'] as String?,
      baseUnitCost: json['base_unit_cost'] as String?,
      allocatedAdditionalCost: json['allocated_additional_cost'] as String?,
      finalUnitCost: json['final_unit_cost'] as String?,
      finalTotalCost: json['final_total_cost'] as String?,
      arrivalAdditionalCost: json['arrival_additional_cost'] as String?,
      landedUnitCost: json['landed_unit_cost'] as String?,
      quantityReturned: json['quantity_returned'] as String? ?? '0',
      unit: json['unit'] as String?,
      unitLabel: json['unit_label'] as String?,
    );

Map<String, dynamic> _$PurchaseOrderItemToJson(_PurchaseOrderItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'stock_item_id': instance.stockItemId,
      'stock_item': instance.stockItem?.toJson(),
      'quantity_ordered': instance.quantityOrdered,
      'quantity_received': instance.quantityReceived,
      'quantity_remaining': instance.quantityRemaining,
      'quantity_over_received': instance.quantityOverReceived,
      'base_total_cost': instance.baseTotalCost,
      'base_unit_cost': instance.baseUnitCost,
      'allocated_additional_cost': instance.allocatedAdditionalCost,
      'final_unit_cost': instance.finalUnitCost,
      'final_total_cost': instance.finalTotalCost,
      'arrival_additional_cost': instance.arrivalAdditionalCost,
      'landed_unit_cost': instance.landedUnitCost,
      'quantity_returned': instance.quantityReturned,
      'unit': instance.unit,
      'unit_label': instance.unitLabel,
    };

_PurchaseOrderFunding _$PurchaseOrderFundingFromJson(
  Map<String, dynamic> json,
) => _PurchaseOrderFunding(
  dealId: (json['deal_id'] as num).toInt(),
  code: json['code'] as String,
  isFund: json['is_fund'] as bool? ?? false,
  status: json['status'] as String,
  statusLabel: json['status_label'] as String,
  investorProfitSharePercent: json['investor_profit_share_percent'] as String,
  stockItemIds:
      (json['stock_item_ids'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[],
  investors:
      (json['investors'] as List<dynamic>?)
          ?.map((e) => PurchaseOrderFunder.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PurchaseOrderFunder>[],
);

Map<String, dynamic> _$PurchaseOrderFundingToJson(
  _PurchaseOrderFunding instance,
) => <String, dynamic>{
  'deal_id': instance.dealId,
  'code': instance.code,
  'is_fund': instance.isFund,
  'status': instance.status,
  'status_label': instance.statusLabel,
  'investor_profit_share_percent': instance.investorProfitSharePercent,
  'stock_item_ids': instance.stockItemIds,
  'investors': instance.investors.map((e) => e.toJson()).toList(),
};

_PurchaseOrderFunder _$PurchaseOrderFunderFromJson(Map<String, dynamic> json) =>
    _PurchaseOrderFunder(
      investorId: (json['investor_id'] as num).toInt(),
      name: json['name'] as String,
      committedAmount: json['committed_amount'] as String,
      sharePercent: json['share_percent'] as String,
    );

Map<String, dynamic> _$PurchaseOrderFunderToJson(
  _PurchaseOrderFunder instance,
) => <String, dynamic>{
  'investor_id': instance.investorId,
  'name': instance.name,
  'committed_amount': instance.committedAmount,
  'share_percent': instance.sharePercent,
};
