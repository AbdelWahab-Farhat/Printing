// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'print_schedule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PrintSchedule {

 int get id; int get number;@JsonKey(unknownEnumValue: PrintScheduleStatus.closed) PrintScheduleStatus get status; int get version;@JsonKey(name: 'opened_at') DateTime? get openedAt;@JsonKey(name: 'opened_by') OrderActor? get openedBy;@JsonKey(name: 'closed_at') DateTime? get closedAt;@JsonKey(name: 'closed_by') OrderActor? get closedBy; PrintScheduleFigures get figures; List<PrintScheduleEntry> get entries;
/// Create a copy of PrintSchedule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrintScheduleCopyWith<PrintSchedule> get copyWith => _$PrintScheduleCopyWithImpl<PrintSchedule>(this as PrintSchedule, _$identity);

  /// Serializes this PrintSchedule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PrintSchedule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrintSchedule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.openedAt, _this.openedAt) || other.openedAt == _this.openedAt)&&(identical(other.openedBy, _this.openedBy) || other.openedBy == _this.openedBy)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.closedBy, _this.closedBy) || other.closedBy == _this.closedBy)&&(identical(other.figures, _this.figures) || other.figures == _this.figures)&&const DeepCollectionEquality().equals(other.entries, _this.entries));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PrintSchedule;
  return Object.hash(runtimeType,_this.id,_this.number,_this.status,_this.version,_this.openedAt,_this.openedBy,_this.closedAt,_this.closedBy,_this.figures,const DeepCollectionEquality().hash(_this.entries));
}

@override
String toString() {
  final _this = this as PrintSchedule;
  return 'PrintSchedule(id: ${_this.id}, number: ${_this.number}, status: ${_this.status}, version: ${_this.version}, openedAt: ${_this.openedAt}, openedBy: ${_this.openedBy}, closedAt: ${_this.closedAt}, closedBy: ${_this.closedBy}, figures: ${_this.figures}, entries: ${_this.entries})';
}


}

/// @nodoc
abstract mixin class $PrintScheduleCopyWith<$Res>  {
  factory $PrintScheduleCopyWith(PrintSchedule value, $Res Function(PrintSchedule) _then) = _$PrintScheduleCopyWithImpl;
@useResult
$Res call({
 int id, int number,@JsonKey(unknownEnumValue: PrintScheduleStatus.closed) PrintScheduleStatus status, int version,@JsonKey(name: 'opened_at') DateTime? openedAt,@JsonKey(name: 'opened_by') OrderActor? openedBy,@JsonKey(name: 'closed_at') DateTime? closedAt,@JsonKey(name: 'closed_by') OrderActor? closedBy, PrintScheduleFigures figures, List<PrintScheduleEntry> entries
});


$OrderActorCopyWith<$Res>? get openedBy;$OrderActorCopyWith<$Res>? get closedBy;$PrintScheduleFiguresCopyWith<$Res> get figures;

}
/// @nodoc
class _$PrintScheduleCopyWithImpl<$Res>
    implements $PrintScheduleCopyWith<$Res> {
  _$PrintScheduleCopyWithImpl(this._self, this._then);

  final PrintSchedule _self;
  final $Res Function(PrintSchedule) _then;

/// Create a copy of PrintSchedule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? status = null,Object? version = null,Object? openedAt = freezed,Object? openedBy = freezed,Object? closedAt = freezed,Object? closedBy = freezed,Object? figures = null,Object? entries = null,}) {
  return _then(PrintSchedule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PrintScheduleStatus,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,openedAt: freezed == openedAt ? _self.openedAt : openedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,openedBy: freezed == openedBy ? _self.openedBy : openedBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedBy: freezed == closedBy ? _self.closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,figures: null == figures ? _self.figures : figures // ignore: cast_nullable_to_non_nullable
as PrintScheduleFigures,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<PrintScheduleEntry>,
  ));
}
/// Create a copy of PrintSchedule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get openedBy {
    if (_self.openedBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.openedBy!, (value) {
    return _then(_self.copyWith(openedBy: value));
  });
}/// Create a copy of PrintSchedule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get closedBy {
    if (_self.closedBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.closedBy!, (value) {
    return _then(_self.copyWith(closedBy: value));
  });
}/// Create a copy of PrintSchedule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PrintScheduleFiguresCopyWith<$Res> get figures {
  
  return $PrintScheduleFiguresCopyWith<$Res>(_self.figures, (value) {
    return _then(_self.copyWith(figures: value));
  });
}
}


