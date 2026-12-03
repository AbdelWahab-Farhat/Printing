// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profit_and_loss_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProfitAndLossSummary _$ProfitAndLossSummaryFromJson(
  Map<String, dynamic> json,
) => _ProfitAndLossSummary(
  period: PnlPeriod.fromJson(json['period'] as Map<String, dynamic>),
  revenue: PnlRevenue.fromJson(json['revenue'] as Map<String, dynamic>),
  costOfGoodsSold: PnlCostOfGoodsSold.fromJson(
    json['cost_of_goods_sold'] as Map<String, dynamic>,
  ),
  grossProfit: json['gross_profit'] as String,
  deliveryCosts: json['delivery_costs'] as String?,
  operatingExpenses: json['operating_expenses'] == null
      ? null
      : PnlOperatingExpenses.fromJson(
          json['operating_expenses'] as Map<String, dynamic>,
        ),
  netProfit: json['net_profit'] as String?,
  ratios: json['ratios'] == null
      ? null
      : PnlRatios.fromJson(json['ratios'] as Map<String, dynamic>),
  previous: json['previous'] == null
      ? null
      : PnlPreviousPeriod.fromJson(json['previous'] as Map<String, dynamic>),
  changes: json['changes'] == null
      ? null
      : PnlChanges.fromJson(json['changes'] as Map<String, dynamic>),
  cashCollected: json['cash_collected'] as String,
  writeOffs: json['write_offs'] as String?,
  losses: json['losses'] == null
      ? null
      : PnlLosses.fromJson(json['losses'] as Map<String, dynamic>),
  ordersRecognized: (json['orders_recognized'] as num).toInt(),
);

Map<String, dynamic> _$ProfitAndLossSummaryToJson(
  _ProfitAndLossSummary instance,
) => <String, dynamic>{
  'period': instance.period.toJson(),
  'revenue': instance.revenue.toJson(),
  'cost_of_goods_sold': instance.costOfGoodsSold.toJson(),
  'gross_profit': instance.grossProfit,
  'delivery_costs': instance.deliveryCosts,
  'operating_expenses': instance.operatingExpenses?.toJson(),
  'net_profit': instance.netProfit,
  'ratios': instance.ratios?.toJson(),
  'previous': instance.previous?.toJson(),
  'changes': instance.changes?.toJson(),
  'cash_collected': instance.cashCollected,
  'write_offs': instance.writeOffs,
  'losses': instance.losses?.toJson(),
  'orders_recognized': instance.ordersRecognized,
};

_PnlPeriod _$PnlPeriodFromJson(Map<String, dynamic> json) =>
    _PnlPeriod(from: json['from'] as String, to: json['to'] as String);

Map<String, dynamic> _$PnlPeriodToJson(_PnlPeriod instance) =>
    <String, dynamic>{'from': instance.from, 'to': instance.to};

_PnlRevenue _$PnlRevenueFromJson(Map<String, dynamic> json) => _PnlRevenue(
  product: json['product'] as String,
  service: json['service'] as String,
  additional: json['additional'] as String?,
  gross: json['gross'] as String?,
  discount: json['discount'] as String?,
  total: json['total'] as String,
);

Map<String, dynamic> _$PnlRevenueToJson(_PnlRevenue instance) =>
    <String, dynamic>{
      'product': instance.product,
      'service': instance.service,
      'additional': instance.additional,
      'gross': instance.gross,
      'discount': instance.discount,
      'total': instance.total,
    };

_PnlOperatingExpenses _$PnlOperatingExpensesFromJson(
  Map<String, dynamic> json,
) => _PnlOperatingExpenses(
  lines: (json['lines'] as List<dynamic>)
      .map((e) => PnlExpenseLine.fromJson(e as Map<String, dynamic>))
      .toList(),
  total: json['total'] as String,
);

