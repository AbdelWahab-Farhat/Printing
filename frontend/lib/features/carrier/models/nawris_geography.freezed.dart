// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nawris_geography.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NawrisGeographyFinding {

 String get kind;@JsonKey(name: 'city_id') int? get cityId;@JsonKey(name: 'city_name') String? get cityName;@JsonKey(name: 'region_id') int? get regionId;@JsonKey(name: 'region_name') String? get regionName;@JsonKey(name: 'old_name') String? get oldName;@JsonKey(name: 'new_name') String? get newName;/// Orders still waiting to be sent that use the city or region; 0 for kinds that do not count.
@JsonKey(name: 'affected_orders') int get affectedOrders;
/// Create a copy of NawrisGeographyFinding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NawrisGeographyFindingCopyWith<NawrisGeographyFinding> get copyWith => _$NawrisGeographyFindingCopyWithImpl<NawrisGeographyFinding>(this as NawrisGeographyFinding, _$identity);

  /// Serializes this NawrisGeographyFinding to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NawrisGeographyFinding;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NawrisGeographyFinding&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.cityName, _this.cityName) || other.cityName == _this.cityName)&&(identical(other.regionId, _this.regionId) || other.regionId == _this.regionId)&&(identical(other.regionName, _this.regionName) || other.regionName == _this.regionName)&&(identical(other.oldName, _this.oldName) || other.oldName == _this.oldName)&&(identical(other.newName, _this.newName) || other.newName == _this.newName)&&(identical(other.affectedOrders, _this.affectedOrders) || other.affectedOrders == _this.affectedOrders));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NawrisGeographyFinding;
  return Object.hash(runtimeType,_this.kind,_this.cityId,_this.cityName,_this.regionId,_this.regionName,_this.oldName,_this.newName,_this.affectedOrders);
}

@override
String toString() {
  final _this = this as NawrisGeographyFinding;
  return 'NawrisGeographyFinding(kind: ${_this.kind}, cityId: ${_this.cityId}, cityName: ${_this.cityName}, regionId: ${_this.regionId}, regionName: ${_this.regionName}, oldName: ${_this.oldName}, newName: ${_this.newName}, affectedOrders: ${_this.affectedOrders})';
}


}