/// Adds pattern-matching-related methods to [PrintSchedule].
extension PrintSchedulePatterns on PrintSchedule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PrintSchedule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PrintSchedule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PrintSchedule value)  $default,){
final _that = this;
switch (_that) {
case _PrintSchedule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PrintSchedule value)?  $default,){
final _that = this;
switch (_that) {
case _PrintSchedule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int number, @JsonKey(unknownEnumValue: PrintScheduleStatus.closed)  PrintScheduleStatus status,  int version, @JsonKey(name: 'opened_at')  DateTime? openedAt, @JsonKey(name: 'opened_by')  OrderActor? openedBy, @JsonKey(name: 'closed_at')  DateTime? closedAt, @JsonKey(name: 'closed_by')  OrderActor? closedBy,  PrintScheduleFigures figures,  List<PrintScheduleEntry> entries)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrintSchedule() when $default != null:
return $default(_that.id,_that.number,_that.status,_that.version,_that.openedAt,_that.openedBy,_that.closedAt,_that.closedBy,_that.figures,_that.entries);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int number, @JsonKey(unknownEnumValue: PrintScheduleStatus.closed)  PrintScheduleStatus status,  int version, @JsonKey(name: 'opened_at')  DateTime? openedAt, @JsonKey(name: 'opened_by')  OrderActor? openedBy, @JsonKey(name: 'closed_at')  DateTime? closedAt, @JsonKey(name: 'closed_by')  OrderActor? closedBy,  PrintScheduleFigures figures,  List<PrintScheduleEntry> entries)  $default,) {final _that = this;
switch (_that) {
case _PrintSchedule():
return $default(_that.id,_that.number,_that.status,_that.version,_that.openedAt,_that.openedBy,_that.closedAt,_that.closedBy,_that.figures,_that.entries);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int number, @JsonKey(unknownEnumValue: PrintScheduleStatus.closed)  PrintScheduleStatus status,  int version, @JsonKey(name: 'opened_at')  DateTime? openedAt, @JsonKey(name: 'opened_by')  OrderActor? openedBy, @JsonKey(name: 'closed_at')  DateTime? closedAt, @JsonKey(name: 'closed_by')  OrderActor? closedBy,  PrintScheduleFigures figures,  List<PrintScheduleEntry> entries)?  $default,) {final _that = this;
switch (_that) {
case _PrintSchedule() when $default != null:
return $default(_that.id,_that.number,_that.status,_that.version,_that.openedAt,_that.openedBy,_that.closedAt,_that.closedBy,_that.figures,_that.entries);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PrintSchedule extends PrintSchedule {
  const _PrintSchedule({required this.id, required this.number, @JsonKey(unknownEnumValue: PrintScheduleStatus.closed) required this.status, required this.version, @JsonKey(name: 'opened_at') this.openedAt, @JsonKey(name: 'opened_by') this.openedBy, @JsonKey(name: 'closed_at') this.closedAt, @JsonKey(name: 'closed_by') this.closedBy, required this.figures,  List<PrintScheduleEntry> entries = const <PrintScheduleEntry>[]}): _entries = entries,super._();
  factory _PrintSchedule.fromJson(Map<String, dynamic> json) => _$PrintScheduleFromJson(json);

@override final  int id;
@override final  int number;
@override@JsonKey(unknownEnumValue: PrintScheduleStatus.closed) final  PrintScheduleStatus status;
@override final  int version;
@override@JsonKey(name: 'opened_at') final  DateTime? openedAt;
@override@JsonKey(name: 'opened_by') final  OrderActor? openedBy;
@override@JsonKey(name: 'closed_at') final  DateTime? closedAt;
@override@JsonKey(name: 'closed_by') final  OrderActor? closedBy;
@override final  PrintScheduleFigures figures;
 final  List<PrintScheduleEntry> _entries;
@override@JsonKey() List<PrintScheduleEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}


/// Create a copy of PrintSchedule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrintScheduleCopyWith<_PrintSchedule> get copyWith => __$PrintScheduleCopyWithImpl<_PrintSchedule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PrintScheduleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrintSchedule&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.version, version) || other.version == version)&&(identical(other.openedAt, openedAt) || other.openedAt == openedAt)&&(identical(other.openedBy, openedBy) || other.openedBy == openedBy)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.closedBy, closedBy) || other.closedBy == closedBy)&&(identical(other.figures, figures) || other.figures == figures)&&const DeepCollectionEquality().equals(other.entries, _entries));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,number,status,version,openedAt,openedBy,closedAt,closedBy,figures,const DeepCollectionEquality().hash(_entries));
}

@override
String toString() {
    return 'PrintSchedule(id: $id, number: $number, status: $status, version: $version, openedAt: $openedAt, openedBy: $openedBy, closedAt: $closedAt, closedBy: $closedBy, figures: $figures, entries: $entries)';
}


}

/// @nodoc
abstract mixin class _$PrintScheduleCopyWith<$Res> implements $PrintScheduleCopyWith<$Res> {
  factory _$PrintScheduleCopyWith(_PrintSchedule value, $Res Function(_PrintSchedule) _then) = __$PrintScheduleCopyWithImpl;
@override @useResult
$Res call({
 int id, int number,@JsonKey(unknownEnumValue: PrintScheduleStatus.closed) PrintScheduleStatus status, int version,@JsonKey(name: 'opened_at') DateTime? openedAt,@JsonKey(name: 'opened_by') OrderActor? openedBy,@JsonKey(name: 'closed_at') DateTime? closedAt,@JsonKey(name: 'closed_by') OrderActor? closedBy, PrintScheduleFigures figures, List<PrintScheduleEntry> entries
});


@override $OrderActorCopyWith<$Res>? get openedBy;@override $OrderActorCopyWith<$Res>? get closedBy;@override $PrintScheduleFiguresCopyWith<$Res> get figures;

}
/// @nodoc
class __$PrintScheduleCopyWithImpl<$Res>
    implements _$PrintScheduleCopyWith<$Res> {
  __$PrintScheduleCopyWithImpl(this._self, this._then);

  final _PrintSchedule _self;
  final $Res Function(_PrintSchedule) _then;

/// Create a copy of PrintSchedule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? status = null,Object? version = null,Object? openedAt = freezed,Object? openedBy = freezed,Object? closedAt = freezed,Object? closedBy = freezed,Object? figures = null,Object? entries = null,}) {
  return _then(_PrintSchedule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PrintScheduleStatus,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,openedAt: freezed == openedAt ? _self.openedAt : openedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,openedBy: freezed == openedBy ? _self.openedBy : openedBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedBy: freezed == closedBy ? _self.closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as OrderActor?,figures: null == figures ? _self.figures : figures // ignore: cast_nullable_to_non_nullable
as PrintScheduleFigures,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<PrintScheduleEntry>,
  ));
}

