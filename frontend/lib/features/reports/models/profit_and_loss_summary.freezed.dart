// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profit_and_loss_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProfitAndLossSummary {

 PnlPeriod get period; PnlRevenue get revenue;@JsonKey(name: 'cost_of_goods_sold') PnlCostOfGoodsSold get costOfGoodsSold;@JsonKey(name: 'gross_profit') String get grossProfit;/// The courier's fee on the orders where we paid it — already taken off [grossProfit], and
/// not part of [costOfGoodsSold]. Null from a server that predates «التوصيل علينا».
@JsonKey(name: 'delivery_costs') String? get deliveryCosts;/// «المصاريف التشغيلية» — the running costs spent in the period, by category. Null from a
/// server that predates net profit.
@JsonKey(name: 'operating_expenses') PnlOperatingExpenses? get operatingExpenses;/// «صافي الربح» — [grossProfit] less [operatingExpenses]. Null with it.
@JsonKey(name: 'net_profit') String? get netProfit;/// Margins and the discount share, as the server rounded them. Null from an older server.
 PnlRatios? get ratios;/// The headline figures of the period before, for comparison. Null from an older server.
 PnlPreviousPeriod? get previous;/// How far each headline figure moved since [previous]. Null from an older server.
 PnlChanges? get changes;/// Money that came in over these same days — and nothing more than that. See [PnlPeriod]
/// for what the days mean and the class note on the screen for why it is never netted.
@JsonKey(name: 'cash_collected') String get cashCollected;/// What the business decided it will never collect — the difference on an order that came
/// back short, closed on the record rather than typed in as a payment nobody received.
///
/// **Not a loss, and deliberately not on the «الخسائر» card.** Nothing was made and nothing
/// was spoiled: a write-off forgives a receivable. This statement recognises revenue when
/// the order is delivered and carries no expense side at all, so there is nowhere in the
/// arithmetic above to hang a bad debt — which is why the server publishes it beside
/// [cashCollected] rather than inside [losses], and why it is read on the same
/// reconciliation shelf. A write-off that was undone is not counted.
///
/// Nullable for the reason [losses] is, and for one more: this key has been on the wire
/// since the write-off feature shipped and no screen in this app has ever read it.
@JsonKey(name: 'write_offs') String? get writeOffs;/// Goods this business made and never sold — تلف on the press, and what a customer left on
/// the counter.
///
/// **Reported, never subtracted.** Both figures are already inside [grossProfit] by
/// construction — the material left the shelf and its cost was recognised — so showing them
/// as a deduction would tell the same story twice and make the arithmetic on screen fail to
/// add up.
///
/// The one nullable field in this class, and for a reason the others are not: it is the one
/// key `ProfitAndLossSummaryQuery` did not always publish, so an app talking to a server
/// older than the feature still parses its report rather than failing on a missing block.
 PnlLosses? get losses;/// How many orders the revenue and cost blocks are actually about.
///
/// **The honest denominator, and the only integer in the payload.** Without it, an
/// all-zero report is unreadable: it could mean the shop delivered nothing, or it could
/// mean the period was typed wrong. A zero here beside a non-zero [cashCollected] is an
/// ordinary state — deposits taken against work not yet delivered — not a contradiction.
@JsonKey(name: 'orders_recognized') int get ordersRecognized;
/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfitAndLossSummaryCopyWith<ProfitAndLossSummary> get copyWith => _$ProfitAndLossSummaryCopyWithImpl<ProfitAndLossSummary>(this as ProfitAndLossSummary, _$identity);

  /// Serializes this ProfitAndLossSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProfitAndLossSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfitAndLossSummary&&(identical(other.period, _this.period) || other.period == _this.period)&&(identical(other.revenue, _this.revenue) || other.revenue == _this.revenue)&&(identical(other.costOfGoodsSold, _this.costOfGoodsSold) || other.costOfGoodsSold == _this.costOfGoodsSold)&&(identical(other.grossProfit, _this.grossProfit) || other.grossProfit == _this.grossProfit)&&(identical(other.deliveryCosts, _this.deliveryCosts) || other.deliveryCosts == _this.deliveryCosts)&&(identical(other.operatingExpenses, _this.operatingExpenses) || other.operatingExpenses == _this.operatingExpenses)&&(identical(other.netProfit, _this.netProfit) || other.netProfit == _this.netProfit)&&(identical(other.ratios, _this.ratios) || other.ratios == _this.ratios)&&(identical(other.previous, _this.previous) || other.previous == _this.previous)&&(identical(other.changes, _this.changes) || other.changes == _this.changes)&&(identical(other.cashCollected, _this.cashCollected) || other.cashCollected == _this.cashCollected)&&(identical(other.writeOffs, _this.writeOffs) || other.writeOffs == _this.writeOffs)&&(identical(other.losses, _this.losses) || other.losses == _this.losses)&&(identical(other.ordersRecognized, _this.ordersRecognized) || other.ordersRecognized == _this.ordersRecognized));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProfitAndLossSummary;
  return Object.hash(runtimeType,_this.period,_this.revenue,_this.costOfGoodsSold,_this.grossProfit,_this.deliveryCosts,_this.operatingExpenses,_this.netProfit,_this.ratios,_this.previous,_this.changes,_this.cashCollected,_this.writeOffs,_this.losses,_this.ordersRecognized);
}

@override
String toString() {
  final _this = this as ProfitAndLossSummary;
  return 'ProfitAndLossSummary(period: ${_this.period}, revenue: ${_this.revenue}, costOfGoodsSold: ${_this.costOfGoodsSold}, grossProfit: ${_this.grossProfit}, deliveryCosts: ${_this.deliveryCosts}, operatingExpenses: ${_this.operatingExpenses}, netProfit: ${_this.netProfit}, ratios: ${_this.ratios}, previous: ${_this.previous}, changes: ${_this.changes}, cashCollected: ${_this.cashCollected}, writeOffs: ${_this.writeOffs}, losses: ${_this.losses}, ordersRecognized: ${_this.ordersRecognized})';
}


}