/// @nodoc
abstract mixin class $NawrisGeographyFindingCopyWith<$Res>  {
  factory $NawrisGeographyFindingCopyWith(NawrisGeographyFinding value, $Res Function(NawrisGeographyFinding) _then) = _$NawrisGeographyFindingCopyWithImpl;
@useResult
$Res call({
 String kind,@JsonKey(name: 'city_id') int? cityId,@JsonKey(name: 'city_name') String? cityName,@JsonKey(name: 'region_id') int? regionId,@JsonKey(name: 'region_name') String? regionName,@JsonKey(name: 'old_name') String? oldName,@JsonKey(name: 'new_name') String? newName,@JsonKey(name: 'affected_orders') int affectedOrders
});




}
/// @nodoc
class _$NawrisGeographyFindingCopyWithImpl<$Res>
    implements $NawrisGeographyFindingCopyWith<$Res> {
  _$NawrisGeographyFindingCopyWithImpl(this._self, this._then);

  final NawrisGeographyFinding _self;
  final $Res Function(NawrisGeographyFinding) _then;

/// Create a copy of NawrisGeographyFinding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? cityId = freezed,Object? cityName = freezed,Object? regionId = freezed,Object? regionName = freezed,Object? oldName = freezed,Object? newName = freezed,Object? affectedOrders = null,}) {
  return _then(NawrisGeographyFinding(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as int?,cityName: freezed == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String?,regionId: freezed == regionId ? _self.regionId : regionId // ignore: cast_nullable_to_non_nullable
as int?,regionName: freezed == regionName ? _self.regionName : regionName // ignore: cast_nullable_to_non_nullable
as String?,oldName: freezed == oldName ? _self.oldName : oldName // ignore: cast_nullable_to_non_nullable
as String?,newName: freezed == newName ? _self.newName : newName // ignore: cast_nullable_to_non_nullable
as String?,affectedOrders: null == affectedOrders ? _self.affectedOrders : affectedOrders // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [NawrisGeographyFinding].
extension NawrisGeographyFindingPatterns on NawrisGeographyFinding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NawrisGeographyFinding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NawrisGeographyFinding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NawrisGeographyFinding value)  $default,){
final _that = this;
switch (_that) {
case _NawrisGeographyFinding():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NawrisGeographyFinding value)?  $default,){
final _that = this;
switch (_that) {
case _NawrisGeographyFinding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String kind, @JsonKey(name: 'city_id')  int? cityId, @JsonKey(name: 'city_name')  String? cityName, @JsonKey(name: 'region_id')  int? regionId, @JsonKey(name: 'region_name')  String? regionName, @JsonKey(name: 'old_name')  String? oldName, @JsonKey(name: 'new_name')  String? newName, @JsonKey(name: 'affected_orders')  int affectedOrders)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NawrisGeographyFinding() when $default != null:
return $default(_that.kind,_that.cityId,_that.cityName,_that.regionId,_that.regionName,_that.oldName,_that.newName,_that.affectedOrders);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String kind, @JsonKey(name: 'city_id')  int? cityId, @JsonKey(name: 'city_name')  String? cityName, @JsonKey(name: 'region_id')  int? regionId, @JsonKey(name: 'region_name')  String? regionName, @JsonKey(name: 'old_name')  String? oldName, @JsonKey(name: 'new_name')  String? newName, @JsonKey(name: 'affected_orders')  int affectedOrders)  $default,) {final _that = this;
switch (_that) {
case _NawrisGeographyFinding():
return $default(_that.kind,_that.cityId,_that.cityName,_that.regionId,_that.regionName,_that.oldName,_that.newName,_that.affectedOrders);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String kind, @JsonKey(name: 'city_id')  int? cityId, @JsonKey(name: 'city_name')  String? cityName, @JsonKey(name: 'region_id')  int? regionId, @JsonKey(name: 'region_name')  String? regionName, @JsonKey(name: 'old_name')  String? oldName, @JsonKey(name: 'new_name')  String? newName, @JsonKey(name: 'affected_orders')  int affectedOrders)?  $default,) {final _that = this;
switch (_that) {
case _NawrisGeographyFinding() when $default != null:
return $default(_that.kind,_that.cityId,_that.cityName,_that.regionId,_that.regionName,_that.oldName,_that.newName,_that.affectedOrders);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NawrisGeographyFinding implements NawrisGeographyFinding {
  const _NawrisGeographyFinding({required this.kind, @JsonKey(name: 'city_id') this.cityId, @JsonKey(name: 'city_name') this.cityName, @JsonKey(name: 'region_id') this.regionId, @JsonKey(name: 'region_name') this.regionName, @JsonKey(name: 'old_name') this.oldName, @JsonKey(name: 'new_name') this.newName, @JsonKey(name: 'affected_orders') this.affectedOrders = 0});
  factory _NawrisGeographyFinding.fromJson(Map<String, dynamic> json) => _$NawrisGeographyFindingFromJson(json);

@override final  String kind;
@override@JsonKey(name: 'city_id') final  int? cityId;
@override@JsonKey(name: 'city_name') final  String? cityName;
@override@JsonKey(name: 'region_id') final  int? regionId;
@override@JsonKey(name: 'region_name') final  String? regionName;
@override@JsonKey(name: 'old_name') final  String? oldName;
@override@JsonKey(name: 'new_name') final  String? newName;
/// Orders still waiting to be sent that use the city or region; 0 for kinds that do not count.
@override@JsonKey(name: 'affected_orders') final  int affectedOrders;

/// Create a copy of NawrisGeographyFinding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NawrisGeographyFindingCopyWith<_NawrisGeographyFinding> get copyWith => __$NawrisGeographyFindingCopyWithImpl<_NawrisGeographyFinding>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NawrisGeographyFindingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NawrisGeographyFinding&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.regionId, regionId) || other.regionId == regionId)&&(identical(other.regionName, regionName) || other.regionName == regionName)&&(identical(other.oldName, oldName) || other.oldName == oldName)&&(identical(other.newName, newName) || other.newName == newName)&&(identical(other.affectedOrders, affectedOrders) || other.affectedOrders == affectedOrders));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,cityId,cityName,regionId,regionName,oldName,newName,affectedOrders);
}

@override
String toString() {
    return 'NawrisGeographyFinding(kind: $kind, cityId: $cityId, cityName: $cityName, regionId: $regionId, regionName: $regionName, oldName: $oldName, newName: $newName, affectedOrders: $affectedOrders)';
}


}

/// @nodoc
abstract mixin class _$NawrisGeographyFindingCopyWith<$Res> implements $NawrisGeographyFindingCopyWith<$Res> {
  factory _$NawrisGeographyFindingCopyWith(_NawrisGeographyFinding value, $Res Function(_NawrisGeographyFinding) _then) = __$NawrisGeographyFindingCopyWithImpl;
@override @useResult
$Res call({
 String kind,@JsonKey(name: 'city_id') int? cityId,@JsonKey(name: 'city_name') String? cityName,@JsonKey(name: 'region_id') int? regionId,@JsonKey(name: 'region_name') String? regionName,@JsonKey(name: 'old_name') String? oldName,@JsonKey(name: 'new_name') String? newName,@JsonKey(name: 'affected_orders') int affectedOrders
});




}
/// @nodoc
class __$NawrisGeographyFindingCopyWithImpl<$Res>
    implements _$NawrisGeographyFindingCopyWith<$Res> {
  __$NawrisGeographyFindingCopyWithImpl(this._self, this._then);

  final _NawrisGeographyFinding _self;
  final $Res Function(_NawrisGeographyFinding) _then;

/// Create a copy of NawrisGeographyFinding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? cityId = freezed,Object? cityName = freezed,Object? regionId = freezed,Object? regionName = freezed,Object? oldName = freezed,Object? newName = freezed,Object? affectedOrders = null,}) {
  return _then(_NawrisGeographyFinding(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as int?,cityName: freezed == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String?,regionId: freezed == regionId ? _self.regionId : regionId // ignore: cast_nullable_to_non_nullable
as int?,regionName: freezed == regionName ? _self.regionName : regionName // ignore: cast_nullable_to_non_nullable
as String?,oldName: freezed == oldName ? _self.oldName : oldName // ignore: cast_nullable_to_non_nullable
as String?,newName: freezed == newName ? _self.newName : newName // ignore: cast_nullable_to_non_nullable
as String?,affectedOrders: null == affectedOrders ? _self.affectedOrders : affectedOrders // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$NawrisGeographyReport {

 List<NawrisGeographyFinding> get findings;/// Our cities that have no match on their list.
@JsonKey(name: 'unmatched_cities') List<String> get unmatchedCities;/// Regions with no match, written "city — region".
@JsonKey(name: 'unmatched_regions') List<String> get unmatchedRegions;/// Cities skipped because their area list came back empty.
@JsonKey(name: 'skipped_cities') List<String> get skippedCities; int get applied; int get pending;/// Proposals replaced by a newer finding in this run.
 int get superseded;
/// Create a copy of NawrisGeographyReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NawrisGeographyReportCopyWith<NawrisGeographyReport> get copyWith => _$NawrisGeographyReportCopyWithImpl<NawrisGeographyReport>(this as NawrisGeographyReport, _$identity);

  /// Serializes this NawrisGeographyReport to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NawrisGeographyReport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NawrisGeographyReport&&const DeepCollectionEquality().equals(other.findings, _this.findings)&&const DeepCollectionEquality().equals(other.unmatchedCities, _this.unmatchedCities)&&const DeepCollectionEquality().equals(other.unmatchedRegions, _this.unmatchedRegions)&&const DeepCollectionEquality().equals(other.skippedCities, _this.skippedCities)&&(identical(other.applied, _this.applied) || other.applied == _this.applied)&&(identical(other.pending, _this.pending) || other.pending == _this.pending)&&(identical(other.superseded, _this.superseded) || other.superseded == _this.superseded));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NawrisGeographyReport;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.findings),const DeepCollectionEquality().hash(_this.unmatchedCities),const DeepCollectionEquality().hash(_this.unmatchedRegions),const DeepCollectionEquality().hash(_this.skippedCities),_this.applied,_this.pending,_this.superseded);
}

@override
String toString() {
  final _this = this as NawrisGeographyReport;
  return 'NawrisGeographyReport(findings: ${_this.findings}, unmatchedCities: ${_this.unmatchedCities}, unmatchedRegions: ${_this.unmatchedRegions}, skippedCities: ${_this.skippedCities}, applied: ${_this.applied}, pending: ${_this.pending}, superseded: ${_this.superseded})';
}


}

/// @nodoc
abstract mixin class $NawrisGeographyReportCopyWith<$Res>  {
  factory $NawrisGeographyReportCopyWith(NawrisGeographyReport value, $Res Function(NawrisGeographyReport) _then) = _$NawrisGeographyReportCopyWithImpl;
@useResult
$Res call({
 List<NawrisGeographyFinding> findings,@JsonKey(name: 'unmatched_cities') List<String> unmatchedCities,@JsonKey(name: 'unmatched_regions') List<String> unmatchedRegions,@JsonKey(name: 'skipped_cities') List<String> skippedCities, int applied, int pending, int superseded
});




}
/// @nodoc
class _$NawrisGeographyReportCopyWithImpl<$Res>
    implements $NawrisGeographyReportCopyWith<$Res> {
  _$NawrisGeographyReportCopyWithImpl(this._self, this._then);

  final NawrisGeographyReport _self;
  final $Res Function(NawrisGeographyReport) _then;

/// Create a copy of NawrisGeographyReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? findings = null,Object? unmatchedCities = null,Object? unmatchedRegions = null,Object? skippedCities = null,Object? applied = null,Object? pending = null,Object? superseded = null,}) {
  return _then(NawrisGeographyReport(
findings: null == findings ? _self.findings : findings // ignore: cast_nullable_to_non_nullable
as List<NawrisGeographyFinding>,unmatchedCities: null == unmatchedCities ? _self.unmatchedCities : unmatchedCities // ignore: cast_nullable_to_non_nullable
as List<String>,unmatchedRegions: null == unmatchedRegions ? _self.unmatchedRegions : unmatchedRegions // ignore: cast_nullable_to_non_nullable
as List<String>,skippedCities: null == skippedCities ? _self.skippedCities : skippedCities // ignore: cast_nullable_to_non_nullable
as List<String>,applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as int,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,superseded: null == superseded ? _self.superseded : superseded // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [NawrisGeographyReport].
extension NawrisGeographyReportPatterns on NawrisGeographyReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NawrisGeographyReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NawrisGeographyReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NawrisGeographyReport value)  $default,){
final _that = this;
switch (_that) {
case _NawrisGeographyReport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NawrisGeographyReport value)?  $default,){
final _that = this;
switch (_that) {
case _NawrisGeographyReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<NawrisGeographyFinding> findings, @JsonKey(name: 'unmatched_cities')  List<String> unmatchedCities, @JsonKey(name: 'unmatched_regions')  List<String> unmatchedRegions, @JsonKey(name: 'skipped_cities')  List<String> skippedCities,  int applied,  int pending,  int superseded)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NawrisGeographyReport() when $default != null:
return $default(_that.findings,_that.unmatchedCities,_that.unmatchedRegions,_that.skippedCities,_that.applied,_that.pending,_that.superseded);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<NawrisGeographyFinding> findings, @JsonKey(name: 'unmatched_cities')  List<String> unmatchedCities, @JsonKey(name: 'unmatched_regions')  List<String> unmatchedRegions, @JsonKey(name: 'skipped_cities')  List<String> skippedCities,  int applied,  int pending,  int superseded)  $default,) {final _that = this;
switch (_that) {
case _NawrisGeographyReport():
return $default(_that.findings,_that.unmatchedCities,_that.unmatchedRegions,_that.skippedCities,_that.applied,_that.pending,_that.superseded);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<NawrisGeographyFinding> findings, @JsonKey(name: 'unmatched_cities')  List<String> unmatchedCities, @JsonKey(name: 'unmatched_regions')  List<String> unmatchedRegions, @JsonKey(name: 'skipped_cities')  List<String> skippedCities,  int applied,  int pending,  int superseded)?  $default,) {final _that = this;
switch (_that) {
case _NawrisGeographyReport() when $default != null:
return $default(_that.findings,_that.unmatchedCities,_that.unmatchedRegions,_that.skippedCities,_that.applied,_that.pending,_that.superseded);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NawrisGeographyReport implements NawrisGeographyReport {
  const _NawrisGeographyReport({ List<NawrisGeographyFinding> findings = const <NawrisGeographyFinding>[], @JsonKey(name: 'unmatched_cities')  List<String> unmatchedCities = const <String>[], @JsonKey(name: 'unmatched_regions')  List<String> unmatchedRegions = const <String>[], @JsonKey(name: 'skipped_cities')  List<String> skippedCities = const <String>[], this.applied = 0, this.pending = 0, this.superseded = 0}): _findings = findings,_unmatchedCities = unmatchedCities,_unmatchedRegions = unmatchedRegions,_skippedCities = skippedCities;
  factory _NawrisGeographyReport.fromJson(Map<String, dynamic> json) => _$NawrisGeographyReportFromJson(json);

 final  List<NawrisGeographyFinding> _findings;
@override@JsonKey() List<NawrisGeographyFinding> get findings {
  if (_findings is EqualUnmodifiableListView) return _findings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_findings);
}

/// Our cities that have no match on their list.
 final  List<String> _unmatchedCities;
/// Our cities that have no match on their list.
@override@JsonKey(name: 'unmatched_cities') List<String> get unmatchedCities {
  if (_unmatchedCities is EqualUnmodifiableListView) return _unmatchedCities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unmatchedCities);
}

/// Regions with no match, written "city — region".
 final  List<String> _unmatchedRegions;
/// Regions with no match, written "city — region".
@override@JsonKey(name: 'unmatched_regions') List<String> get unmatchedRegions {
  if (_unmatchedRegions is EqualUnmodifiableListView) return _unmatchedRegions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unmatchedRegions);
}

/// Cities skipped because their area list came back empty.
 final  List<String> _skippedCities;
/// Cities skipped because their area list came back empty.
@override@JsonKey(name: 'skipped_cities') List<String> get skippedCities {
  if (_skippedCities is EqualUnmodifiableListView) return _skippedCities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skippedCities);
}

@override@JsonKey() final  int applied;
@override@JsonKey() final  int pending;
/// Proposals replaced by a newer finding in this run.
@override@JsonKey() final  int superseded;

/// Create a copy of NawrisGeographyReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NawrisGeographyReportCopyWith<_NawrisGeographyReport> get copyWith => __$NawrisGeographyReportCopyWithImpl<_NawrisGeographyReport>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NawrisGeographyReportToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NawrisGeographyReport&&const DeepCollectionEquality().equals(other.findings, _findings)&&const DeepCollectionEquality().equals(other.unmatchedCities, _unmatchedCities)&&const DeepCollectionEquality().equals(other.unmatchedRegions, _unmatchedRegions)&&const DeepCollectionEquality().equals(other.skippedCities, _skippedCities)&&(identical(other.applied, applied) || other.applied == applied)&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.superseded, superseded) || other.superseded == superseded));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_findings),const DeepCollectionEquality().hash(_unmatchedCities),const DeepCollectionEquality().hash(_unmatchedRegions),const DeepCollectionEquality().hash(_skippedCities),applied,pending,superseded);
}