/// Create a copy of PrintSchedule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get openedBy {
    if (_self.openedBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.openedBy!, (value) {
    return _then(_self.copyWith(openedBy: value));
  });
}/// Create a copy of PrintSchedule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderActorCopyWith<$Res>? get closedBy {
    if (_self.closedBy == null) {
    return null;
  }

  return $OrderActorCopyWith<$Res>(_self.closedBy!, (value) {
    return _then(_self.copyWith(closedBy: value));
  });
}/// Create a copy of PrintSchedule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PrintScheduleFiguresCopyWith<$Res> get figures {
  
  return $PrintScheduleFiguresCopyWith<$Res>(_self.figures, (value) {
    return _then(_self.copyWith(figures: value));
  });
}
}


/// @nodoc
mixin _$PrintScheduleFigures {

@JsonKey(name: 'orders_total') int get ordersTotal;@JsonKey(name: 'orders_completed') int get ordersCompleted;@JsonKey(name: 'orders_remaining') int get ordersRemaining;@JsonKey(name: 'orders_percent') double get ordersPercent;@JsonKey(name: 'bags_total') String get bagsTotal;@JsonKey(name: 'bags_printed') String get bagsPrinted;@JsonKey(name: 'bags_remaining') String get bagsRemaining;@JsonKey(name: 'bags_percent') double get bagsPercent;@JsonKey(name: 'kilos_total') String get kilosTotal;@JsonKey(name: 'kilos_printed') String get kilosPrinted;@JsonKey(name: 'carried_over') int get carriedOver;
/// Create a copy of PrintScheduleFigures
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrintScheduleFiguresCopyWith<PrintScheduleFigures> get copyWith => _$PrintScheduleFiguresCopyWithImpl<PrintScheduleFigures>(this as PrintScheduleFigures, _$identity);

  /// Serializes this PrintScheduleFigures to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PrintScheduleFigures;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrintScheduleFigures&&(identical(other.ordersTotal, _this.ordersTotal) || other.ordersTotal == _this.ordersTotal)&&(identical(other.ordersCompleted, _this.ordersCompleted) || other.ordersCompleted == _this.ordersCompleted)&&(identical(other.ordersRemaining, _this.ordersRemaining) || other.ordersRemaining == _this.ordersRemaining)&&(identical(other.ordersPercent, _this.ordersPercent) || other.ordersPercent == _this.ordersPercent)&&(identical(other.bagsTotal, _this.bagsTotal) || other.bagsTotal == _this.bagsTotal)&&(identical(other.bagsPrinted, _this.bagsPrinted) || other.bagsPrinted == _this.bagsPrinted)&&(identical(other.bagsRemaining, _this.bagsRemaining) || other.bagsRemaining == _this.bagsRemaining)&&(identical(other.bagsPercent, _this.bagsPercent) || other.bagsPercent == _this.bagsPercent)&&(identical(other.kilosTotal, _this.kilosTotal) || other.kilosTotal == _this.kilosTotal)&&(identical(other.kilosPrinted, _this.kilosPrinted) || other.kilosPrinted == _this.kilosPrinted)&&(identical(other.carriedOver, _this.carriedOver) || other.carriedOver == _this.carriedOver));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PrintScheduleFigures;
  return Object.hash(runtimeType,_this.ordersTotal,_this.ordersCompleted,_this.ordersRemaining,_this.ordersPercent,_this.bagsTotal,_this.bagsPrinted,_this.bagsRemaining,_this.bagsPercent,_this.kilosTotal,_this.kilosPrinted,_this.carriedOver);
}

@override
String toString() {
  final _this = this as PrintScheduleFigures;
  return 'PrintScheduleFigures(ordersTotal: ${_this.ordersTotal}, ordersCompleted: ${_this.ordersCompleted}, ordersRemaining: ${_this.ordersRemaining}, ordersPercent: ${_this.ordersPercent}, bagsTotal: ${_this.bagsTotal}, bagsPrinted: ${_this.bagsPrinted}, bagsRemaining: ${_this.bagsRemaining}, bagsPercent: ${_this.bagsPercent}, kilosTotal: ${_this.kilosTotal}, kilosPrinted: ${_this.kilosPrinted}, carriedOver: ${_this.carriedOver})';
}


}