/// @nodoc
abstract mixin class $ProfitAndLossSummaryCopyWith<$Res>  {
  factory $ProfitAndLossSummaryCopyWith(ProfitAndLossSummary value, $Res Function(ProfitAndLossSummary) _then) = _$ProfitAndLossSummaryCopyWithImpl;
@useResult
$Res call({
 PnlPeriod period, PnlRevenue revenue,@JsonKey(name: 'cost_of_goods_sold') PnlCostOfGoodsSold costOfGoodsSold,@JsonKey(name: 'gross_profit') String grossProfit,@JsonKey(name: 'delivery_costs') String? deliveryCosts,@JsonKey(name: 'operating_expenses') PnlOperatingExpenses? operatingExpenses,@JsonKey(name: 'net_profit') String? netProfit, PnlRatios? ratios, PnlPreviousPeriod? previous, PnlChanges? changes,@JsonKey(name: 'cash_collected') String cashCollected,@JsonKey(name: 'write_offs') String? writeOffs, PnlLosses? losses,@JsonKey(name: 'orders_recognized') int ordersRecognized
});


$PnlPeriodCopyWith<$Res> get period;$PnlRevenueCopyWith<$Res> get revenue;$PnlCostOfGoodsSoldCopyWith<$Res> get costOfGoodsSold;$PnlOperatingExpensesCopyWith<$Res>? get operatingExpenses;$PnlRatiosCopyWith<$Res>? get ratios;$PnlPreviousPeriodCopyWith<$Res>? get previous;$PnlChangesCopyWith<$Res>? get changes;$PnlLossesCopyWith<$Res>? get losses;

}
/// @nodoc
class _$ProfitAndLossSummaryCopyWithImpl<$Res>
    implements $ProfitAndLossSummaryCopyWith<$Res> {
  _$ProfitAndLossSummaryCopyWithImpl(this._self, this._then);

  final ProfitAndLossSummary _self;
  final $Res Function(ProfitAndLossSummary) _then;

/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? period = null,Object? revenue = null,Object? costOfGoodsSold = null,Object? grossProfit = null,Object? deliveryCosts = freezed,Object? operatingExpenses = freezed,Object? netProfit = freezed,Object? ratios = freezed,Object? previous = freezed,Object? changes = freezed,Object? cashCollected = null,Object? writeOffs = freezed,Object? losses = freezed,Object? ordersRecognized = null,}) {
  return _then(ProfitAndLossSummary(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as PnlPeriod,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as PnlRevenue,costOfGoodsSold: null == costOfGoodsSold ? _self.costOfGoodsSold : costOfGoodsSold // ignore: cast_nullable_to_non_nullable
as PnlCostOfGoodsSold,grossProfit: null == grossProfit ? _self.grossProfit : grossProfit // ignore: cast_nullable_to_non_nullable
as String,deliveryCosts: freezed == deliveryCosts ? _self.deliveryCosts : deliveryCosts // ignore: cast_nullable_to_non_nullable
as String?,operatingExpenses: freezed == operatingExpenses ? _self.operatingExpenses : operatingExpenses // ignore: cast_nullable_to_non_nullable
as PnlOperatingExpenses?,netProfit: freezed == netProfit ? _self.netProfit : netProfit // ignore: cast_nullable_to_non_nullable
as String?,ratios: freezed == ratios ? _self.ratios : ratios // ignore: cast_nullable_to_non_nullable
as PnlRatios?,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as PnlPreviousPeriod?,changes: freezed == changes ? _self.changes : changes // ignore: cast_nullable_to_non_nullable
as PnlChanges?,cashCollected: null == cashCollected ? _self.cashCollected : cashCollected // ignore: cast_nullable_to_non_nullable
as String,writeOffs: freezed == writeOffs ? _self.writeOffs : writeOffs // ignore: cast_nullable_to_non_nullable
as String?,losses: freezed == losses ? _self.losses : losses // ignore: cast_nullable_to_non_nullable
as PnlLosses?,ordersRecognized: null == ordersRecognized ? _self.ordersRecognized : ordersRecognized // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlPeriodCopyWith<$Res> get period {
  
  return $PnlPeriodCopyWith<$Res>(_self.period, (value) {
    return _then(_self.copyWith(period: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlRevenueCopyWith<$Res> get revenue {
  
  return $PnlRevenueCopyWith<$Res>(_self.revenue, (value) {
    return _then(_self.copyWith(revenue: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlCostOfGoodsSoldCopyWith<$Res> get costOfGoodsSold {
  
  return $PnlCostOfGoodsSoldCopyWith<$Res>(_self.costOfGoodsSold, (value) {
    return _then(_self.copyWith(costOfGoodsSold: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlOperatingExpensesCopyWith<$Res>? get operatingExpenses {
    if (_self.operatingExpenses == null) {
    return null;
  }

  return $PnlOperatingExpensesCopyWith<$Res>(_self.operatingExpenses!, (value) {
    return _then(_self.copyWith(operatingExpenses: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlRatiosCopyWith<$Res>? get ratios {
    if (_self.ratios == null) {
    return null;
  }

  return $PnlRatiosCopyWith<$Res>(_self.ratios!, (value) {
    return _then(_self.copyWith(ratios: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlPreviousPeriodCopyWith<$Res>? get previous {
    if (_self.previous == null) {
    return null;
  }

  return $PnlPreviousPeriodCopyWith<$Res>(_self.previous!, (value) {
    return _then(_self.copyWith(previous: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlChangesCopyWith<$Res>? get changes {
    if (_self.changes == null) {
    return null;
  }

  return $PnlChangesCopyWith<$Res>(_self.changes!, (value) {
    return _then(_self.copyWith(changes: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlLossesCopyWith<$Res>? get losses {
    if (_self.losses == null) {
    return null;
  }

  return $PnlLossesCopyWith<$Res>(_self.losses!, (value) {
    return _then(_self.copyWith(losses: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProfitAndLossSummary].
extension ProfitAndLossSummaryPatterns on ProfitAndLossSummary {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfitAndLossSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfitAndLossSummary() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfitAndLossSummary value)  $default,){
final _that = this;
switch (_that) {
case _ProfitAndLossSummary():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfitAndLossSummary value)?  $default,){
final _that = this;
switch (_that) {
case _ProfitAndLossSummary() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PnlPeriod period,  PnlRevenue revenue, @JsonKey(name: 'cost_of_goods_sold')  PnlCostOfGoodsSold costOfGoodsSold, @JsonKey(name: 'gross_profit')  String grossProfit, @JsonKey(name: 'delivery_costs')  String? deliveryCosts, @JsonKey(name: 'operating_expenses')  PnlOperatingExpenses? operatingExpenses, @JsonKey(name: 'net_profit')  String? netProfit,  PnlRatios? ratios,  PnlPreviousPeriod? previous,  PnlChanges? changes, @JsonKey(name: 'cash_collected')  String cashCollected, @JsonKey(name: 'write_offs')  String? writeOffs,  PnlLosses? losses, @JsonKey(name: 'orders_recognized')  int ordersRecognized)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfitAndLossSummary() when $default != null:
return $default(_that.period,_that.revenue,_that.costOfGoodsSold,_that.grossProfit,_that.deliveryCosts,_that.operatingExpenses,_that.netProfit,_that.ratios,_that.previous,_that.changes,_that.cashCollected,_that.writeOffs,_that.losses,_that.ordersRecognized);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PnlPeriod period,  PnlRevenue revenue, @JsonKey(name: 'cost_of_goods_sold')  PnlCostOfGoodsSold costOfGoodsSold, @JsonKey(name: 'gross_profit')  String grossProfit, @JsonKey(name: 'delivery_costs')  String? deliveryCosts, @JsonKey(name: 'operating_expenses')  PnlOperatingExpenses? operatingExpenses, @JsonKey(name: 'net_profit')  String? netProfit,  PnlRatios? ratios,  PnlPreviousPeriod? previous,  PnlChanges? changes, @JsonKey(name: 'cash_collected')  String cashCollected, @JsonKey(name: 'write_offs')  String? writeOffs,  PnlLosses? losses, @JsonKey(name: 'orders_recognized')  int ordersRecognized)  $default,) {final _that = this;
switch (_that) {
case _ProfitAndLossSummary():
return $default(_that.period,_that.revenue,_that.costOfGoodsSold,_that.grossProfit,_that.deliveryCosts,_that.operatingExpenses,_that.netProfit,_that.ratios,_that.previous,_that.changes,_that.cashCollected,_that.writeOffs,_that.losses,_that.ordersRecognized);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PnlPeriod period,  PnlRevenue revenue, @JsonKey(name: 'cost_of_goods_sold')  PnlCostOfGoodsSold costOfGoodsSold, @JsonKey(name: 'gross_profit')  String grossProfit, @JsonKey(name: 'delivery_costs')  String? deliveryCosts, @JsonKey(name: 'operating_expenses')  PnlOperatingExpenses? operatingExpenses, @JsonKey(name: 'net_profit')  String? netProfit,  PnlRatios? ratios,  PnlPreviousPeriod? previous,  PnlChanges? changes, @JsonKey(name: 'cash_collected')  String cashCollected, @JsonKey(name: 'write_offs')  String? writeOffs,  PnlLosses? losses, @JsonKey(name: 'orders_recognized')  int ordersRecognized)?  $default,) {final _that = this;
switch (_that) {
case _ProfitAndLossSummary() when $default != null:
return $default(_that.period,_that.revenue,_that.costOfGoodsSold,_that.grossProfit,_that.deliveryCosts,_that.operatingExpenses,_that.netProfit,_that.ratios,_that.previous,_that.changes,_that.cashCollected,_that.writeOffs,_that.losses,_that.ordersRecognized);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProfitAndLossSummary extends ProfitAndLossSummary {
  const _ProfitAndLossSummary({required this.period, required this.revenue, @JsonKey(name: 'cost_of_goods_sold') required this.costOfGoodsSold, @JsonKey(name: 'gross_profit') required this.grossProfit, @JsonKey(name: 'delivery_costs') this.deliveryCosts, @JsonKey(name: 'operating_expenses') this.operatingExpenses, @JsonKey(name: 'net_profit') this.netProfit, this.ratios, this.previous, this.changes, @JsonKey(name: 'cash_collected') required this.cashCollected, @JsonKey(name: 'write_offs') this.writeOffs, this.losses, @JsonKey(name: 'orders_recognized') required this.ordersRecognized}): super._();
  factory _ProfitAndLossSummary.fromJson(Map<String, dynamic> json) => _$ProfitAndLossSummaryFromJson(json);

@override final  PnlPeriod period;
@override final  PnlRevenue revenue;
@override@JsonKey(name: 'cost_of_goods_sold') final  PnlCostOfGoodsSold costOfGoodsSold;
@override@JsonKey(name: 'gross_profit') final  String grossProfit;
/// The courier's fee on the orders where we paid it — already taken off [grossProfit], and
/// not part of [costOfGoodsSold]. Null from a server that predates «التوصيل علينا».
@override@JsonKey(name: 'delivery_costs') final  String? deliveryCosts;
/// «المصاريف التشغيلية» — the running costs spent in the period, by category. Null from a
/// server that predates net profit.
@override@JsonKey(name: 'operating_expenses') final  PnlOperatingExpenses? operatingExpenses;
/// «صافي الربح» — [grossProfit] less [operatingExpenses]. Null with it.
@override@JsonKey(name: 'net_profit') final  String? netProfit;
/// Margins and the discount share, as the server rounded them. Null from an older server.
@override final  PnlRatios? ratios;
/// The headline figures of the period before, for comparison. Null from an older server.
@override final  PnlPreviousPeriod? previous;
/// How far each headline figure moved since [previous]. Null from an older server.
@override final  PnlChanges? changes;
/// Money that came in over these same days — and nothing more than that. See [PnlPeriod]
/// for what the days mean and the class note on the screen for why it is never netted.
@override@JsonKey(name: 'cash_collected') final  String cashCollected;
/// What the business decided it will never collect — the difference on an order that came
/// back short, closed on the record rather than typed in as a payment nobody received.
///
/// **Not a loss, and deliberately not on the «الخسائر» card.** Nothing was made and nothing
/// was spoiled: a write-off forgives a receivable. This statement recognises revenue when
/// the order is delivered and carries no expense side at all, so there is nowhere in the
/// arithmetic above to hang a bad debt — which is why the server publishes it beside
/// [cashCollected] rather than inside [losses], and why it is read on the same
/// reconciliation shelf. A write-off that was undone is not counted.
///
/// Nullable for the reason [losses] is, and for one more: this key has been on the wire
/// since the write-off feature shipped and no screen in this app has ever read it.
@override@JsonKey(name: 'write_offs') final  String? writeOffs;
/// Goods this business made and never sold — تلف on the press, and what a customer left on
/// the counter.
///
/// **Reported, never subtracted.** Both figures are already inside [grossProfit] by
/// construction — the material left the shelf and its cost was recognised — so showing them
/// as a deduction would tell the same story twice and make the arithmetic on screen fail to
/// add up.
///
/// The one nullable field in this class, and for a reason the others are not: it is the one
/// key `ProfitAndLossSummaryQuery` did not always publish, so an app talking to a server
/// older than the feature still parses its report rather than failing on a missing block.
@override final  PnlLosses? losses;
/// How many orders the revenue and cost blocks are actually about.
///
/// **The honest denominator, and the only integer in the payload.** Without it, an
/// all-zero report is unreadable: it could mean the shop delivered nothing, or it could
/// mean the period was typed wrong. A zero here beside a non-zero [cashCollected] is an
/// ordinary state — deposits taken against work not yet delivered — not a contradiction.
@override@JsonKey(name: 'orders_recognized') final  int ordersRecognized;

/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfitAndLossSummaryCopyWith<_ProfitAndLossSummary> get copyWith => __$ProfitAndLossSummaryCopyWithImpl<_ProfitAndLossSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfitAndLossSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfitAndLossSummary&&(identical(other.period, period) || other.period == period)&&(identical(other.revenue, revenue) || other.revenue == revenue)&&(identical(other.costOfGoodsSold, costOfGoodsSold) || other.costOfGoodsSold == costOfGoodsSold)&&(identical(other.grossProfit, grossProfit) || other.grossProfit == grossProfit)&&(identical(other.deliveryCosts, deliveryCosts) || other.deliveryCosts == deliveryCosts)&&(identical(other.operatingExpenses, operatingExpenses) || other.operatingExpenses == operatingExpenses)&&(identical(other.netProfit, netProfit) || other.netProfit == netProfit)&&(identical(other.ratios, ratios) || other.ratios == ratios)&&(identical(other.previous, previous) || other.previous == previous)&&(identical(other.changes, changes) || other.changes == changes)&&(identical(other.cashCollected, cashCollected) || other.cashCollected == cashCollected)&&(identical(other.writeOffs, writeOffs) || other.writeOffs == writeOffs)&&(identical(other.losses, losses) || other.losses == losses)&&(identical(other.ordersRecognized, ordersRecognized) || other.ordersRecognized == ordersRecognized));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,period,revenue,costOfGoodsSold,grossProfit,deliveryCosts,operatingExpenses,netProfit,ratios,previous,changes,cashCollected,writeOffs,losses,ordersRecognized);
}

@override
String toString() {
    return 'ProfitAndLossSummary(period: $period, revenue: $revenue, costOfGoodsSold: $costOfGoodsSold, grossProfit: $grossProfit, deliveryCosts: $deliveryCosts, operatingExpenses: $operatingExpenses, netProfit: $netProfit, ratios: $ratios, previous: $previous, changes: $changes, cashCollected: $cashCollected, writeOffs: $writeOffs, losses: $losses, ordersRecognized: $ordersRecognized)';
}


}

/// @nodoc
abstract mixin class _$ProfitAndLossSummaryCopyWith<$Res> implements $ProfitAndLossSummaryCopyWith<$Res> {
  factory _$ProfitAndLossSummaryCopyWith(_ProfitAndLossSummary value, $Res Function(_ProfitAndLossSummary) _then) = __$ProfitAndLossSummaryCopyWithImpl;
@override @useResult
$Res call({
 PnlPeriod period, PnlRevenue revenue,@JsonKey(name: 'cost_of_goods_sold') PnlCostOfGoodsSold costOfGoodsSold,@JsonKey(name: 'gross_profit') String grossProfit,@JsonKey(name: 'delivery_costs') String? deliveryCosts,@JsonKey(name: 'operating_expenses') PnlOperatingExpenses? operatingExpenses,@JsonKey(name: 'net_profit') String? netProfit, PnlRatios? ratios, PnlPreviousPeriod? previous, PnlChanges? changes,@JsonKey(name: 'cash_collected') String cashCollected,@JsonKey(name: 'write_offs') String? writeOffs, PnlLosses? losses,@JsonKey(name: 'orders_recognized') int ordersRecognized
});


@override $PnlPeriodCopyWith<$Res> get period;@override $PnlRevenueCopyWith<$Res> get revenue;@override $PnlCostOfGoodsSoldCopyWith<$Res> get costOfGoodsSold;@override $PnlOperatingExpensesCopyWith<$Res>? get operatingExpenses;@override $PnlRatiosCopyWith<$Res>? get ratios;@override $PnlPreviousPeriodCopyWith<$Res>? get previous;@override $PnlChangesCopyWith<$Res>? get changes;@override $PnlLossesCopyWith<$Res>? get losses;

}
/// @nodoc
class __$ProfitAndLossSummaryCopyWithImpl<$Res>
    implements _$ProfitAndLossSummaryCopyWith<$Res> {
  __$ProfitAndLossSummaryCopyWithImpl(this._self, this._then);

  final _ProfitAndLossSummary _self;
  final $Res Function(_ProfitAndLossSummary) _then;

/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? period = null,Object? revenue = null,Object? costOfGoodsSold = null,Object? grossProfit = null,Object? deliveryCosts = freezed,Object? operatingExpenses = freezed,Object? netProfit = freezed,Object? ratios = freezed,Object? previous = freezed,Object? changes = freezed,Object? cashCollected = null,Object? writeOffs = freezed,Object? losses = freezed,Object? ordersRecognized = null,}) {
  return _then(_ProfitAndLossSummary(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as PnlPeriod,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as PnlRevenue,costOfGoodsSold: null == costOfGoodsSold ? _self.costOfGoodsSold : costOfGoodsSold // ignore: cast_nullable_to_non_nullable
as PnlCostOfGoodsSold,grossProfit: null == grossProfit ? _self.grossProfit : grossProfit // ignore: cast_nullable_to_non_nullable
as String,deliveryCosts: freezed == deliveryCosts ? _self.deliveryCosts : deliveryCosts // ignore: cast_nullable_to_non_nullable
as String?,operatingExpenses: freezed == operatingExpenses ? _self.operatingExpenses : operatingExpenses // ignore: cast_nullable_to_non_nullable
as PnlOperatingExpenses?,netProfit: freezed == netProfit ? _self.netProfit : netProfit // ignore: cast_nullable_to_non_nullable
as String?,ratios: freezed == ratios ? _self.ratios : ratios // ignore: cast_nullable_to_non_nullable
as PnlRatios?,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as PnlPreviousPeriod?,changes: freezed == changes ? _self.changes : changes // ignore: cast_nullable_to_non_nullable
as PnlChanges?,cashCollected: null == cashCollected ? _self.cashCollected : cashCollected // ignore: cast_nullable_to_non_nullable
as String,writeOffs: freezed == writeOffs ? _self.writeOffs : writeOffs // ignore: cast_nullable_to_non_nullable
as String?,losses: freezed == losses ? _self.losses : losses // ignore: cast_nullable_to_non_nullable
as PnlLosses?,ordersRecognized: null == ordersRecognized ? _self.ordersRecognized : ordersRecognized // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlPeriodCopyWith<$Res> get period {
  
  return $PnlPeriodCopyWith<$Res>(_self.period, (value) {
    return _then(_self.copyWith(period: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlRevenueCopyWith<$Res> get revenue {
  
  return $PnlRevenueCopyWith<$Res>(_self.revenue, (value) {
    return _then(_self.copyWith(revenue: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlCostOfGoodsSoldCopyWith<$Res> get costOfGoodsSold {
  
  return $PnlCostOfGoodsSoldCopyWith<$Res>(_self.costOfGoodsSold, (value) {
    return _then(_self.copyWith(costOfGoodsSold: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlOperatingExpensesCopyWith<$Res>? get operatingExpenses {
    if (_self.operatingExpenses == null) {
    return null;
  }

  return $PnlOperatingExpensesCopyWith<$Res>(_self.operatingExpenses!, (value) {
    return _then(_self.copyWith(operatingExpenses: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlRatiosCopyWith<$Res>? get ratios {
    if (_self.ratios == null) {
    return null;
  }

  return $PnlRatiosCopyWith<$Res>(_self.ratios!, (value) {
    return _then(_self.copyWith(ratios: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlPreviousPeriodCopyWith<$Res>? get previous {
    if (_self.previous == null) {
    return null;
  }

  return $PnlPreviousPeriodCopyWith<$Res>(_self.previous!, (value) {
    return _then(_self.copyWith(previous: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlChangesCopyWith<$Res>? get changes {
    if (_self.changes == null) {
    return null;
  }

  return $PnlChangesCopyWith<$Res>(_self.changes!, (value) {
    return _then(_self.copyWith(changes: value));
  });
}/// Create a copy of ProfitAndLossSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlLossesCopyWith<$Res>? get losses {
    if (_self.losses == null) {
    return null;
  }

  return $PnlLossesCopyWith<$Res>(_self.losses!, (value) {
    return _then(_self.copyWith(losses: value));
  });
}
}


/// @nodoc
mixin _$PnlPeriod {

 String get from; String get to;
/// Create a copy of PnlPeriod
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PnlPeriodCopyWith<PnlPeriod> get copyWith => _$PnlPeriodCopyWithImpl<PnlPeriod>(this as PnlPeriod, _$identity);

  /// Serializes this PnlPeriod to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PnlPeriod;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PnlPeriod&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PnlPeriod;
  return Object.hash(runtimeType,_this.from,_this.to);
}

@override
String toString() {
  final _this = this as PnlPeriod;
  return 'PnlPeriod(from: ${_this.from}, to: ${_this.to})';
}


}

/// @nodoc
abstract mixin class $PnlPeriodCopyWith<$Res>  {
  factory $PnlPeriodCopyWith(PnlPeriod value, $Res Function(PnlPeriod) _then) = _$PnlPeriodCopyWithImpl;
@useResult
$Res call({
 String from, String to
});




}
/// @nodoc
class _$PnlPeriodCopyWithImpl<$Res>
    implements $PnlPeriodCopyWith<$Res> {
  _$PnlPeriodCopyWithImpl(this._self, this._then);

  final PnlPeriod _self;
  final $Res Function(PnlPeriod) _then;

/// Create a copy of PnlPeriod
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = null,Object? to = null,}) {
  return _then(PnlPeriod(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PnlPeriod].
extension PnlPeriodPatterns on PnlPeriod {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PnlPeriod value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PnlPeriod() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PnlPeriod value)  $default,){
final _that = this;
switch (_that) {
case _PnlPeriod():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PnlPeriod value)?  $default,){
final _that = this;
switch (_that) {
case _PnlPeriod() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String from,  String to)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PnlPeriod() when $default != null:
return $default(_that.from,_that.to);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String from,  String to)  $default,) {final _that = this;
switch (_that) {
case _PnlPeriod():
return $default(_that.from,_that.to);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String from,  String to)?  $default,) {final _that = this;
switch (_that) {
case _PnlPeriod() when $default != null:
return $default(_that.from,_that.to);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PnlPeriod extends PnlPeriod {
  const _PnlPeriod({required this.from, required this.to}): super._();
  factory _PnlPeriod.fromJson(Map<String, dynamic> json) => _$PnlPeriodFromJson(json);

@override final  String from;
@override final  String to;

/// Create a copy of PnlPeriod
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PnlPeriodCopyWith<_PnlPeriod> get copyWith => __$PnlPeriodCopyWithImpl<_PnlPeriod>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PnlPeriodToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PnlPeriod&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,from,to);
}

@override
String toString() {
    return 'PnlPeriod(from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class _$PnlPeriodCopyWith<$Res> implements $PnlPeriodCopyWith<$Res> {
  factory _$PnlPeriodCopyWith(_PnlPeriod value, $Res Function(_PnlPeriod) _then) = __$PnlPeriodCopyWithImpl;
@override @useResult
$Res call({
 String from, String to
});




}
/// @nodoc
class __$PnlPeriodCopyWithImpl<$Res>
    implements _$PnlPeriodCopyWith<$Res> {
  __$PnlPeriodCopyWithImpl(this._self, this._then);

  final _PnlPeriod _self;
  final $Res Function(_PnlPeriod) _then;

/// Create a copy of PnlPeriod
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = null,Object? to = null,}) {
  return _then(_PnlPeriod(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PnlRevenue {

/// The lines on every recognised order, added up.
 String get product;/// The design fee — but only where the design was ours to charge for.
///
/// A fee left on a customer-supplied design contributes `'0.00'` however large it is, since
/// the fee stays on the row when the source flips so that toggling it back does not lose
/// the number. It carries no cost anywhere in this system, deliberately, so there is no
/// service-cost row to go looking for.
 String get service;/// «التكلفة الإضافية» — packaging and similar charges the customer pays on top.
 String? get additional;/// «إجمالي المبيعات» — [product] + [service] + [additional], before the discount.
 String? get gross;/// «الخصومات» — taken off [gross]: money that was never going to come in.
 String? get discount; String get total;
/// Create a copy of PnlRevenue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PnlRevenueCopyWith<PnlRevenue> get copyWith => _$PnlRevenueCopyWithImpl<PnlRevenue>(this as PnlRevenue, _$identity);

  /// Serializes this PnlRevenue to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PnlRevenue;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PnlRevenue&&(identical(other.product, _this.product) || other.product == _this.product)&&(identical(other.service, _this.service) || other.service == _this.service)&&(identical(other.additional, _this.additional) || other.additional == _this.additional)&&(identical(other.gross, _this.gross) || other.gross == _this.gross)&&(identical(other.discount, _this.discount) || other.discount == _this.discount)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PnlRevenue;
  return Object.hash(runtimeType,_this.product,_this.service,_this.additional,_this.gross,_this.discount,_this.total);
}

@override
String toString() {
  final _this = this as PnlRevenue;
  return 'PnlRevenue(product: ${_this.product}, service: ${_this.service}, additional: ${_this.additional}, gross: ${_this.gross}, discount: ${_this.discount}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $PnlRevenueCopyWith<$Res>  {
  factory $PnlRevenueCopyWith(PnlRevenue value, $Res Function(PnlRevenue) _then) = _$PnlRevenueCopyWithImpl;
@useResult
$Res call({
 String product, String service, String? additional, String? gross, String? discount, String total
});




}
/// @nodoc
class _$PnlRevenueCopyWithImpl<$Res>
    implements $PnlRevenueCopyWith<$Res> {
  _$PnlRevenueCopyWithImpl(this._self, this._then);

  final PnlRevenue _self;
  final $Res Function(PnlRevenue) _then;

/// Create a copy of PnlRevenue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? product = null,Object? service = null,Object? additional = freezed,Object? gross = freezed,Object? discount = freezed,Object? total = null,}) {
  return _then(PnlRevenue(
product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as String,service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as String,additional: freezed == additional ? _self.additional : additional // ignore: cast_nullable_to_non_nullable
as String?,gross: freezed == gross ? _self.gross : gross // ignore: cast_nullable_to_non_nullable
as String?,discount: freezed == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as String?,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PnlRevenue].
extension PnlRevenuePatterns on PnlRevenue {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PnlRevenue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PnlRevenue() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PnlRevenue value)  $default,){
final _that = this;
switch (_that) {
case _PnlRevenue():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PnlRevenue value)?  $default,){
final _that = this;
switch (_that) {
case _PnlRevenue() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String product,  String service,  String? additional,  String? gross,  String? discount,  String total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PnlRevenue() when $default != null:
return $default(_that.product,_that.service,_that.additional,_that.gross,_that.discount,_that.total);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String product,  String service,  String? additional,  String? gross,  String? discount,  String total)  $default,) {final _that = this;
switch (_that) {
case _PnlRevenue():
return $default(_that.product,_that.service,_that.additional,_that.gross,_that.discount,_that.total);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String product,  String service,  String? additional,  String? gross,  String? discount,  String total)?  $default,) {final _that = this;
switch (_that) {
case _PnlRevenue() when $default != null:
return $default(_that.product,_that.service,_that.additional,_that.gross,_that.discount,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PnlRevenue extends PnlRevenue {
  const _PnlRevenue({required this.product, required this.service, this.additional, this.gross, this.discount, required this.total}): super._();
  factory _PnlRevenue.fromJson(Map<String, dynamic> json) => _$PnlRevenueFromJson(json);

/// The lines on every recognised order, added up.
@override final  String product;
/// The design fee — but only where the design was ours to charge for.
///
/// A fee left on a customer-supplied design contributes `'0.00'` however large it is, since
/// the fee stays on the row when the source flips so that toggling it back does not lose
/// the number. It carries no cost anywhere in this system, deliberately, so there is no
/// service-cost row to go looking for.
@override final  String service;
/// «التكلفة الإضافية» — packaging and similar charges the customer pays on top.
@override final  String? additional;
/// «إجمالي المبيعات» — [product] + [service] + [additional], before the discount.
@override final  String? gross;
/// «الخصومات» — taken off [gross]: money that was never going to come in.
@override final  String? discount;
@override final  String total;

/// Create a copy of PnlRevenue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PnlRevenueCopyWith<_PnlRevenue> get copyWith => __$PnlRevenueCopyWithImpl<_PnlRevenue>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PnlRevenueToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PnlRevenue&&(identical(other.product, product) || other.product == product)&&(identical(other.service, service) || other.service == service)&&(identical(other.additional, additional) || other.additional == additional)&&(identical(other.gross, gross) || other.gross == gross)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,product,service,additional,gross,discount,total);
}

@override
String toString() {
    return 'PnlRevenue(product: $product, service: $service, additional: $additional, gross: $gross, discount: $discount, total: $total)';
}


}

/// @nodoc
abstract mixin class _$PnlRevenueCopyWith<$Res> implements $PnlRevenueCopyWith<$Res> {
  factory _$PnlRevenueCopyWith(_PnlRevenue value, $Res Function(_PnlRevenue) _then) = __$PnlRevenueCopyWithImpl;
@override @useResult
$Res call({
 String product, String service, String? additional, String? gross, String? discount, String total
});




}
/// @nodoc
class __$PnlRevenueCopyWithImpl<$Res>
    implements _$PnlRevenueCopyWith<$Res> {
  __$PnlRevenueCopyWithImpl(this._self, this._then);

  final _PnlRevenue _self;
  final $Res Function(_PnlRevenue) _then;

/// Create a copy of PnlRevenue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? product = null,Object? service = null,Object? additional = freezed,Object? gross = freezed,Object? discount = freezed,Object? total = null,}) {
  return _then(_PnlRevenue(
product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as String,service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as String,additional: freezed == additional ? _self.additional : additional // ignore: cast_nullable_to_non_nullable
as String?,gross: freezed == gross ? _self.gross : gross // ignore: cast_nullable_to_non_nullable
as String?,discount: freezed == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as String?,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PnlOperatingExpenses {

 List<PnlExpenseLine> get lines; String get total;
/// Create a copy of PnlOperatingExpenses
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PnlOperatingExpensesCopyWith<PnlOperatingExpenses> get copyWith => _$PnlOperatingExpensesCopyWithImpl<PnlOperatingExpenses>(this as PnlOperatingExpenses, _$identity);

  /// Serializes this PnlOperatingExpenses to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PnlOperatingExpenses;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PnlOperatingExpenses&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PnlOperatingExpenses;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.lines),_this.total);
}

@override
String toString() {
  final _this = this as PnlOperatingExpenses;
  return 'PnlOperatingExpenses(lines: ${_this.lines}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $PnlOperatingExpensesCopyWith<$Res>  {
  factory $PnlOperatingExpensesCopyWith(PnlOperatingExpenses value, $Res Function(PnlOperatingExpenses) _then) = _$PnlOperatingExpensesCopyWithImpl;
@useResult
$Res call({
 List<PnlExpenseLine> lines, String total
});




}
/// @nodoc
class _$PnlOperatingExpensesCopyWithImpl<$Res>
    implements $PnlOperatingExpensesCopyWith<$Res> {
  _$PnlOperatingExpensesCopyWithImpl(this._self, this._then);

  final PnlOperatingExpenses _self;
  final $Res Function(PnlOperatingExpenses) _then;

/// Create a copy of PnlOperatingExpenses
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lines = null,Object? total = null,}) {
  return _then(PnlOperatingExpenses(
lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<PnlExpenseLine>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PnlOperatingExpenses].
extension PnlOperatingExpensesPatterns on PnlOperatingExpenses {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PnlOperatingExpenses value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PnlOperatingExpenses() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PnlOperatingExpenses value)  $default,){
final _that = this;
switch (_that) {
case _PnlOperatingExpenses():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PnlOperatingExpenses value)?  $default,){
final _that = this;
switch (_that) {
case _PnlOperatingExpenses() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PnlExpenseLine> lines,  String total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PnlOperatingExpenses() when $default != null:
return $default(_that.lines,_that.total);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PnlExpenseLine> lines,  String total)  $default,) {final _that = this;
switch (_that) {
case _PnlOperatingExpenses():
return $default(_that.lines,_that.total);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PnlExpenseLine> lines,  String total)?  $default,) {final _that = this;
switch (_that) {
case _PnlOperatingExpenses() when $default != null:
return $default(_that.lines,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PnlOperatingExpenses implements PnlOperatingExpenses {
  const _PnlOperatingExpenses({required  List<PnlExpenseLine> lines, required this.total}): _lines = lines;
  factory _PnlOperatingExpenses.fromJson(Map<String, dynamic> json) => _$PnlOperatingExpensesFromJson(json);

 final  List<PnlExpenseLine> _lines;
@override List<PnlExpenseLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

@override final  String total;

/// Create a copy of PnlOperatingExpenses
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PnlOperatingExpensesCopyWith<_PnlOperatingExpenses> get copyWith => __$PnlOperatingExpensesCopyWithImpl<_PnlOperatingExpenses>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PnlOperatingExpensesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PnlOperatingExpenses&&const DeepCollectionEquality().equals(other.lines, _lines)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_lines),total);
}

@override
String toString() {
    return 'PnlOperatingExpenses(lines: $lines, total: $total)';
}


}

/// @nodoc
abstract mixin class _$PnlOperatingExpensesCopyWith<$Res> implements $PnlOperatingExpensesCopyWith<$Res> {
  factory _$PnlOperatingExpensesCopyWith(_PnlOperatingExpenses value, $Res Function(_PnlOperatingExpenses) _then) = __$PnlOperatingExpensesCopyWithImpl;
@override @useResult
$Res call({
 List<PnlExpenseLine> lines, String total
});




}
/// @nodoc
class __$PnlOperatingExpensesCopyWithImpl<$Res>
    implements _$PnlOperatingExpensesCopyWith<$Res> {
  __$PnlOperatingExpensesCopyWithImpl(this._self, this._then);

  final _PnlOperatingExpenses _self;
  final $Res Function(_PnlOperatingExpenses) _then;

/// Create a copy of PnlOperatingExpenses
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lines = null,Object? total = null,}) {
  return _then(_PnlOperatingExpenses(
lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<PnlExpenseLine>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PnlExpenseLine {

@JsonKey(name: 'category_id') int get categoryId; String get name; String get amount;
/// Create a copy of PnlExpenseLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PnlExpenseLineCopyWith<PnlExpenseLine> get copyWith => _$PnlExpenseLineCopyWithImpl<PnlExpenseLine>(this as PnlExpenseLine, _$identity);

  /// Serializes this PnlExpenseLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PnlExpenseLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PnlExpenseLine&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.amount, _this.amount) || other.amount == _this.amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PnlExpenseLine;
  return Object.hash(runtimeType,_this.categoryId,_this.name,_this.amount);
}

@override
String toString() {
  final _this = this as PnlExpenseLine;
  return 'PnlExpenseLine(categoryId: ${_this.categoryId}, name: ${_this.name}, amount: ${_this.amount})';
}


}

/// @nodoc
abstract mixin class $PnlExpenseLineCopyWith<$Res>  {
  factory $PnlExpenseLineCopyWith(PnlExpenseLine value, $Res Function(PnlExpenseLine) _then) = _$PnlExpenseLineCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'category_id') int categoryId, String name, String amount
});




}
/// @nodoc
class _$PnlExpenseLineCopyWithImpl<$Res>
    implements $PnlExpenseLineCopyWith<$Res> {
  _$PnlExpenseLineCopyWithImpl(this._self, this._then);

  final PnlExpenseLine _self;
  final $Res Function(PnlExpenseLine) _then;

/// Create a copy of PnlExpenseLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? categoryId = null,Object? name = null,Object? amount = null,}) {
  return _then(PnlExpenseLine(
categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PnlExpenseLine].
extension PnlExpenseLinePatterns on PnlExpenseLine {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PnlExpenseLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PnlExpenseLine() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PnlExpenseLine value)  $default,){
final _that = this;
switch (_that) {
case _PnlExpenseLine():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PnlExpenseLine value)?  $default,){
final _that = this;
switch (_that) {
case _PnlExpenseLine() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'category_id')  int categoryId,  String name,  String amount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PnlExpenseLine() when $default != null:
return $default(_that.categoryId,_that.name,_that.amount);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'category_id')  int categoryId,  String name,  String amount)  $default,) {final _that = this;
switch (_that) {
case _PnlExpenseLine():
return $default(_that.categoryId,_that.name,_that.amount);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'category_id')  int categoryId,  String name,  String amount)?  $default,) {final _that = this;
switch (_that) {
case _PnlExpenseLine() when $default != null:
return $default(_that.categoryId,_that.name,_that.amount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PnlExpenseLine implements PnlExpenseLine {
  const _PnlExpenseLine({@JsonKey(name: 'category_id') required this.categoryId, required this.name, required this.amount});
  factory _PnlExpenseLine.fromJson(Map<String, dynamic> json) => _$PnlExpenseLineFromJson(json);

@override@JsonKey(name: 'category_id') final  int categoryId;
@override final  String name;
@override final  String amount;

/// Create a copy of PnlExpenseLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PnlExpenseLineCopyWith<_PnlExpenseLine> get copyWith => __$PnlExpenseLineCopyWithImpl<_PnlExpenseLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PnlExpenseLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PnlExpenseLine&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.name, name) || other.name == name)&&(identical(other.amount, amount) || other.amount == amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,categoryId,name,amount);
}

@override
String toString() {
    return 'PnlExpenseLine(categoryId: $categoryId, name: $name, amount: $amount)';
}


}

/// @nodoc
abstract mixin class _$PnlExpenseLineCopyWith<$Res> implements $PnlExpenseLineCopyWith<$Res> {
  factory _$PnlExpenseLineCopyWith(_PnlExpenseLine value, $Res Function(_PnlExpenseLine) _then) = __$PnlExpenseLineCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'category_id') int categoryId, String name, String amount
});




}
/// @nodoc
class __$PnlExpenseLineCopyWithImpl<$Res>
    implements _$PnlExpenseLineCopyWith<$Res> {
  __$PnlExpenseLineCopyWithImpl(this._self, this._then);

  final _PnlExpenseLine _self;
  final $Res Function(_PnlExpenseLine) _then;

/// Create a copy of PnlExpenseLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? categoryId = null,Object? name = null,Object? amount = null,}) {
  return _then(_PnlExpenseLine(
categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PnlRatios {

/// «هامش الربح» — gross profit over net revenue.
@JsonKey(name: 'gross_margin') String? get grossMargin;/// «هامش صافي الربح» — net profit over net revenue.
@JsonKey(name: 'net_margin') String? get netMargin;/// The discounts over gross sales.
@JsonKey(name: 'discount_share') String? get discountShare;
/// Create a copy of PnlRatios
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PnlRatiosCopyWith<PnlRatios> get copyWith => _$PnlRatiosCopyWithImpl<PnlRatios>(this as PnlRatios, _$identity);

  /// Serializes this PnlRatios to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PnlRatios;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PnlRatios&&(identical(other.grossMargin, _this.grossMargin) || other.grossMargin == _this.grossMargin)&&(identical(other.netMargin, _this.netMargin) || other.netMargin == _this.netMargin)&&(identical(other.discountShare, _this.discountShare) || other.discountShare == _this.discountShare));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PnlRatios;
  return Object.hash(runtimeType,_this.grossMargin,_this.netMargin,_this.discountShare);
}

@override
String toString() {
  final _this = this as PnlRatios;
  return 'PnlRatios(grossMargin: ${_this.grossMargin}, netMargin: ${_this.netMargin}, discountShare: ${_this.discountShare})';
}


}

/// @nodoc
abstract mixin class $PnlRatiosCopyWith<$Res>  {
  factory $PnlRatiosCopyWith(PnlRatios value, $Res Function(PnlRatios) _then) = _$PnlRatiosCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'gross_margin') String? grossMargin,@JsonKey(name: 'net_margin') String? netMargin,@JsonKey(name: 'discount_share') String? discountShare
});




}
/// @nodoc
class _$PnlRatiosCopyWithImpl<$Res>
    implements $PnlRatiosCopyWith<$Res> {
  _$PnlRatiosCopyWithImpl(this._self, this._then);

  final PnlRatios _self;
  final $Res Function(PnlRatios) _then;

/// Create a copy of PnlRatios
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? grossMargin = freezed,Object? netMargin = freezed,Object? discountShare = freezed,}) {
  return _then(PnlRatios(
grossMargin: freezed == grossMargin ? _self.grossMargin : grossMargin // ignore: cast_nullable_to_non_nullable
as String?,netMargin: freezed == netMargin ? _self.netMargin : netMargin // ignore: cast_nullable_to_non_nullable
as String?,discountShare: freezed == discountShare ? _self.discountShare : discountShare // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PnlRatios].
extension PnlRatiosPatterns on PnlRatios {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PnlRatios value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PnlRatios() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PnlRatios value)  $default,){
final _that = this;
switch (_that) {
case _PnlRatios():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PnlRatios value)?  $default,){
final _that = this;
switch (_that) {
case _PnlRatios() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'gross_margin')  String? grossMargin, @JsonKey(name: 'net_margin')  String? netMargin, @JsonKey(name: 'discount_share')  String? discountShare)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PnlRatios() when $default != null:
return $default(_that.grossMargin,_that.netMargin,_that.discountShare);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'gross_margin')  String? grossMargin, @JsonKey(name: 'net_margin')  String? netMargin, @JsonKey(name: 'discount_share')  String? discountShare)  $default,) {final _that = this;
switch (_that) {
case _PnlRatios():
return $default(_that.grossMargin,_that.netMargin,_that.discountShare);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'gross_margin')  String? grossMargin, @JsonKey(name: 'net_margin')  String? netMargin, @JsonKey(name: 'discount_share')  String? discountShare)?  $default,) {final _that = this;
switch (_that) {
case _PnlRatios() when $default != null:
return $default(_that.grossMargin,_that.netMargin,_that.discountShare);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PnlRatios implements PnlRatios {
  const _PnlRatios({@JsonKey(name: 'gross_margin') this.grossMargin, @JsonKey(name: 'net_margin') this.netMargin, @JsonKey(name: 'discount_share') this.discountShare});
  factory _PnlRatios.fromJson(Map<String, dynamic> json) => _$PnlRatiosFromJson(json);

/// «هامش الربح» — gross profit over net revenue.
@override@JsonKey(name: 'gross_margin') final  String? grossMargin;
/// «هامش صافي الربح» — net profit over net revenue.
@override@JsonKey(name: 'net_margin') final  String? netMargin;
/// The discounts over gross sales.
@override@JsonKey(name: 'discount_share') final  String? discountShare;

/// Create a copy of PnlRatios
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PnlRatiosCopyWith<_PnlRatios> get copyWith => __$PnlRatiosCopyWithImpl<_PnlRatios>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PnlRatiosToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PnlRatios&&(identical(other.grossMargin, grossMargin) || other.grossMargin == grossMargin)&&(identical(other.netMargin, netMargin) || other.netMargin == netMargin)&&(identical(other.discountShare, discountShare) || other.discountShare == discountShare));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,grossMargin,netMargin,discountShare);
}

@override
String toString() {
    return 'PnlRatios(grossMargin: $grossMargin, netMargin: $netMargin, discountShare: $discountShare)';
}


}

/// @nodoc
abstract mixin class _$PnlRatiosCopyWith<$Res> implements $PnlRatiosCopyWith<$Res> {
  factory _$PnlRatiosCopyWith(_PnlRatios value, $Res Function(_PnlRatios) _then) = __$PnlRatiosCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'gross_margin') String? grossMargin,@JsonKey(name: 'net_margin') String? netMargin,@JsonKey(name: 'discount_share') String? discountShare
});




}
/// @nodoc
class __$PnlRatiosCopyWithImpl<$Res>
    implements _$PnlRatiosCopyWith<$Res> {
  __$PnlRatiosCopyWithImpl(this._self, this._then);

  final _PnlRatios _self;
  final $Res Function(_PnlRatios) _then;

/// Create a copy of PnlRatios
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? grossMargin = freezed,Object? netMargin = freezed,Object? discountShare = freezed,}) {
  return _then(_PnlRatios(
grossMargin: freezed == grossMargin ? _self.grossMargin : grossMargin // ignore: cast_nullable_to_non_nullable
as String?,netMargin: freezed == netMargin ? _self.netMargin : netMargin // ignore: cast_nullable_to_non_nullable
as String?,discountShare: freezed == discountShare ? _self.discountShare : discountShare // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PnlPreviousPeriod {

 PnlPeriod get period;@JsonKey(name: 'revenue_total') String get revenueTotal;@JsonKey(name: 'cost_total') String get costTotal;@JsonKey(name: 'gross_profit') String get grossProfit;@JsonKey(name: 'operating_expenses_total') String get operatingExpensesTotal;@JsonKey(name: 'net_profit') String get netProfit;@JsonKey(name: 'orders_recognized') int get ordersRecognized;
/// Create a copy of PnlPreviousPeriod
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PnlPreviousPeriodCopyWith<PnlPreviousPeriod> get copyWith => _$PnlPreviousPeriodCopyWithImpl<PnlPreviousPeriod>(this as PnlPreviousPeriod, _$identity);

  /// Serializes this PnlPreviousPeriod to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PnlPreviousPeriod;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PnlPreviousPeriod&&(identical(other.period, _this.period) || other.period == _this.period)&&(identical(other.revenueTotal, _this.revenueTotal) || other.revenueTotal == _this.revenueTotal)&&(identical(other.costTotal, _this.costTotal) || other.costTotal == _this.costTotal)&&(identical(other.grossProfit, _this.grossProfit) || other.grossProfit == _this.grossProfit)&&(identical(other.operatingExpensesTotal, _this.operatingExpensesTotal) || other.operatingExpensesTotal == _this.operatingExpensesTotal)&&(identical(other.netProfit, _this.netProfit) || other.netProfit == _this.netProfit)&&(identical(other.ordersRecognized, _this.ordersRecognized) || other.ordersRecognized == _this.ordersRecognized));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PnlPreviousPeriod;
  return Object.hash(runtimeType,_this.period,_this.revenueTotal,_this.costTotal,_this.grossProfit,_this.operatingExpensesTotal,_this.netProfit,_this.ordersRecognized);
}

@override
String toString() {
  final _this = this as PnlPreviousPeriod;
  return 'PnlPreviousPeriod(period: ${_this.period}, revenueTotal: ${_this.revenueTotal}, costTotal: ${_this.costTotal}, grossProfit: ${_this.grossProfit}, operatingExpensesTotal: ${_this.operatingExpensesTotal}, netProfit: ${_this.netProfit}, ordersRecognized: ${_this.ordersRecognized})';
}


}

/// @nodoc
abstract mixin class $PnlPreviousPeriodCopyWith<$Res>  {
  factory $PnlPreviousPeriodCopyWith(PnlPreviousPeriod value, $Res Function(PnlPreviousPeriod) _then) = _$PnlPreviousPeriodCopyWithImpl;
@useResult
$Res call({
 PnlPeriod period,@JsonKey(name: 'revenue_total') String revenueTotal,@JsonKey(name: 'cost_total') String costTotal,@JsonKey(name: 'gross_profit') String grossProfit,@JsonKey(name: 'operating_expenses_total') String operatingExpensesTotal,@JsonKey(name: 'net_profit') String netProfit,@JsonKey(name: 'orders_recognized') int ordersRecognized
});


$PnlPeriodCopyWith<$Res> get period;

}
/// @nodoc
class _$PnlPreviousPeriodCopyWithImpl<$Res>
    implements $PnlPreviousPeriodCopyWith<$Res> {
  _$PnlPreviousPeriodCopyWithImpl(this._self, this._then);

  final PnlPreviousPeriod _self;
  final $Res Function(PnlPreviousPeriod) _then;

/// Create a copy of PnlPreviousPeriod
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? period = null,Object? revenueTotal = null,Object? costTotal = null,Object? grossProfit = null,Object? operatingExpensesTotal = null,Object? netProfit = null,Object? ordersRecognized = null,}) {
  return _then(PnlPreviousPeriod(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as PnlPeriod,revenueTotal: null == revenueTotal ? _self.revenueTotal : revenueTotal // ignore: cast_nullable_to_non_nullable
as String,costTotal: null == costTotal ? _self.costTotal : costTotal // ignore: cast_nullable_to_non_nullable
as String,grossProfit: null == grossProfit ? _self.grossProfit : grossProfit // ignore: cast_nullable_to_non_nullable
as String,operatingExpensesTotal: null == operatingExpensesTotal ? _self.operatingExpensesTotal : operatingExpensesTotal // ignore: cast_nullable_to_non_nullable
as String,netProfit: null == netProfit ? _self.netProfit : netProfit // ignore: cast_nullable_to_non_nullable
as String,ordersRecognized: null == ordersRecognized ? _self.ordersRecognized : ordersRecognized // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of PnlPreviousPeriod
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlPeriodCopyWith<$Res> get period {
  
  return $PnlPeriodCopyWith<$Res>(_self.period, (value) {
    return _then(_self.copyWith(period: value));
  });
}
}


/// Adds pattern-matching-related methods to [PnlPreviousPeriod].
extension PnlPreviousPeriodPatterns on PnlPreviousPeriod {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PnlPreviousPeriod value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PnlPreviousPeriod() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PnlPreviousPeriod value)  $default,){
final _that = this;
switch (_that) {
case _PnlPreviousPeriod():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PnlPreviousPeriod value)?  $default,){
final _that = this;
switch (_that) {
case _PnlPreviousPeriod() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PnlPeriod period, @JsonKey(name: 'revenue_total')  String revenueTotal, @JsonKey(name: 'cost_total')  String costTotal, @JsonKey(name: 'gross_profit')  String grossProfit, @JsonKey(name: 'operating_expenses_total')  String operatingExpensesTotal, @JsonKey(name: 'net_profit')  String netProfit, @JsonKey(name: 'orders_recognized')  int ordersRecognized)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PnlPreviousPeriod() when $default != null:
return $default(_that.period,_that.revenueTotal,_that.costTotal,_that.grossProfit,_that.operatingExpensesTotal,_that.netProfit,_that.ordersRecognized);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PnlPeriod period, @JsonKey(name: 'revenue_total')  String revenueTotal, @JsonKey(name: 'cost_total')  String costTotal, @JsonKey(name: 'gross_profit')  String grossProfit, @JsonKey(name: 'operating_expenses_total')  String operatingExpensesTotal, @JsonKey(name: 'net_profit')  String netProfit, @JsonKey(name: 'orders_recognized')  int ordersRecognized)  $default,) {final _that = this;
switch (_that) {
case _PnlPreviousPeriod():
return $default(_that.period,_that.revenueTotal,_that.costTotal,_that.grossProfit,_that.operatingExpensesTotal,_that.netProfit,_that.ordersRecognized);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PnlPeriod period, @JsonKey(name: 'revenue_total')  String revenueTotal, @JsonKey(name: 'cost_total')  String costTotal, @JsonKey(name: 'gross_profit')  String grossProfit, @JsonKey(name: 'operating_expenses_total')  String operatingExpensesTotal, @JsonKey(name: 'net_profit')  String netProfit, @JsonKey(name: 'orders_recognized')  int ordersRecognized)?  $default,) {final _that = this;
switch (_that) {
case _PnlPreviousPeriod() when $default != null:
return $default(_that.period,_that.revenueTotal,_that.costTotal,_that.grossProfit,_that.operatingExpensesTotal,_that.netProfit,_that.ordersRecognized);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PnlPreviousPeriod implements PnlPreviousPeriod {
  const _PnlPreviousPeriod({required this.period, @JsonKey(name: 'revenue_total') required this.revenueTotal, @JsonKey(name: 'cost_total') required this.costTotal, @JsonKey(name: 'gross_profit') required this.grossProfit, @JsonKey(name: 'operating_expenses_total') required this.operatingExpensesTotal, @JsonKey(name: 'net_profit') required this.netProfit, @JsonKey(name: 'orders_recognized') required this.ordersRecognized});
  factory _PnlPreviousPeriod.fromJson(Map<String, dynamic> json) => _$PnlPreviousPeriodFromJson(json);

@override final  PnlPeriod period;
@override@JsonKey(name: 'revenue_total') final  String revenueTotal;
@override@JsonKey(name: 'cost_total') final  String costTotal;
@override@JsonKey(name: 'gross_profit') final  String grossProfit;
@override@JsonKey(name: 'operating_expenses_total') final  String operatingExpensesTotal;
@override@JsonKey(name: 'net_profit') final  String netProfit;
@override@JsonKey(name: 'orders_recognized') final  int ordersRecognized;

/// Create a copy of PnlPreviousPeriod
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PnlPreviousPeriodCopyWith<_PnlPreviousPeriod> get copyWith => __$PnlPreviousPeriodCopyWithImpl<_PnlPreviousPeriod>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PnlPreviousPeriodToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PnlPreviousPeriod&&(identical(other.period, period) || other.period == period)&&(identical(other.revenueTotal, revenueTotal) || other.revenueTotal == revenueTotal)&&(identical(other.costTotal, costTotal) || other.costTotal == costTotal)&&(identical(other.grossProfit, grossProfit) || other.grossProfit == grossProfit)&&(identical(other.operatingExpensesTotal, operatingExpensesTotal) || other.operatingExpensesTotal == operatingExpensesTotal)&&(identical(other.netProfit, netProfit) || other.netProfit == netProfit)&&(identical(other.ordersRecognized, ordersRecognized) || other.ordersRecognized == ordersRecognized));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,period,revenueTotal,costTotal,grossProfit,operatingExpensesTotal,netProfit,ordersRecognized);
}

@override
String toString() {
    return 'PnlPreviousPeriod(period: $period, revenueTotal: $revenueTotal, costTotal: $costTotal, grossProfit: $grossProfit, operatingExpensesTotal: $operatingExpensesTotal, netProfit: $netProfit, ordersRecognized: $ordersRecognized)';
}


}

/// @nodoc
abstract mixin class _$PnlPreviousPeriodCopyWith<$Res> implements $PnlPreviousPeriodCopyWith<$Res> {
  factory _$PnlPreviousPeriodCopyWith(_PnlPreviousPeriod value, $Res Function(_PnlPreviousPeriod) _then) = __$PnlPreviousPeriodCopyWithImpl;
@override @useResult
$Res call({
 PnlPeriod period,@JsonKey(name: 'revenue_total') String revenueTotal,@JsonKey(name: 'cost_total') String costTotal,@JsonKey(name: 'gross_profit') String grossProfit,@JsonKey(name: 'operating_expenses_total') String operatingExpensesTotal,@JsonKey(name: 'net_profit') String netProfit,@JsonKey(name: 'orders_recognized') int ordersRecognized
});


@override $PnlPeriodCopyWith<$Res> get period;

}
/// @nodoc
class __$PnlPreviousPeriodCopyWithImpl<$Res>
    implements _$PnlPreviousPeriodCopyWith<$Res> {
  __$PnlPreviousPeriodCopyWithImpl(this._self, this._then);

  final _PnlPreviousPeriod _self;
  final $Res Function(_PnlPreviousPeriod) _then;

/// Create a copy of PnlPreviousPeriod
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? period = null,Object? revenueTotal = null,Object? costTotal = null,Object? grossProfit = null,Object? operatingExpensesTotal = null,Object? netProfit = null,Object? ordersRecognized = null,}) {
  return _then(_PnlPreviousPeriod(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as PnlPeriod,revenueTotal: null == revenueTotal ? _self.revenueTotal : revenueTotal // ignore: cast_nullable_to_non_nullable
as String,costTotal: null == costTotal ? _self.costTotal : costTotal // ignore: cast_nullable_to_non_nullable
as String,grossProfit: null == grossProfit ? _self.grossProfit : grossProfit // ignore: cast_nullable_to_non_nullable
as String,operatingExpensesTotal: null == operatingExpensesTotal ? _self.operatingExpensesTotal : operatingExpensesTotal // ignore: cast_nullable_to_non_nullable
as String,netProfit: null == netProfit ? _self.netProfit : netProfit // ignore: cast_nullable_to_non_nullable
as String,ordersRecognized: null == ordersRecognized ? _self.ordersRecognized : ordersRecognized // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of PnlPreviousPeriod
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PnlPeriodCopyWith<$Res> get period {
  
  return $PnlPeriodCopyWith<$Res>(_self.period, (value) {
    return _then(_self.copyWith(period: value));
  });
}
}


/// @nodoc
mixin _$PnlChanges {

 String? get revenue; String? get cost;@JsonKey(name: 'gross_profit') String? get grossProfit;@JsonKey(name: 'net_profit') String? get netProfit;
/// Create a copy of PnlChanges
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PnlChangesCopyWith<PnlChanges> get copyWith => _$PnlChangesCopyWithImpl<PnlChanges>(this as PnlChanges, _$identity);

  /// Serializes this PnlChanges to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PnlChanges;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PnlChanges&&(identical(other.revenue, _this.revenue) || other.revenue == _this.revenue)&&(identical(other.cost, _this.cost) || other.cost == _this.cost)&&(identical(other.grossProfit, _this.grossProfit) || other.grossProfit == _this.grossProfit)&&(identical(other.netProfit, _this.netProfit) || other.netProfit == _this.netProfit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PnlChanges;
  return Object.hash(runtimeType,_this.revenue,_this.cost,_this.grossProfit,_this.netProfit);
}

@override
String toString() {
  final _this = this as PnlChanges;
  return 'PnlChanges(revenue: ${_this.revenue}, cost: ${_this.cost}, grossProfit: ${_this.grossProfit}, netProfit: ${_this.netProfit})';
}


}

/// @nodoc
abstract mixin class $PnlChangesCopyWith<$Res>  {
  factory $PnlChangesCopyWith(PnlChanges value, $Res Function(PnlChanges) _then) = _$PnlChangesCopyWithImpl;
@useResult
$Res call({
 String? revenue, String? cost,@JsonKey(name: 'gross_profit') String? grossProfit,@JsonKey(name: 'net_profit') String? netProfit
});




}
/// @nodoc
class _$PnlChangesCopyWithImpl<$Res>
    implements $PnlChangesCopyWith<$Res> {
  _$PnlChangesCopyWithImpl(this._self, this._then);

  final PnlChanges _self;
  final $Res Function(PnlChanges) _then;

/// Create a copy of PnlChanges
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? revenue = freezed,Object? cost = freezed,Object? grossProfit = freezed,Object? netProfit = freezed,}) {
  return _then(PnlChanges(
revenue: freezed == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as String?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as String?,grossProfit: freezed == grossProfit ? _self.grossProfit : grossProfit // ignore: cast_nullable_to_non_nullable
as String?,netProfit: freezed == netProfit ? _self.netProfit : netProfit // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PnlChanges].
extension PnlChangesPatterns on PnlChanges {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PnlChanges value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PnlChanges() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PnlChanges value)  $default,){
final _that = this;
switch (_that) {
case _PnlChanges():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PnlChanges value)?  $default,){
final _that = this;
switch (_that) {
case _PnlChanges() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? revenue,  String? cost, @JsonKey(name: 'gross_profit')  String? grossProfit, @JsonKey(name: 'net_profit')  String? netProfit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PnlChanges() when $default != null:
return $default(_that.revenue,_that.cost,_that.grossProfit,_that.netProfit);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? revenue,  String? cost, @JsonKey(name: 'gross_profit')  String? grossProfit, @JsonKey(name: 'net_profit')  String? netProfit)  $default,) {final _that = this;
switch (_that) {
case _PnlChanges():
return $default(_that.revenue,_that.cost,_that.grossProfit,_that.netProfit);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? revenue,  String? cost, @JsonKey(name: 'gross_profit')  String? grossProfit, @JsonKey(name: 'net_profit')  String? netProfit)?  $default,) {final _that = this;
switch (_that) {
case _PnlChanges() when $default != null:
return $default(_that.revenue,_that.cost,_that.grossProfit,_that.netProfit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PnlChanges implements PnlChanges {
  const _PnlChanges({this.revenue, this.cost, @JsonKey(name: 'gross_profit') this.grossProfit, @JsonKey(name: 'net_profit') this.netProfit});
  factory _PnlChanges.fromJson(Map<String, dynamic> json) => _$PnlChangesFromJson(json);

@override final  String? revenue;
@override final  String? cost;
@override@JsonKey(name: 'gross_profit') final  String? grossProfit;
@override@JsonKey(name: 'net_profit') final  String? netProfit;

/// Create a copy of PnlChanges
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PnlChangesCopyWith<_PnlChanges> get copyWith => __$PnlChangesCopyWithImpl<_PnlChanges>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PnlChangesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PnlChanges&&(identical(other.revenue, revenue) || other.revenue == revenue)&&(identical(other.cost, cost) || other.cost == cost)&&(identical(other.grossProfit, grossProfit) || other.grossProfit == grossProfit)&&(identical(other.netProfit, netProfit) || other.netProfit == netProfit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,revenue,cost,grossProfit,netProfit);
}

@override
String toString() {
    return 'PnlChanges(revenue: $revenue, cost: $cost, grossProfit: $grossProfit, netProfit: $netProfit)';
}


}

/// @nodoc
abstract mixin class _$PnlChangesCopyWith<$Res> implements $PnlChangesCopyWith<$Res> {
  factory _$PnlChangesCopyWith(_PnlChanges value, $Res Function(_PnlChanges) _then) = __$PnlChangesCopyWithImpl;
@override @useResult
$Res call({
 String? revenue, String? cost,@JsonKey(name: 'gross_profit') String? grossProfit,@JsonKey(name: 'net_profit') String? netProfit
});




}
/// @nodoc
class __$PnlChangesCopyWithImpl<$Res>
    implements _$PnlChangesCopyWith<$Res> {
  __$PnlChangesCopyWithImpl(this._self, this._then);

  final _PnlChanges _self;
  final $Res Function(_PnlChanges) _then;

/// Create a copy of PnlChanges
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? revenue = freezed,Object? cost = freezed,Object? grossProfit = freezed,Object? netProfit = freezed,}) {
  return _then(_PnlChanges(
revenue: freezed == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as String?,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as String?,grossProfit: freezed == grossProfit ? _self.grossProfit : grossProfit // ignore: cast_nullable_to_non_nullable
as String?,netProfit: freezed == netProfit ? _self.netProfit : netProfit // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PnlLosses {

/// تلف — spoiled during production.
 String get scrap;/// ما لم يستلمه العميل — made, counted, refused.
@JsonKey(name: 'partial_delivery') String get partialDelivery;/// «خسائر التعويض» — what the goods sent out free on compensation orders cost. Null from a
/// server that predates them.
 String? get compensation; String get total;
/// Create a copy of PnlLosses
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PnlLossesCopyWith<PnlLosses> get copyWith => _$PnlLossesCopyWithImpl<PnlLosses>(this as PnlLosses, _$identity);

  /// Serializes this PnlLosses to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PnlLosses;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PnlLosses&&(identical(other.scrap, _this.scrap) || other.scrap == _this.scrap)&&(identical(other.partialDelivery, _this.partialDelivery) || other.partialDelivery == _this.partialDelivery)&&(identical(other.compensation, _this.compensation) || other.compensation == _this.compensation)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PnlLosses;
  return Object.hash(runtimeType,_this.scrap,_this.partialDelivery,_this.compensation,_this.total);
}

@override
String toString() {
  final _this = this as PnlLosses;
  return 'PnlLosses(scrap: ${_this.scrap}, partialDelivery: ${_this.partialDelivery}, compensation: ${_this.compensation}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $PnlLossesCopyWith<$Res>  {
  factory $PnlLossesCopyWith(PnlLosses value, $Res Function(PnlLosses) _then) = _$PnlLossesCopyWithImpl;
@useResult
$Res call({
 String scrap,@JsonKey(name: 'partial_delivery') String partialDelivery, String? compensation, String total
});




}
/// @nodoc
class _$PnlLossesCopyWithImpl<$Res>
    implements $PnlLossesCopyWith<$Res> {
  _$PnlLossesCopyWithImpl(this._self, this._then);

  final PnlLosses _self;
  final $Res Function(PnlLosses) _then;

/// Create a copy of PnlLosses
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scrap = null,Object? partialDelivery = null,Object? compensation = freezed,Object? total = null,}) {
  return _then(PnlLosses(
scrap: null == scrap ? _self.scrap : scrap // ignore: cast_nullable_to_non_nullable
as String,partialDelivery: null == partialDelivery ? _self.partialDelivery : partialDelivery // ignore: cast_nullable_to_non_nullable
as String,compensation: freezed == compensation ? _self.compensation : compensation // ignore: cast_nullable_to_non_nullable
as String?,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PnlLosses].
extension PnlLossesPatterns on PnlLosses {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PnlLosses value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PnlLosses() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PnlLosses value)  $default,){
final _that = this;
switch (_that) {
case _PnlLosses():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PnlLosses value)?  $default,){
final _that = this;
switch (_that) {
case _PnlLosses() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String scrap, @JsonKey(name: 'partial_delivery')  String partialDelivery,  String? compensation,  String total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PnlLosses() when $default != null:
return $default(_that.scrap,_that.partialDelivery,_that.compensation,_that.total);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String scrap, @JsonKey(name: 'partial_delivery')  String partialDelivery,  String? compensation,  String total)  $default,) {final _that = this;
switch (_that) {
case _PnlLosses():
return $default(_that.scrap,_that.partialDelivery,_that.compensation,_that.total);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String scrap, @JsonKey(name: 'partial_delivery')  String partialDelivery,  String? compensation,  String total)?  $default,) {final _that = this;
switch (_that) {
case _PnlLosses() when $default != null:
return $default(_that.scrap,_that.partialDelivery,_that.compensation,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PnlLosses implements PnlLosses {
  const _PnlLosses({required this.scrap, @JsonKey(name: 'partial_delivery') required this.partialDelivery, this.compensation, required this.total});
  factory _PnlLosses.fromJson(Map<String, dynamic> json) => _$PnlLossesFromJson(json);

/// تلف — spoiled during production.
@override final  String scrap;
/// ما لم يستلمه العميل — made, counted, refused.
@override@JsonKey(name: 'partial_delivery') final  String partialDelivery;
/// «خسائر التعويض» — what the goods sent out free on compensation orders cost. Null from a
/// server that predates them.
@override final  String? compensation;
@override final  String total;

/// Create a copy of PnlLosses
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PnlLossesCopyWith<_PnlLosses> get copyWith => __$PnlLossesCopyWithImpl<_PnlLosses>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PnlLossesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PnlLosses&&(identical(other.scrap, scrap) || other.scrap == scrap)&&(identical(other.partialDelivery, partialDelivery) || other.partialDelivery == partialDelivery)&&(identical(other.compensation, compensation) || other.compensation == compensation)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,scrap,partialDelivery,compensation,total);
}

@override
String toString() {
    return 'PnlLosses(scrap: $scrap, partialDelivery: $partialDelivery, compensation: $compensation, total: $total)';
}


}

/// @nodoc
abstract mixin class _$PnlLossesCopyWith<$Res> implements $PnlLossesCopyWith<$Res> {
  factory _$PnlLossesCopyWith(_PnlLosses value, $Res Function(_PnlLosses) _then) = __$PnlLossesCopyWithImpl;
@override @useResult
$Res call({
 String scrap,@JsonKey(name: 'partial_delivery') String partialDelivery, String? compensation, String total
});




}
/// @nodoc
class __$PnlLossesCopyWithImpl<$Res>
    implements _$PnlLossesCopyWith<$Res> {
  __$PnlLossesCopyWithImpl(this._self, this._then);

  final _PnlLosses _self;
  final $Res Function(_PnlLosses) _then;

/// Create a copy of PnlLosses
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scrap = null,Object? partialDelivery = null,Object? compensation = freezed,Object? total = null,}) {
  return _then(_PnlLosses(
scrap: null == scrap ? _self.scrap : scrap // ignore: cast_nullable_to_non_nullable
as String,partialDelivery: null == partialDelivery ? _self.partialDelivery : partialDelivery // ignore: cast_nullable_to_non_nullable
as String,compensation: freezed == compensation ? _self.compensation : compensation // ignore: cast_nullable_to_non_nullable
as String?,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PnlCostOfGoodsSold {

/// What left the shelves, at what the batches it came out of actually cost.
 String get material;/// The two rate-driven costs, applied when an order first entered printing. American
/// spelling because that is the key on the wire.
 String get labor; String get overhead; String get total;
/// Create a copy of PnlCostOfGoodsSold
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PnlCostOfGoodsSoldCopyWith<PnlCostOfGoodsSold> get copyWith => _$PnlCostOfGoodsSoldCopyWithImpl<PnlCostOfGoodsSold>(this as PnlCostOfGoodsSold, _$identity);

  /// Serializes this PnlCostOfGoodsSold to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PnlCostOfGoodsSold;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PnlCostOfGoodsSold&&(identical(other.material, _this.material) || other.material == _this.material)&&(identical(other.labor, _this.labor) || other.labor == _this.labor)&&(identical(other.overhead, _this.overhead) || other.overhead == _this.overhead)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PnlCostOfGoodsSold;
  return Object.hash(runtimeType,_this.material,_this.labor,_this.overhead,_this.total);
}

@override
String toString() {
  final _this = this as PnlCostOfGoodsSold;
  return 'PnlCostOfGoodsSold(material: ${_this.material}, labor: ${_this.labor}, overhead: ${_this.overhead}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $PnlCostOfGoodsSoldCopyWith<$Res>  {
  factory $PnlCostOfGoodsSoldCopyWith(PnlCostOfGoodsSold value, $Res Function(PnlCostOfGoodsSold) _then) = _$PnlCostOfGoodsSoldCopyWithImpl;
@useResult
$Res call({
 String material, String labor, String overhead, String total
});




}
/// @nodoc
class _$PnlCostOfGoodsSoldCopyWithImpl<$Res>
    implements $PnlCostOfGoodsSoldCopyWith<$Res> {
  _$PnlCostOfGoodsSoldCopyWithImpl(this._self, this._then);

  final PnlCostOfGoodsSold _self;
  final $Res Function(PnlCostOfGoodsSold) _then;

/// Create a copy of PnlCostOfGoodsSold
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? material = null,Object? labor = null,Object? overhead = null,Object? total = null,}) {
  return _then(PnlCostOfGoodsSold(
material: null == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String,labor: null == labor ? _self.labor : labor // ignore: cast_nullable_to_non_nullable
as String,overhead: null == overhead ? _self.overhead : overhead // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PnlCostOfGoodsSold].
extension PnlCostOfGoodsSoldPatterns on PnlCostOfGoodsSold {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PnlCostOfGoodsSold value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PnlCostOfGoodsSold() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PnlCostOfGoodsSold value)  $default,){
final _that = this;
switch (_that) {
case _PnlCostOfGoodsSold():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PnlCostOfGoodsSold value)?  $default,){
final _that = this;
switch (_that) {
case _PnlCostOfGoodsSold() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String material,  String labor,  String overhead,  String total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PnlCostOfGoodsSold() when $default != null:
return $default(_that.material,_that.labor,_that.overhead,_that.total);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String material,  String labor,  String overhead,  String total)  $default,) {final _that = this;
switch (_that) {
case _PnlCostOfGoodsSold():
return $default(_that.material,_that.labor,_that.overhead,_that.total);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String material,  String labor,  String overhead,  String total)?  $default,) {final _that = this;
switch (_that) {
case _PnlCostOfGoodsSold() when $default != null:
return $default(_that.material,_that.labor,_that.overhead,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PnlCostOfGoodsSold implements PnlCostOfGoodsSold {
  const _PnlCostOfGoodsSold({required this.material, required this.labor, required this.overhead, required this.total});
  factory _PnlCostOfGoodsSold.fromJson(Map<String, dynamic> json) => _$PnlCostOfGoodsSoldFromJson(json);

/// What left the shelves, at what the batches it came out of actually cost.
@override final  String material;
/// The two rate-driven costs, applied when an order first entered printing. American
/// spelling because that is the key on the wire.
@override final  String labor;
@override final  String overhead;
@override final  String total;

/// Create a copy of PnlCostOfGoodsSold
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PnlCostOfGoodsSoldCopyWith<_PnlCostOfGoodsSold> get copyWith => __$PnlCostOfGoodsSoldCopyWithImpl<_PnlCostOfGoodsSold>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PnlCostOfGoodsSoldToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PnlCostOfGoodsSold&&(identical(other.material, material) || other.material == material)&&(identical(other.labor, labor) || other.labor == labor)&&(identical(other.overhead, overhead) || other.overhead == overhead)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,material,labor,overhead,total);
}

@override
String toString() {
    return 'PnlCostOfGoodsSold(material: $material, labor: $labor, overhead: $overhead, total: $total)';
}


}

/// @nodoc
abstract mixin class _$PnlCostOfGoodsSoldCopyWith<$Res> implements $PnlCostOfGoodsSoldCopyWith<$Res> {
  factory _$PnlCostOfGoodsSoldCopyWith(_PnlCostOfGoodsSold value, $Res Function(_PnlCostOfGoodsSold) _then) = __$PnlCostOfGoodsSoldCopyWithImpl;
@override @useResult
$Res call({
 String material, String labor, String overhead, String total
});




}
/// @nodoc
class __$PnlCostOfGoodsSoldCopyWithImpl<$Res>
    implements _$PnlCostOfGoodsSoldCopyWith<$Res> {
  __$PnlCostOfGoodsSoldCopyWithImpl(this._self, this._then);

  final _PnlCostOfGoodsSold _self;
  final $Res Function(_PnlCostOfGoodsSold) _then;

/// Create a copy of PnlCostOfGoodsSold
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? material = null,Object? labor = null,Object? overhead = null,Object? total = null,}) {
  return _then(_PnlCostOfGoodsSold(
material: null == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String,labor: null == labor ? _self.labor : labor // ignore: cast_nullable_to_non_nullable
as String,overhead: null == overhead ? _self.overhead : overhead // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