@override
String toString() {
    return 'NawrisGeographyReport(findings: $findings, unmatchedCities: $unmatchedCities, unmatchedRegions: $unmatchedRegions, skippedCities: $skippedCities, applied: $applied, pending: $pending, superseded: $superseded)';
}


}

/// @nodoc
abstract mixin class _$NawrisGeographyReportCopyWith<$Res> implements $NawrisGeographyReportCopyWith<$Res> {
  factory _$NawrisGeographyReportCopyWith(_NawrisGeographyReport value, $Res Function(_NawrisGeographyReport) _then) = __$NawrisGeographyReportCopyWithImpl;
@override @useResult
$Res call({
 List<NawrisGeographyFinding> findings,@JsonKey(name: 'unmatched_cities') List<String> unmatchedCities,@JsonKey(name: 'unmatched_regions') List<String> unmatchedRegions,@JsonKey(name: 'skipped_cities') List<String> skippedCities, int applied, int pending, int superseded
});




}
/// @nodoc
class __$NawrisGeographyReportCopyWithImpl<$Res>
    implements _$NawrisGeographyReportCopyWith<$Res> {
  __$NawrisGeographyReportCopyWithImpl(this._self, this._then);

  final _NawrisGeographyReport _self;
  final $Res Function(_NawrisGeographyReport) _then;

/// Create a copy of NawrisGeographyReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? findings = null,Object? unmatchedCities = null,Object? unmatchedRegions = null,Object? skippedCities = null,Object? applied = null,Object? pending = null,Object? superseded = null,}) {
  return _then(_NawrisGeographyReport(
findings: null == findings ? _self._findings : findings // ignore: cast_nullable_to_non_nullable
as List<NawrisGeographyFinding>,unmatchedCities: null == unmatchedCities ? _self._unmatchedCities : unmatchedCities // ignore: cast_nullable_to_non_nullable
as List<String>,unmatchedRegions: null == unmatchedRegions ? _self._unmatchedRegions : unmatchedRegions // ignore: cast_nullable_to_non_nullable
as List<String>,skippedCities: null == skippedCities ? _self._skippedCities : skippedCities // ignore: cast_nullable_to_non_nullable
as List<String>,applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as int,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,superseded: null == superseded ? _self.superseded : superseded // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$NawrisGeographyRun {

 int get id; String get trigger;@JsonKey(name: 'dry_run') bool get dryRun; String get status;@JsonKey(name: 'started_at') DateTime get startedAt;@JsonKey(name: 'finished_at') DateTime? get finishedAt; String? get error;/// Null in the list and while the run is still going.
 NawrisGeographyReport? get report;
/// Create a copy of NawrisGeographyRun
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NawrisGeographyRunCopyWith<NawrisGeographyRun> get copyWith => _$NawrisGeographyRunCopyWithImpl<NawrisGeographyRun>(this as NawrisGeographyRun, _$identity);

  /// Serializes this NawrisGeographyRun to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NawrisGeographyRun;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NawrisGeographyRun&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.trigger, _this.trigger) || other.trigger == _this.trigger)&&(identical(other.dryRun, _this.dryRun) || other.dryRun == _this.dryRun)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.finishedAt, _this.finishedAt) || other.finishedAt == _this.finishedAt)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.report, _this.report) || other.report == _this.report));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NawrisGeographyRun;
  return Object.hash(runtimeType,_this.id,_this.trigger,_this.dryRun,_this.status,_this.startedAt,_this.finishedAt,_this.error,_this.report);
}

@override
String toString() {
  final _this = this as NawrisGeographyRun;
  return 'NawrisGeographyRun(id: ${_this.id}, trigger: ${_this.trigger}, dryRun: ${_this.dryRun}, status: ${_this.status}, startedAt: ${_this.startedAt}, finishedAt: ${_this.finishedAt}, error: ${_this.error}, report: ${_this.report})';
}


}

/// @nodoc
abstract mixin class $NawrisGeographyRunCopyWith<$Res>  {
  factory $NawrisGeographyRunCopyWith(NawrisGeographyRun value, $Res Function(NawrisGeographyRun) _then) = _$NawrisGeographyRunCopyWithImpl;
@useResult
$Res call({
 int id, String trigger,@JsonKey(name: 'dry_run') bool dryRun, String status,@JsonKey(name: 'started_at') DateTime startedAt,@JsonKey(name: 'finished_at') DateTime? finishedAt, String? error, NawrisGeographyReport? report
});


$NawrisGeographyReportCopyWith<$Res>? get report;

}
/// @nodoc
class _$NawrisGeographyRunCopyWithImpl<$Res>
    implements $NawrisGeographyRunCopyWith<$Res> {
  _$NawrisGeographyRunCopyWithImpl(this._self, this._then);

  final NawrisGeographyRun _self;
  final $Res Function(NawrisGeographyRun) _then;

/// Create a copy of NawrisGeographyRun
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? trigger = null,Object? dryRun = null,Object? status = null,Object? startedAt = null,Object? finishedAt = freezed,Object? error = freezed,Object? report = freezed,}) {
  return _then(NawrisGeographyRun(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as String,dryRun: null == dryRun ? _self.dryRun : dryRun // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as NawrisGeographyReport?,
  ));
}
/// Create a copy of NawrisGeographyRun
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NawrisGeographyReportCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $NawrisGeographyReportCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}