/// @nodoc
abstract mixin class $PrintScheduleFiguresCopyWith<$Res>  {
  factory $PrintScheduleFiguresCopyWith(PrintScheduleFigures value, $Res Function(PrintScheduleFigures) _then) = _$PrintScheduleFiguresCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'orders_total') int ordersTotal,@JsonKey(name: 'orders_completed') int ordersCompleted,@JsonKey(name: 'orders_remaining') int ordersRemaining,@JsonKey(name: 'orders_percent') double ordersPercent,@JsonKey(name: 'bags_total') String bagsTotal,@JsonKey(name: 'bags_printed') String bagsPrinted,@JsonKey(name: 'bags_remaining') String bagsRemaining,@JsonKey(name: 'bags_percent') double bagsPercent,@JsonKey(name: 'kilos_total') String kilosTotal,@JsonKey(name: 'kilos_printed') String kilosPrinted,@JsonKey(name: 'carried_over') int carriedOver
});




}
/// @nodoc
class _$PrintScheduleFiguresCopyWithImpl<$Res>
    implements $PrintScheduleFiguresCopyWith<$Res> {
  _$PrintScheduleFiguresCopyWithImpl(this._self, this._then);

  final PrintScheduleFigures _self;
  final $Res Function(PrintScheduleFigures) _then;

/// Create a copy of PrintScheduleFigures
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ordersTotal = null,Object? ordersCompleted = null,Object? ordersRemaining = null,Object? ordersPercent = null,Object? bagsTotal = null,Object? bagsPrinted = null,Object? bagsRemaining = null,Object? bagsPercent = null,Object? kilosTotal = null,Object? kilosPrinted = null,Object? carriedOver = null,}) {
  return _then(PrintScheduleFigures(
ordersTotal: null == ordersTotal ? _self.ordersTotal : ordersTotal // ignore: cast_nullable_to_non_nullable
as int,ordersCompleted: null == ordersCompleted ? _self.ordersCompleted : ordersCompleted // ignore: cast_nullable_to_non_nullable
as int,ordersRemaining: null == ordersRemaining ? _self.ordersRemaining : ordersRemaining // ignore: cast_nullable_to_non_nullable
as int,ordersPercent: null == ordersPercent ? _self.ordersPercent : ordersPercent // ignore: cast_nullable_to_non_nullable
as double,bagsTotal: null == bagsTotal ? _self.bagsTotal : bagsTotal // ignore: cast_nullable_to_non_nullable
as String,bagsPrinted: null == bagsPrinted ? _self.bagsPrinted : bagsPrinted // ignore: cast_nullable_to_non_nullable
as String,bagsRemaining: null == bagsRemaining ? _self.bagsRemaining : bagsRemaining // ignore: cast_nullable_to_non_nullable
as String,bagsPercent: null == bagsPercent ? _self.bagsPercent : bagsPercent // ignore: cast_nullable_to_non_nullable
as double,kilosTotal: null == kilosTotal ? _self.kilosTotal : kilosTotal // ignore: cast_nullable_to_non_nullable
as String,kilosPrinted: null == kilosPrinted ? _self.kilosPrinted : kilosPrinted // ignore: cast_nullable_to_non_nullable
as String,carriedOver: null == carriedOver ? _self.carriedOver : carriedOver // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PrintScheduleFigures].
extension PrintScheduleFiguresPatterns on PrintScheduleFigures {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PrintScheduleFigures value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PrintScheduleFigures() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PrintScheduleFigures value)  $default,){
final _that = this;
switch (_that) {
case _PrintScheduleFigures():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PrintScheduleFigures value)?  $default,){
final _that = this;
switch (_that) {
case _PrintScheduleFigures() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'orders_total')  int ordersTotal, @JsonKey(name: 'orders_completed')  int ordersCompleted, @JsonKey(name: 'orders_remaining')  int ordersRemaining, @JsonKey(name: 'orders_percent')  double ordersPercent, @JsonKey(name: 'bags_total')  String bagsTotal, @JsonKey(name: 'bags_printed')  String bagsPrinted, @JsonKey(name: 'bags_remaining')  String bagsRemaining, @JsonKey(name: 'bags_percent')  double bagsPercent, @JsonKey(name: 'kilos_total')  String kilosTotal, @JsonKey(name: 'kilos_printed')  String kilosPrinted, @JsonKey(name: 'carried_over')  int carriedOver)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrintScheduleFigures() when $default != null:
return $default(_that.ordersTotal,_that.ordersCompleted,_that.ordersRemaining,_that.ordersPercent,_that.bagsTotal,_that.bagsPrinted,_that.bagsRemaining,_that.bagsPercent,_that.kilosTotal,_that.kilosPrinted,_that.carriedOver);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'orders_total')  int ordersTotal, @JsonKey(name: 'orders_completed')  int ordersCompleted, @JsonKey(name: 'orders_remaining')  int ordersRemaining, @JsonKey(name: 'orders_percent')  double ordersPercent, @JsonKey(name: 'bags_total')  String bagsTotal, @JsonKey(name: 'bags_printed')  String bagsPrinted, @JsonKey(name: 'bags_remaining')  String bagsRemaining, @JsonKey(name: 'bags_percent')  double bagsPercent, @JsonKey(name: 'kilos_total')  String kilosTotal, @JsonKey(name: 'kilos_printed')  String kilosPrinted, @JsonKey(name: 'carried_over')  int carriedOver)  $default,) {final _that = this;
switch (_that) {
case _PrintScheduleFigures():
return $default(_that.ordersTotal,_that.ordersCompleted,_that.ordersRemaining,_that.ordersPercent,_that.bagsTotal,_that.bagsPrinted,_that.bagsRemaining,_that.bagsPercent,_that.kilosTotal,_that.kilosPrinted,_that.carriedOver);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'orders_total')  int ordersTotal, @JsonKey(name: 'orders_completed')  int ordersCompleted, @JsonKey(name: 'orders_remaining')  int ordersRemaining, @JsonKey(name: 'orders_percent')  double ordersPercent, @JsonKey(name: 'bags_total')  String bagsTotal, @JsonKey(name: 'bags_printed')  String bagsPrinted, @JsonKey(name: 'bags_remaining')  String bagsRemaining, @JsonKey(name: 'bags_percent')  double bagsPercent, @JsonKey(name: 'kilos_total')  String kilosTotal, @JsonKey(name: 'kilos_printed')  String kilosPrinted, @JsonKey(name: 'carried_over')  int carriedOver)?  $default,) {final _that = this;
switch (_that) {
case _PrintScheduleFigures() when $default != null:
return $default(_that.ordersTotal,_that.ordersCompleted,_that.ordersRemaining,_that.ordersPercent,_that.bagsTotal,_that.bagsPrinted,_that.bagsRemaining,_that.bagsPercent,_that.kilosTotal,_that.kilosPrinted,_that.carriedOver);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PrintScheduleFigures extends PrintScheduleFigures {
  const _PrintScheduleFigures({@JsonKey(name: 'orders_total') required this.ordersTotal, @JsonKey(name: 'orders_completed') required this.ordersCompleted, @JsonKey(name: 'orders_remaining') required this.ordersRemaining, @JsonKey(name: 'orders_percent') required this.ordersPercent, @JsonKey(name: 'bags_total') required this.bagsTotal, @JsonKey(name: 'bags_printed') required this.bagsPrinted, @JsonKey(name: 'bags_remaining') required this.bagsRemaining, @JsonKey(name: 'bags_percent') required this.bagsPercent, @JsonKey(name: 'kilos_total') required this.kilosTotal, @JsonKey(name: 'kilos_printed') required this.kilosPrinted, @JsonKey(name: 'carried_over') this.carriedOver = 0}): super._();
  factory _PrintScheduleFigures.fromJson(Map<String, dynamic> json) => _$PrintScheduleFiguresFromJson(json);

@override@JsonKey(name: 'orders_total') final  int ordersTotal;
@override@JsonKey(name: 'orders_completed') final  int ordersCompleted;
@override@JsonKey(name: 'orders_remaining') final  int ordersRemaining;
@override@JsonKey(name: 'orders_percent') final  double ordersPercent;
@override@JsonKey(name: 'bags_total') final  String bagsTotal;
@override@JsonKey(name: 'bags_printed') final  String bagsPrinted;
@override@JsonKey(name: 'bags_remaining') final  String bagsRemaining;
@override@JsonKey(name: 'bags_percent') final  double bagsPercent;
@override@JsonKey(name: 'kilos_total') final  String kilosTotal;
@override@JsonKey(name: 'kilos_printed') final  String kilosPrinted;
@override@JsonKey(name: 'carried_over') final  int carriedOver;

/// Create a copy of PrintScheduleFigures
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrintScheduleFiguresCopyWith<_PrintScheduleFigures> get copyWith => __$PrintScheduleFiguresCopyWithImpl<_PrintScheduleFigures>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PrintScheduleFiguresToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrintScheduleFigures&&(identical(other.ordersTotal, ordersTotal) || other.ordersTotal == ordersTotal)&&(identical(other.ordersCompleted, ordersCompleted) || other.ordersCompleted == ordersCompleted)&&(identical(other.ordersRemaining, ordersRemaining) || other.ordersRemaining == ordersRemaining)&&(identical(other.ordersPercent, ordersPercent) || other.ordersPercent == ordersPercent)&&(identical(other.bagsTotal, bagsTotal) || other.bagsTotal == bagsTotal)&&(identical(other.bagsPrinted, bagsPrinted) || other.bagsPrinted == bagsPrinted)&&(identical(other.bagsRemaining, bagsRemaining) || other.bagsRemaining == bagsRemaining)&&(identical(other.bagsPercent, bagsPercent) || other.bagsPercent == bagsPercent)&&(identical(other.kilosTotal, kilosTotal) || other.kilosTotal == kilosTotal)&&(identical(other.kilosPrinted, kilosPrinted) || other.kilosPrinted == kilosPrinted)&&(identical(other.carriedOver, carriedOver) || other.carriedOver == carriedOver));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ordersTotal,ordersCompleted,ordersRemaining,ordersPercent,bagsTotal,bagsPrinted,bagsRemaining,bagsPercent,kilosTotal,kilosPrinted,carriedOver);
}