Map<String, dynamic> _$PnlOperatingExpensesToJson(
  _PnlOperatingExpenses instance,
) => <String, dynamic>{
  'lines': instance.lines.map((e) => e.toJson()).toList(),
  'total': instance.total,
};

_PnlExpenseLine _$PnlExpenseLineFromJson(Map<String, dynamic> json) =>
    _PnlExpenseLine(
      categoryId: (json['category_id'] as num).toInt(),
      name: json['name'] as String,
      amount: json['amount'] as String,
    );

Map<String, dynamic> _$PnlExpenseLineToJson(_PnlExpenseLine instance) =>
    <String, dynamic>{
      'category_id': instance.categoryId,
      'name': instance.name,
      'amount': instance.amount,
    };

_PnlRatios _$PnlRatiosFromJson(Map<String, dynamic> json) => _PnlRatios(
  grossMargin: json['gross_margin'] as String?,
  netMargin: json['net_margin'] as String?,
  discountShare: json['discount_share'] as String?,
);

Map<String, dynamic> _$PnlRatiosToJson(_PnlRatios instance) =>
    <String, dynamic>{
      'gross_margin': instance.grossMargin,
      'net_margin': instance.netMargin,
      'discount_share': instance.discountShare,
    };

_PnlPreviousPeriod _$PnlPreviousPeriodFromJson(Map<String, dynamic> json) =>
    _PnlPreviousPeriod(
      period: PnlPeriod.fromJson(json['period'] as Map<String, dynamic>),
      revenueTotal: json['revenue_total'] as String,
      costTotal: json['cost_total'] as String,
      grossProfit: json['gross_profit'] as String,
      operatingExpensesTotal: json['operating_expenses_total'] as String,
      netProfit: json['net_profit'] as String,
      ordersRecognized: (json['orders_recognized'] as num).toInt(),
    );

Map<String, dynamic> _$PnlPreviousPeriodToJson(_PnlPreviousPeriod instance) =>
    <String, dynamic>{
      'period': instance.period.toJson(),
      'revenue_total': instance.revenueTotal,
      'cost_total': instance.costTotal,
      'gross_profit': instance.grossProfit,
      'operating_expenses_total': instance.operatingExpensesTotal,
      'net_profit': instance.netProfit,
      'orders_recognized': instance.ordersRecognized,
    };

_PnlChanges _$PnlChangesFromJson(Map<String, dynamic> json) => _PnlChanges(
  revenue: json['revenue'] as String?,
  cost: json['cost'] as String?,
  grossProfit: json['gross_profit'] as String?,
  netProfit: json['net_profit'] as String?,
);

Map<String, dynamic> _$PnlChangesToJson(_PnlChanges instance) =>
    <String, dynamic>{
      'revenue': instance.revenue,
      'cost': instance.cost,
      'gross_profit': instance.grossProfit,
      'net_profit': instance.netProfit,
    };

_PnlLosses _$PnlLossesFromJson(Map<String, dynamic> json) => _PnlLosses(
  scrap: json['scrap'] as String,
  partialDelivery: json['partial_delivery'] as String,
  compensation: json['compensation'] as String?,
  total: json['total'] as String,
);

Map<String, dynamic> _$PnlLossesToJson(_PnlLosses instance) =>
    <String, dynamic>{
      'scrap': instance.scrap,
      'partial_delivery': instance.partialDelivery,
      'compensation': instance.compensation,
      'total': instance.total,
    };

_PnlCostOfGoodsSold _$PnlCostOfGoodsSoldFromJson(Map<String, dynamic> json) =>
    _PnlCostOfGoodsSold(
      material: json['material'] as String,
      labor: json['labor'] as String,
      overhead: json['overhead'] as String,
      total: json['total'] as String,
    );

Map<String, dynamic> _$PnlCostOfGoodsSoldToJson(_PnlCostOfGoodsSold instance) =>
    <String, dynamic>{
      'material': instance.material,
      'labor': instance.labor,
      'overhead': instance.overhead,
      'total': instance.total,
    };