/// Adds pattern-matching-related methods to [NawrisGeographyRun].
extension NawrisGeographyRunPatterns on NawrisGeographyRun {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NawrisGeographyRun value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NawrisGeographyRun() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NawrisGeographyRun value)  $default,){
final _that = this;
switch (_that) {
case _NawrisGeographyRun():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NawrisGeographyRun value)?  $default,){
final _that = this;
switch (_that) {
case _NawrisGeographyRun() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String trigger, @JsonKey(name: 'dry_run')  bool dryRun,  String status, @JsonKey(name: 'started_at')  DateTime startedAt, @JsonKey(name: 'finished_at')  DateTime? finishedAt,  String? error,  NawrisGeographyReport? report)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NawrisGeographyRun() when $default != null:
return $default(_that.id,_that.trigger,_that.dryRun,_that.status,_that.startedAt,_that.finishedAt,_that.error,_that.report);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String trigger, @JsonKey(name: 'dry_run')  bool dryRun,  String status, @JsonKey(name: 'started_at')  DateTime startedAt, @JsonKey(name: 'finished_at')  DateTime? finishedAt,  String? error,  NawrisGeographyReport? report)  $default,) {final _that = this;
switch (_that) {
case _NawrisGeographyRun():
return $default(_that.id,_that.trigger,_that.dryRun,_that.status,_that.startedAt,_that.finishedAt,_that.error,_that.report);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String trigger, @JsonKey(name: 'dry_run')  bool dryRun,  String status, @JsonKey(name: 'started_at')  DateTime startedAt, @JsonKey(name: 'finished_at')  DateTime? finishedAt,  String? error,  NawrisGeographyReport? report)?  $default,) {final _that = this;
switch (_that) {
case _NawrisGeographyRun() when $default != null:
return $default(_that.id,_that.trigger,_that.dryRun,_that.status,_that.startedAt,_that.finishedAt,_that.error,_that.report);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NawrisGeographyRun extends NawrisGeographyRun {
  const _NawrisGeographyRun({required this.id, required this.trigger, @JsonKey(name: 'dry_run') this.dryRun = false, required this.status, @JsonKey(name: 'started_at') required this.startedAt, @JsonKey(name: 'finished_at') this.finishedAt, this.error, this.report}): super._();
  factory _NawrisGeographyRun.fromJson(Map<String, dynamic> json) => _$NawrisGeographyRunFromJson(json);

@override final  int id;
@override final  String trigger;
@override@JsonKey(name: 'dry_run') final  bool dryRun;
@override final  String status;
@override@JsonKey(name: 'started_at') final  DateTime startedAt;
@override@JsonKey(name: 'finished_at') final  DateTime? finishedAt;
@override final  String? error;
/// Null in the list and while the run is still going.
@override final  NawrisGeographyReport? report;

/// Create a copy of NawrisGeographyRun
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NawrisGeographyRunCopyWith<_NawrisGeographyRun> get copyWith => __$NawrisGeographyRunCopyWithImpl<_NawrisGeographyRun>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NawrisGeographyRunToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NawrisGeographyRun&&(identical(other.id, id) || other.id == id)&&(identical(other.trigger, trigger) || other.trigger == trigger)&&(identical(other.dryRun, dryRun) || other.dryRun == dryRun)&&(identical(other.status, status) || other.status == status)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.finishedAt, finishedAt) || other.finishedAt == finishedAt)&&(identical(other.error, error) || other.error == error)&&(identical(other.report, report) || other.report == report));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,trigger,dryRun,status,startedAt,finishedAt,error,report);
}