@override
String toString() {
    return 'PrintScheduleFigures(ordersTotal: $ordersTotal, ordersCompleted: $ordersCompleted, ordersRemaining: $ordersRemaining, ordersPercent: $ordersPercent, bagsTotal: $bagsTotal, bagsPrinted: $bagsPrinted, bagsRemaining: $bagsRemaining, bagsPercent: $bagsPercent, kilosTotal: $kilosTotal, kilosPrinted: $kilosPrinted, carriedOver: $carriedOver)';
}


}

/// @nodoc
abstract mixin class _$PrintScheduleFiguresCopyWith<$Res> implements $PrintScheduleFiguresCopyWith<$Res> {
  factory _$PrintScheduleFiguresCopyWith(_PrintScheduleFigures value, $Res Function(_PrintScheduleFigures) _then) = __$PrintScheduleFiguresCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'orders_total') int ordersTotal,@JsonKey(name: 'orders_completed') int ordersCompleted,@JsonKey(name: 'orders_remaining') int ordersRemaining,@JsonKey(name: 'orders_percent') double ordersPercent,@JsonKey(name: 'bags_total') String bagsTotal,@JsonKey(name: 'bags_printed') String bagsPrinted,@JsonKey(name: 'bags_remaining') String bagsRemaining,@JsonKey(name: 'bags_percent') double bagsPercent,@JsonKey(name: 'kilos_total') String kilosTotal,@JsonKey(name: 'kilos_printed') String kilosPrinted,@JsonKey(name: 'carried_over') int carriedOver
});




}
/// @nodoc
class __$PrintScheduleFiguresCopyWithImpl<$Res>
    implements _$PrintScheduleFiguresCopyWith<$Res> {
  __$PrintScheduleFiguresCopyWithImpl(this._self, this._then);

  final _PrintScheduleFigures _self;
  final $Res Function(_PrintScheduleFigures) _then;

/// Create a copy of PrintScheduleFigures
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ordersTotal = null,Object? ordersCompleted = null,Object? ordersRemaining = null,Object? ordersPercent = null,Object? bagsTotal = null,Object? bagsPrinted = null,Object? bagsRemaining = null,Object? bagsPercent = null,Object? kilosTotal = null,Object? kilosPrinted = null,Object? carriedOver = null,}) {
  return _then(_PrintScheduleFigures(
ordersTotal: null == ordersTotal ? _self.ordersTotal : ordersTotal // ignore: cast_nullable_to_non_nullable
as int,ordersCompleted: null == ordersCompleted ? _self.ordersCompleted : ordersCompleted // ignore: cast_nullable_to_non_nullable
as int,ordersRemaining: null == ordersRemaining ? _self.ordersRemaining : ordersRemaining // ignore: cast_nullable_to_non_nullable
as int,ordersPercent: null == ordersPercent ? _self.ordersPercent : ordersPercent // ignore: cast_nullable_to_non_nullable
as double,bagsTotal: null == bagsTotal ? _self.bagsTotal : bagsTotal // ignore: cast_nullable_to_non_nullable
as String,bagsPrinted: null == bagsPrinted ? _self.bagsPrinted : bagsPrinted // ignore: cast_nullable_to_non_nullable
as String,bagsRemaining: null == bagsRemaining ? _self.bagsRemaining : bagsRemaining // ignore: cast_nullable_to_non_nullable
as String,bagsPercent: null == bagsPercent ? _self.bagsPercent : bagsPercent // ignore: cast_nullable_to_non_nullable
as double,kilosTotal: null == kilosTotal ? _self.kilosTotal : kilosTotal // ignore: cast_nullable_to_non_nullable
as String,kilosPrinted: null == kilosPrinted ? _self.kilosPrinted : kilosPrinted // ignore: cast_nullable_to_non_nullable
as String,carriedOver: null == carriedOver ? _self.carriedOver : carriedOver // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PrintScheduleEntry {

 int get id; int get position;@JsonKey(name: 'order_id') int get orderId;@JsonKey(name: 'order_code') String? get orderCode;@JsonKey(name: 'customer_code') String? get customerCode;@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus? get status; bool get completed;/// The order was deleted. It keeps its last status, which is why this is sent beside it.
 bool get archived; String get bags; String get kilos;@JsonKey(name: 'carried_in') bool get carriedIn;@JsonKey(name: 'carried_over') bool get carriedOver; Order? get order;
/// Create a copy of PrintScheduleEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrintScheduleEntryCopyWith<PrintScheduleEntry> get copyWith => _$PrintScheduleEntryCopyWithImpl<PrintScheduleEntry>(this as PrintScheduleEntry, _$identity);

  /// Serializes this PrintScheduleEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PrintScheduleEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrintScheduleEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.orderCode, _this.orderCode) || other.orderCode == _this.orderCode)&&(identical(other.customerCode, _this.customerCode) || other.customerCode == _this.customerCode)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.completed, _this.completed) || other.completed == _this.completed)&&(identical(other.archived, _this.archived) || other.archived == _this.archived)&&(identical(other.bags, _this.bags) || other.bags == _this.bags)&&(identical(other.kilos, _this.kilos) || other.kilos == _this.kilos)&&(identical(other.carriedIn, _this.carriedIn) || other.carriedIn == _this.carriedIn)&&(identical(other.carriedOver, _this.carriedOver) || other.carriedOver == _this.carriedOver)&&(identical(other.order, _this.order) || other.order == _this.order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PrintScheduleEntry;
  return Object.hash(runtimeType,_this.id,_this.position,_this.orderId,_this.orderCode,_this.customerCode,_this.status,_this.completed,_this.archived,_this.bags,_this.kilos,_this.carriedIn,_this.carriedOver,_this.order);
}

@override
String toString() {
  final _this = this as PrintScheduleEntry;
  return 'PrintScheduleEntry(id: ${_this.id}, position: ${_this.position}, orderId: ${_this.orderId}, orderCode: ${_this.orderCode}, customerCode: ${_this.customerCode}, status: ${_this.status}, completed: ${_this.completed}, archived: ${_this.archived}, bags: ${_this.bags}, kilos: ${_this.kilos}, carriedIn: ${_this.carriedIn}, carriedOver: ${_this.carriedOver}, order: ${_this.order})';
}


}

/// @nodoc
abstract mixin class $PrintScheduleEntryCopyWith<$Res>  {
  factory $PrintScheduleEntryCopyWith(PrintScheduleEntry value, $Res Function(PrintScheduleEntry) _then) = _$PrintScheduleEntryCopyWithImpl;
@useResult
$Res call({
 int id, int position,@JsonKey(name: 'order_id') int orderId,@JsonKey(name: 'order_code') String? orderCode,@JsonKey(name: 'customer_code') String? customerCode,@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus? status, bool completed, bool archived, String bags, String kilos,@JsonKey(name: 'carried_in') bool carriedIn,@JsonKey(name: 'carried_over') bool carriedOver, Order? order
});


$OrderCopyWith<$Res>? get order;

}
/// @nodoc
class _$PrintScheduleEntryCopyWithImpl<$Res>
    implements $PrintScheduleEntryCopyWith<$Res> {
  _$PrintScheduleEntryCopyWithImpl(this._self, this._then);

  final PrintScheduleEntry _self;
  final $Res Function(PrintScheduleEntry) _then;

/// Create a copy of PrintScheduleEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? position = null,Object? orderId = null,Object? orderCode = freezed,Object? customerCode = freezed,Object? status = freezed,Object? completed = null,Object? archived = null,Object? bags = null,Object? kilos = null,Object? carriedIn = null,Object? carriedOver = null,Object? order = freezed,}) {
  return _then(PrintScheduleEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as int,orderCode: freezed == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String?,customerCode: freezed == customerCode ? _self.customerCode : customerCode // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus?,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,bags: null == bags ? _self.bags : bags // ignore: cast_nullable_to_non_nullable
as String,kilos: null == kilos ? _self.kilos : kilos // ignore: cast_nullable_to_non_nullable
as String,carriedIn: null == carriedIn ? _self.carriedIn : carriedIn // ignore: cast_nullable_to_non_nullable
as bool,carriedOver: null == carriedOver ? _self.carriedOver : carriedOver // ignore: cast_nullable_to_non_nullable
as bool,order: freezed == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as Order?,
  ));
}
/// Create a copy of PrintScheduleEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderCopyWith<$Res>? get order {
    if (_self.order == null) {
    return null;
  }

  return $OrderCopyWith<$Res>(_self.order!, (value) {
    return _then(_self.copyWith(order: value));
  });
}
}