@override
String toString() {
    return 'NawrisGeographyRun(id: $id, trigger: $trigger, dryRun: $dryRun, status: $status, startedAt: $startedAt, finishedAt: $finishedAt, error: $error, report: $report)';
}


}

/// @nodoc
abstract mixin class _$NawrisGeographyRunCopyWith<$Res> implements $NawrisGeographyRunCopyWith<$Res> {
  factory _$NawrisGeographyRunCopyWith(_NawrisGeographyRun value, $Res Function(_NawrisGeographyRun) _then) = __$NawrisGeographyRunCopyWithImpl;
@override @useResult
$Res call({
 int id, String trigger,@JsonKey(name: 'dry_run') bool dryRun, String status,@JsonKey(name: 'started_at') DateTime startedAt,@JsonKey(name: 'finished_at') DateTime? finishedAt, String? error, NawrisGeographyReport? report
});


@override $NawrisGeographyReportCopyWith<$Res>? get report;

}
/// @nodoc
class __$NawrisGeographyRunCopyWithImpl<$Res>
    implements _$NawrisGeographyRunCopyWith<$Res> {
  __$NawrisGeographyRunCopyWithImpl(this._self, this._then);

  final _NawrisGeographyRun _self;
  final $Res Function(_NawrisGeographyRun) _then;

/// Create a copy of NawrisGeographyRun
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? trigger = null,Object? dryRun = null,Object? status = null,Object? startedAt = null,Object? finishedAt = freezed,Object? error = freezed,Object? report = freezed,}) {
  return _then(_NawrisGeographyRun(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as String,dryRun: null == dryRun ? _self.dryRun : dryRun // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as NawrisGeographyReport?,
  ));
}

/// Create a copy of NawrisGeographyRun
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NawrisGeographyReportCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $NawrisGeographyReportCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}


/// @nodoc
mixin _$NawrisGeographyChange {

 int get id; String get kind;@JsonKey(name: 'kind_label') String get kindLabel; String get status; NamedRef? get city; NamedRef? get region;@JsonKey(name: 'old_name') String? get oldName;@JsonKey(name: 'new_name') String? get newName;@JsonKey(name: 'affected_orders') int get affectedOrders;@JsonKey(name: 'detected_at') DateTime get detectedAt;@JsonKey(name: 'decided_by') NamedRef? get decidedBy;@JsonKey(name: 'decided_at') DateTime? get decidedAt;
/// Create a copy of NawrisGeographyChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NawrisGeographyChangeCopyWith<NawrisGeographyChange> get copyWith => _$NawrisGeographyChangeCopyWithImpl<NawrisGeographyChange>(this as NawrisGeographyChange, _$identity);

  /// Serializes this NawrisGeographyChange to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NawrisGeographyChange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NawrisGeographyChange&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.kindLabel, _this.kindLabel) || other.kindLabel == _this.kindLabel)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.region, _this.region) || other.region == _this.region)&&(identical(other.oldName, _this.oldName) || other.oldName == _this.oldName)&&(identical(other.newName, _this.newName) || other.newName == _this.newName)&&(identical(other.affectedOrders, _this.affectedOrders) || other.affectedOrders == _this.affectedOrders)&&(identical(other.detectedAt, _this.detectedAt) || other.detectedAt == _this.detectedAt)&&(identical(other.decidedBy, _this.decidedBy) || other.decidedBy == _this.decidedBy)&&(identical(other.decidedAt, _this.decidedAt) || other.decidedAt == _this.decidedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NawrisGeographyChange;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.kindLabel,_this.status,_this.city,_this.region,_this.oldName,_this.newName,_this.affectedOrders,_this.detectedAt,_this.decidedBy,_this.decidedAt);
}

@override
String toString() {
  final _this = this as NawrisGeographyChange;
  return 'NawrisGeographyChange(id: ${_this.id}, kind: ${_this.kind}, kindLabel: ${_this.kindLabel}, status: ${_this.status}, city: ${_this.city}, region: ${_this.region}, oldName: ${_this.oldName}, newName: ${_this.newName}, affectedOrders: ${_this.affectedOrders}, detectedAt: ${_this.detectedAt}, decidedBy: ${_this.decidedBy}, decidedAt: ${_this.decidedAt})';
}


}