/// Adds pattern-matching-related methods to [PrintScheduleEntry].
extension PrintScheduleEntryPatterns on PrintScheduleEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PrintScheduleEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PrintScheduleEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PrintScheduleEntry value)  $default,){
final _that = this;
switch (_that) {
case _PrintScheduleEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PrintScheduleEntry value)?  $default,){
final _that = this;
switch (_that) {
case _PrintScheduleEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int position, @JsonKey(name: 'order_id')  int orderId, @JsonKey(name: 'order_code')  String? orderCode, @JsonKey(name: 'customer_code')  String? customerCode, @JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus? status,  bool completed,  bool archived,  String bags,  String kilos, @JsonKey(name: 'carried_in')  bool carriedIn, @JsonKey(name: 'carried_over')  bool carriedOver,  Order? order)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrintScheduleEntry() when $default != null:
return $default(_that.id,_that.position,_that.orderId,_that.orderCode,_that.customerCode,_that.status,_that.completed,_that.archived,_that.bags,_that.kilos,_that.carriedIn,_that.carriedOver,_that.order);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int position, @JsonKey(name: 'order_id')  int orderId, @JsonKey(name: 'order_code')  String? orderCode, @JsonKey(name: 'customer_code')  String? customerCode, @JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus? status,  bool completed,  bool archived,  String bags,  String kilos, @JsonKey(name: 'carried_in')  bool carriedIn, @JsonKey(name: 'carried_over')  bool carriedOver,  Order? order)  $default,) {final _that = this;
switch (_that) {
case _PrintScheduleEntry():
return $default(_that.id,_that.position,_that.orderId,_that.orderCode,_that.customerCode,_that.status,_that.completed,_that.archived,_that.bags,_that.kilos,_that.carriedIn,_that.carriedOver,_that.order);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int position, @JsonKey(name: 'order_id')  int orderId, @JsonKey(name: 'order_code')  String? orderCode, @JsonKey(name: 'customer_code')  String? customerCode, @JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus? status,  bool completed,  bool archived,  String bags,  String kilos, @JsonKey(name: 'carried_in')  bool carriedIn, @JsonKey(name: 'carried_over')  bool carriedOver,  Order? order)?  $default,) {final _that = this;
switch (_that) {
case _PrintScheduleEntry() when $default != null:
return $default(_that.id,_that.position,_that.orderId,_that.orderCode,_that.customerCode,_that.status,_that.completed,_that.archived,_that.bags,_that.kilos,_that.carriedIn,_that.carriedOver,_that.order);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PrintScheduleEntry implements PrintScheduleEntry {
  const _PrintScheduleEntry({required this.id, required this.position, @JsonKey(name: 'order_id') required this.orderId, @JsonKey(name: 'order_code') this.orderCode, @JsonKey(name: 'customer_code') this.customerCode, @JsonKey(unknownEnumValue: OrderStatus.unknown) this.status, this.completed = false, this.archived = false, this.bags = '0.000', this.kilos = '0.000', @JsonKey(name: 'carried_in') this.carriedIn = false, @JsonKey(name: 'carried_over') this.carriedOver = false, this.order});
  factory _PrintScheduleEntry.fromJson(Map<String, dynamic> json) => _$PrintScheduleEntryFromJson(json);

@override final  int id;
@override final  int position;
@override@JsonKey(name: 'order_id') final  int orderId;
@override@JsonKey(name: 'order_code') final  String? orderCode;
@override@JsonKey(name: 'customer_code') final  String? customerCode;
@override@JsonKey(unknownEnumValue: OrderStatus.unknown) final  OrderStatus? status;
@override@JsonKey() final  bool completed;
/// The order was deleted. It keeps its last status, which is why this is sent beside it.
@override@JsonKey() final  bool archived;
@override@JsonKey() final  String bags;
@override@JsonKey() final  String kilos;
@override@JsonKey(name: 'carried_in') final  bool carriedIn;
@override@JsonKey(name: 'carried_over') final  bool carriedOver;
@override final  Order? order;

/// Create a copy of PrintScheduleEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrintScheduleEntryCopyWith<_PrintScheduleEntry> get copyWith => __$PrintScheduleEntryCopyWithImpl<_PrintScheduleEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PrintScheduleEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrintScheduleEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderCode, orderCode) || other.orderCode == orderCode)&&(identical(other.customerCode, customerCode) || other.customerCode == customerCode)&&(identical(other.status, status) || other.status == status)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.archived, archived) || other.archived == archived)&&(identical(other.bags, bags) || other.bags == bags)&&(identical(other.kilos, kilos) || other.kilos == kilos)&&(identical(other.carriedIn, carriedIn) || other.carriedIn == carriedIn)&&(identical(other.carriedOver, carriedOver) || other.carriedOver == carriedOver)&&(identical(other.order, order) || other.order == order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,orderId,orderCode,customerCode,status,completed,archived,bags,kilos,carriedIn,carriedOver,order);
}

@override
String toString() {
    return 'PrintScheduleEntry(id: $id, position: $position, orderId: $orderId, orderCode: $orderCode, customerCode: $customerCode, status: $status, completed: $completed, archived: $archived, bags: $bags, kilos: $kilos, carriedIn: $carriedIn, carriedOver: $carriedOver, order: $order)';
}


}

/// @nodoc
abstract mixin class _$PrintScheduleEntryCopyWith<$Res> implements $PrintScheduleEntryCopyWith<$Res> {
  factory _$PrintScheduleEntryCopyWith(_PrintScheduleEntry value, $Res Function(_PrintScheduleEntry) _then) = __$PrintScheduleEntryCopyWithImpl;
@override @useResult
$Res call({
 int id, int position,@JsonKey(name: 'order_id') int orderId,@JsonKey(name: 'order_code') String? orderCode,@JsonKey(name: 'customer_code') String? customerCode,@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus? status, bool completed, bool archived, String bags, String kilos,@JsonKey(name: 'carried_in') bool carriedIn,@JsonKey(name: 'carried_over') bool carriedOver, Order? order
});


@override $OrderCopyWith<$Res>? get order;

}
/// @nodoc
class __$PrintScheduleEntryCopyWithImpl<$Res>
    implements _$PrintScheduleEntryCopyWith<$Res> {
  __$PrintScheduleEntryCopyWithImpl(this._self, this._then);

  final _PrintScheduleEntry _self;
  final $Res Function(_PrintScheduleEntry) _then;

/// Create a copy of PrintScheduleEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? orderId = null,Object? orderCode = freezed,Object? customerCode = freezed,Object? status = freezed,Object? completed = null,Object? archived = null,Object? bags = null,Object? kilos = null,Object? carriedIn = null,Object? carriedOver = null,Object? order = freezed,}) {
  return _then(_PrintScheduleEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as int,orderCode: freezed == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String?,customerCode: freezed == customerCode ? _self.customerCode : customerCode // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus?,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,bags: null == bags ? _self.bags : bags // ignore: cast_nullable_to_non_nullable
as String,kilos: null == kilos ? _self.kilos : kilos // ignore: cast_nullable_to_non_nullable
as String,carriedIn: null == carriedIn ? _self.carriedIn : carriedIn // ignore: cast_nullable_to_non_nullable
as bool,carriedOver: null == carriedOver ? _self.carriedOver : carriedOver // ignore: cast_nullable_to_non_nullable
as bool,order: freezed == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as Order?,
  ));
}

/// Create a copy of PrintScheduleEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderCopyWith<$Res>? get order {
    if (_self.order == null) {
    return null;
  }

  return $OrderCopyWith<$Res>(_self.order!, (value) {
    return _then(_self.copyWith(order: value));
  });
}
}

// dart format on