/// @nodoc
abstract mixin class $NawrisGeographyChangeCopyWith<$Res>  {
  factory $NawrisGeographyChangeCopyWith(NawrisGeographyChange value, $Res Function(NawrisGeographyChange) _then) = _$NawrisGeographyChangeCopyWithImpl;
@useResult
$Res call({
 int id, String kind,@JsonKey(name: 'kind_label') String kindLabel, String status, NamedRef? city, NamedRef? region,@JsonKey(name: 'old_name') String? oldName,@JsonKey(name: 'new_name') String? newName,@JsonKey(name: 'affected_orders') int affectedOrders,@JsonKey(name: 'detected_at') DateTime detectedAt,@JsonKey(name: 'decided_by') NamedRef? decidedBy,@JsonKey(name: 'decided_at') DateTime? decidedAt
});


$NamedRefCopyWith<$Res>? get city;$NamedRefCopyWith<$Res>? get region;$NamedRefCopyWith<$Res>? get decidedBy;

}
/// @nodoc
class _$NawrisGeographyChangeCopyWithImpl<$Res>
    implements $NawrisGeographyChangeCopyWith<$Res> {
  _$NawrisGeographyChangeCopyWithImpl(this._self, this._then);

  final NawrisGeographyChange _self;
  final $Res Function(NawrisGeographyChange) _then;

/// Create a copy of NawrisGeographyChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? kindLabel = null,Object? status = null,Object? city = freezed,Object? region = freezed,Object? oldName = freezed,Object? newName = freezed,Object? affectedOrders = null,Object? detectedAt = null,Object? decidedBy = freezed,Object? decidedAt = freezed,}) {
  return _then(NawrisGeographyChange(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,kindLabel: null == kindLabel ? _self.kindLabel : kindLabel // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as NamedRef?,region: freezed == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as NamedRef?,oldName: freezed == oldName ? _self.oldName : oldName // ignore: cast_nullable_to_non_nullable
as String?,newName: freezed == newName ? _self.newName : newName // ignore: cast_nullable_to_non_nullable
as String?,affectedOrders: null == affectedOrders ? _self.affectedOrders : affectedOrders // ignore: cast_nullable_to_non_nullable
as int,detectedAt: null == detectedAt ? _self.detectedAt : detectedAt // ignore: cast_nullable_to_non_nullable
as DateTime,decidedBy: freezed == decidedBy ? _self.decidedBy : decidedBy // ignore: cast_nullable_to_non_nullable
as NamedRef?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of NawrisGeographyChange
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get city {
    if (_self.city == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.city!, (value) {
    return _then(_self.copyWith(city: value));
  });
}/// Create a copy of NawrisGeographyChange
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get region {
    if (_self.region == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.region!, (value) {
    return _then(_self.copyWith(region: value));
  });
}/// Create a copy of NawrisGeographyChange
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get decidedBy {
    if (_self.decidedBy == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.decidedBy!, (value) {
    return _then(_self.copyWith(decidedBy: value));
  });
}
}


/// Adds pattern-matching-related methods to [NawrisGeographyChange].
extension NawrisGeographyChangePatterns on NawrisGeographyChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NawrisGeographyChange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NawrisGeographyChange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NawrisGeographyChange value)  $default,){
final _that = this;
switch (_that) {
case _NawrisGeographyChange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NawrisGeographyChange value)?  $default,){
final _that = this;
switch (_that) {
case _NawrisGeographyChange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String kind, @JsonKey(name: 'kind_label')  String kindLabel,  String status,  NamedRef? city,  NamedRef? region, @JsonKey(name: 'old_name')  String? oldName, @JsonKey(name: 'new_name')  String? newName, @JsonKey(name: 'affected_orders')  int affectedOrders, @JsonKey(name: 'detected_at')  DateTime detectedAt, @JsonKey(name: 'decided_by')  NamedRef? decidedBy, @JsonKey(name: 'decided_at')  DateTime? decidedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NawrisGeographyChange() when $default != null:
return $default(_that.id,_that.kind,_that.kindLabel,_that.status,_that.city,_that.region,_that.oldName,_that.newName,_that.affectedOrders,_that.detectedAt,_that.decidedBy,_that.decidedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String kind, @JsonKey(name: 'kind_label')  String kindLabel,  String status,  NamedRef? city,  NamedRef? region, @JsonKey(name: 'old_name')  String? oldName, @JsonKey(name: 'new_name')  String? newName, @JsonKey(name: 'affected_orders')  int affectedOrders, @JsonKey(name: 'detected_at')  DateTime detectedAt, @JsonKey(name: 'decided_by')  NamedRef? decidedBy, @JsonKey(name: 'decided_at')  DateTime? decidedAt)  $default,) {final _that = this;
switch (_that) {
case _NawrisGeographyChange():
return $default(_that.id,_that.kind,_that.kindLabel,_that.status,_that.city,_that.region,_that.oldName,_that.newName,_that.affectedOrders,_that.detectedAt,_that.decidedBy,_that.decidedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String kind, @JsonKey(name: 'kind_label')  String kindLabel,  String status,  NamedRef? city,  NamedRef? region, @JsonKey(name: 'old_name')  String? oldName, @JsonKey(name: 'new_name')  String? newName, @JsonKey(name: 'affected_orders')  int affectedOrders, @JsonKey(name: 'detected_at')  DateTime detectedAt, @JsonKey(name: 'decided_by')  NamedRef? decidedBy, @JsonKey(name: 'decided_at')  DateTime? decidedAt)?  $default,) {final _that = this;
switch (_that) {
case _NawrisGeographyChange() when $default != null:
return $default(_that.id,_that.kind,_that.kindLabel,_that.status,_that.city,_that.region,_that.oldName,_that.newName,_that.affectedOrders,_that.detectedAt,_that.decidedBy,_that.decidedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NawrisGeographyChange implements NawrisGeographyChange {
  const _NawrisGeographyChange({required this.id, required this.kind, @JsonKey(name: 'kind_label') required this.kindLabel, required this.status, this.city, this.region, @JsonKey(name: 'old_name') this.oldName, @JsonKey(name: 'new_name') this.newName, @JsonKey(name: 'affected_orders') this.affectedOrders = 0, @JsonKey(name: 'detected_at') required this.detectedAt, @JsonKey(name: 'decided_by') this.decidedBy, @JsonKey(name: 'decided_at') this.decidedAt});
  factory _NawrisGeographyChange.fromJson(Map<String, dynamic> json) => _$NawrisGeographyChangeFromJson(json);

@override final  int id;
@override final  String kind;
@override@JsonKey(name: 'kind_label') final  String kindLabel;
@override final  String status;
@override final  NamedRef? city;
@override final  NamedRef? region;
@override@JsonKey(name: 'old_name') final  String? oldName;
@override@JsonKey(name: 'new_name') final  String? newName;
@override@JsonKey(name: 'affected_orders') final  int affectedOrders;
@override@JsonKey(name: 'detected_at') final  DateTime detectedAt;
@override@JsonKey(name: 'decided_by') final  NamedRef? decidedBy;
@override@JsonKey(name: 'decided_at') final  DateTime? decidedAt;

/// Create a copy of NawrisGeographyChange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NawrisGeographyChangeCopyWith<_NawrisGeographyChange> get copyWith => __$NawrisGeographyChangeCopyWithImpl<_NawrisGeographyChange>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NawrisGeographyChangeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NawrisGeographyChange&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.kindLabel, kindLabel) || other.kindLabel == kindLabel)&&(identical(other.status, status) || other.status == status)&&(identical(other.city, city) || other.city == city)&&(identical(other.region, region) || other.region == region)&&(identical(other.oldName, oldName) || other.oldName == oldName)&&(identical(other.newName, newName) || other.newName == newName)&&(identical(other.affectedOrders, affectedOrders) || other.affectedOrders == affectedOrders)&&(identical(other.detectedAt, detectedAt) || other.detectedAt == detectedAt)&&(identical(other.decidedBy, decidedBy) || other.decidedBy == decidedBy)&&(identical(other.decidedAt, decidedAt) || other.decidedAt == decidedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,kindLabel,status,city,region,oldName,newName,affectedOrders,detectedAt,decidedBy,decidedAt);
}

@override
String toString() {
    return 'NawrisGeographyChange(id: $id, kind: $kind, kindLabel: $kindLabel, status: $status, city: $city, region: $region, oldName: $oldName, newName: $newName, affectedOrders: $affectedOrders, detectedAt: $detectedAt, decidedBy: $decidedBy, decidedAt: $decidedAt)';
}


}

/// @nodoc
abstract mixin class _$NawrisGeographyChangeCopyWith<$Res> implements $NawrisGeographyChangeCopyWith<$Res> {
  factory _$NawrisGeographyChangeCopyWith(_NawrisGeographyChange value, $Res Function(_NawrisGeographyChange) _then) = __$NawrisGeographyChangeCopyWithImpl;
@override @useResult
$Res call({
 int id, String kind,@JsonKey(name: 'kind_label') String kindLabel, String status, NamedRef? city, NamedRef? region,@JsonKey(name: 'old_name') String? oldName,@JsonKey(name: 'new_name') String? newName,@JsonKey(name: 'affected_orders') int affectedOrders,@JsonKey(name: 'detected_at') DateTime detectedAt,@JsonKey(name: 'decided_by') NamedRef? decidedBy,@JsonKey(name: 'decided_at') DateTime? decidedAt
});


@override $NamedRefCopyWith<$Res>? get city;@override $NamedRefCopyWith<$Res>? get region;@override $NamedRefCopyWith<$Res>? get decidedBy;

}
/// @nodoc
class __$NawrisGeographyChangeCopyWithImpl<$Res>
    implements _$NawrisGeographyChangeCopyWith<$Res> {
  __$NawrisGeographyChangeCopyWithImpl(this._self, this._then);

  final _NawrisGeographyChange _self;
  final $Res Function(_NawrisGeographyChange) _then;

/// Create a copy of NawrisGeographyChange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? kindLabel = null,Object? status = null,Object? city = freezed,Object? region = freezed,Object? oldName = freezed,Object? newName = freezed,Object? affectedOrders = null,Object? detectedAt = null,Object? decidedBy = freezed,Object? decidedAt = freezed,}) {
  return _then(_NawrisGeographyChange(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,kindLabel: null == kindLabel ? _self.kindLabel : kindLabel // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as NamedRef?,region: freezed == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as NamedRef?,oldName: freezed == oldName ? _self.oldName : oldName // ignore: cast_nullable_to_non_nullable
as String?,newName: freezed == newName ? _self.newName : newName // ignore: cast_nullable_to_non_nullable
as String?,affectedOrders: null == affectedOrders ? _self.affectedOrders : affectedOrders // ignore: cast_nullable_to_non_nullable
as int,detectedAt: null == detectedAt ? _self.detectedAt : detectedAt // ignore: cast_nullable_to_non_nullable
as DateTime,decidedBy: freezed == decidedBy ? _self.decidedBy : decidedBy // ignore: cast_nullable_to_non_nullable
as NamedRef?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of NawrisGeographyChange
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get city {
    if (_self.city == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.city!, (value) {
    return _then(_self.copyWith(city: value));
  });
}/// Create a copy of NawrisGeographyChange
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get region {
    if (_self.region == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.region!, (value) {
    return _then(_self.copyWith(region: value));
  });
}/// Create a copy of NawrisGeographyChange
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get decidedBy {
    if (_self.decidedBy == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.decidedBy!, (value) {
    return _then(_self.copyWith(decidedBy: value));
  });
}
}

// dart format on
