// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'instant_prices.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InstantPriceBoard {

 List<InstantPriceProduct> get products;/// The branch whose stock «متوفر» was read from — null when the employee has none.
 NamedRef? get branch; NamedRef? get warehouse;
/// Create a copy of InstantPriceBoard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstantPriceBoardCopyWith<InstantPriceBoard> get copyWith => _$InstantPriceBoardCopyWithImpl<InstantPriceBoard>(this as InstantPriceBoard, _$identity);

  /// Serializes this InstantPriceBoard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InstantPriceBoard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPriceBoard&&const DeepCollectionEquality().equals(other.products, _this.products)&&(identical(other.branch, _this.branch) || other.branch == _this.branch)&&(identical(other.warehouse, _this.warehouse) || other.warehouse == _this.warehouse));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InstantPriceBoard;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.products),_this.branch,_this.warehouse);
}

@override
String toString() {
  final _this = this as InstantPriceBoard;
  return 'InstantPriceBoard(products: ${_this.products}, branch: ${_this.branch}, warehouse: ${_this.warehouse})';
}


}

/// @nodoc
abstract mixin class $InstantPriceBoardCopyWith<$Res>  {
  factory $InstantPriceBoardCopyWith(InstantPriceBoard value, $Res Function(InstantPriceBoard) _then) = _$InstantPriceBoardCopyWithImpl;
@useResult
$Res call({
 List<InstantPriceProduct> products, NamedRef? branch, NamedRef? warehouse
});


$NamedRefCopyWith<$Res>? get branch;$NamedRefCopyWith<$Res>? get warehouse;

}
/// @nodoc
class _$InstantPriceBoardCopyWithImpl<$Res>
    implements $InstantPriceBoardCopyWith<$Res> {
  _$InstantPriceBoardCopyWithImpl(this._self, this._then);

  final InstantPriceBoard _self;
  final $Res Function(InstantPriceBoard) _then;

/// Create a copy of InstantPriceBoard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? products = null,Object? branch = freezed,Object? warehouse = freezed,}) {
  return _then(InstantPriceBoard(
products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<InstantPriceProduct>,branch: freezed == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as NamedRef?,warehouse: freezed == warehouse ? _self.warehouse : warehouse // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}
/// Create a copy of InstantPriceBoard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get branch {
    if (_self.branch == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.branch!, (value) {
    return _then(_self.copyWith(branch: value));
  });
}/// Create a copy of InstantPriceBoard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get warehouse {
    if (_self.warehouse == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.warehouse!, (value) {
    return _then(_self.copyWith(warehouse: value));
  });
}
}


/// Adds pattern-matching-related methods to [InstantPriceBoard].
extension InstantPriceBoardPatterns on InstantPriceBoard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InstantPriceBoard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InstantPriceBoard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InstantPriceBoard value)  $default,){
final _that = this;
switch (_that) {
case _InstantPriceBoard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InstantPriceBoard value)?  $default,){
final _that = this;
switch (_that) {
case _InstantPriceBoard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<InstantPriceProduct> products,  NamedRef? branch,  NamedRef? warehouse)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InstantPriceBoard() when $default != null:
return $default(_that.products,_that.branch,_that.warehouse);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<InstantPriceProduct> products,  NamedRef? branch,  NamedRef? warehouse)  $default,) {final _that = this;
switch (_that) {
case _InstantPriceBoard():
return $default(_that.products,_that.branch,_that.warehouse);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<InstantPriceProduct> products,  NamedRef? branch,  NamedRef? warehouse)?  $default,) {final _that = this;
switch (_that) {
case _InstantPriceBoard() when $default != null:
return $default(_that.products,_that.branch,_that.warehouse);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InstantPriceBoard extends InstantPriceBoard {
  const _InstantPriceBoard({ List<InstantPriceProduct> products = const <InstantPriceProduct>[], this.branch, this.warehouse}): _products = products,super._();
  factory _InstantPriceBoard.fromJson(Map<String, dynamic> json) => _$InstantPriceBoardFromJson(json);

 final  List<InstantPriceProduct> _products;
@override@JsonKey() List<InstantPriceProduct> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

/// The branch whose stock «متوفر» was read from — null when the employee has none.
@override final  NamedRef? branch;
@override final  NamedRef? warehouse;

/// Create a copy of InstantPriceBoard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InstantPriceBoardCopyWith<_InstantPriceBoard> get copyWith => __$InstantPriceBoardCopyWithImpl<_InstantPriceBoard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InstantPriceBoardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InstantPriceBoard&&const DeepCollectionEquality().equals(other.products, _products)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.warehouse, warehouse) || other.warehouse == warehouse));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_products),branch,warehouse);
}

@override
String toString() {
    return 'InstantPriceBoard(products: $products, branch: $branch, warehouse: $warehouse)';
}


}

/// @nodoc
abstract mixin class _$InstantPriceBoardCopyWith<$Res> implements $InstantPriceBoardCopyWith<$Res> {
  factory _$InstantPriceBoardCopyWith(_InstantPriceBoard value, $Res Function(_InstantPriceBoard) _then) = __$InstantPriceBoardCopyWithImpl;
@override @useResult
$Res call({
 List<InstantPriceProduct> products, NamedRef? branch, NamedRef? warehouse
});


@override $NamedRefCopyWith<$Res>? get branch;@override $NamedRefCopyWith<$Res>? get warehouse;

}
/// @nodoc
class __$InstantPriceBoardCopyWithImpl<$Res>
    implements _$InstantPriceBoardCopyWith<$Res> {
  __$InstantPriceBoardCopyWithImpl(this._self, this._then);

  final _InstantPriceBoard _self;
  final $Res Function(_InstantPriceBoard) _then;

/// Create a copy of InstantPriceBoard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? products = null,Object? branch = freezed,Object? warehouse = freezed,}) {
  return _then(_InstantPriceBoard(
products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<InstantPriceProduct>,branch: freezed == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as NamedRef?,warehouse: freezed == warehouse ? _self.warehouse : warehouse // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}

/// Create a copy of InstantPriceBoard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get branch {
    if (_self.branch == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.branch!, (value) {
    return _then(_self.copyWith(branch: value));
  });
}/// Create a copy of InstantPriceBoard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get warehouse {
    if (_self.warehouse == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.warehouse!, (value) {
    return _then(_self.copyWith(warehouse: value));
  });
}
}


/// @nodoc
mixin _$NamedRef {

 int get id; String? get name;
/// Create a copy of NamedRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NamedRefCopyWith<NamedRef> get copyWith => _$NamedRefCopyWithImpl<NamedRef>(this as NamedRef, _$identity);

  /// Serializes this NamedRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NamedRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NamedRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NamedRef;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as NamedRef;
  return 'NamedRef(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $NamedRefCopyWith<$Res>  {
  factory $NamedRefCopyWith(NamedRef value, $Res Function(NamedRef) _then) = _$NamedRefCopyWithImpl;
@useResult
$Res call({
 int id, String? name
});




}
/// @nodoc
class _$NamedRefCopyWithImpl<$Res>
    implements $NamedRefCopyWith<$Res> {
  _$NamedRefCopyWithImpl(this._self, this._then);

  final NamedRef _self;
  final $Res Function(NamedRef) _then;

/// Create a copy of NamedRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = freezed,}) {
  return _then(NamedRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [NamedRef].
extension NamedRefPatterns on NamedRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NamedRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NamedRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NamedRef value)  $default,){
final _that = this;
switch (_that) {
case _NamedRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NamedRef value)?  $default,){
final _that = this;
switch (_that) {
case _NamedRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String? name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NamedRef() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String? name)  $default,) {final _that = this;
switch (_that) {
case _NamedRef():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String? name)?  $default,) {final _that = this;
switch (_that) {
case _NamedRef() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NamedRef implements NamedRef {
  const _NamedRef({required this.id, this.name});
  factory _NamedRef.fromJson(Map<String, dynamic> json) => _$NamedRefFromJson(json);

@override final  int id;
@override final  String? name;

/// Create a copy of NamedRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NamedRefCopyWith<_NamedRef> get copyWith => __$NamedRefCopyWithImpl<_NamedRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NamedRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NamedRef&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'NamedRef(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$NamedRefCopyWith<$Res> implements $NamedRefCopyWith<$Res> {
  factory _$NamedRefCopyWith(_NamedRef value, $Res Function(_NamedRef) _then) = __$NamedRefCopyWithImpl;
@override @useResult
$Res call({
 int id, String? name
});




}
/// @nodoc
class __$NamedRefCopyWithImpl<$Res>
    implements _$NamedRefCopyWith<$Res> {
  __$NamedRefCopyWithImpl(this._self, this._then);

  final _NamedRef _self;
  final $Res Function(_NamedRef) _then;

/// Create a copy of NamedRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = freezed,}) {
  return _then(_NamedRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PriceRange {

 String get min; String get max;
/// Create a copy of PriceRange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PriceRangeCopyWith<PriceRange> get copyWith => _$PriceRangeCopyWithImpl<PriceRange>(this as PriceRange, _$identity);

  /// Serializes this PriceRange to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PriceRange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PriceRange&&(identical(other.min, _this.min) || other.min == _this.min)&&(identical(other.max, _this.max) || other.max == _this.max));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PriceRange;
  return Object.hash(runtimeType,_this.min,_this.max);
}

@override
String toString() {
  final _this = this as PriceRange;
  return 'PriceRange(min: ${_this.min}, max: ${_this.max})';
}


}

/// @nodoc
abstract mixin class $PriceRangeCopyWith<$Res>  {
  factory $PriceRangeCopyWith(PriceRange value, $Res Function(PriceRange) _then) = _$PriceRangeCopyWithImpl;
@useResult
$Res call({
 String min, String max
});




}
/// @nodoc
class _$PriceRangeCopyWithImpl<$Res>
    implements $PriceRangeCopyWith<$Res> {
  _$PriceRangeCopyWithImpl(this._self, this._then);

  final PriceRange _self;
  final $Res Function(PriceRange) _then;

/// Create a copy of PriceRange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? min = null,Object? max = null,}) {
  return _then(PriceRange(
min: null == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as String,max: null == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PriceRange].
extension PriceRangePatterns on PriceRange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PriceRange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PriceRange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PriceRange value)  $default,){
final _that = this;
switch (_that) {
case _PriceRange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PriceRange value)?  $default,){
final _that = this;
switch (_that) {
case _PriceRange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String min,  String max)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PriceRange() when $default != null:
return $default(_that.min,_that.max);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String min,  String max)  $default,) {final _that = this;
switch (_that) {
case _PriceRange():
return $default(_that.min,_that.max);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String min,  String max)?  $default,) {final _that = this;
switch (_that) {
case _PriceRange() when $default != null:
return $default(_that.min,_that.max);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PriceRange extends PriceRange {
  const _PriceRange({required this.min, required this.max}): super._();
  factory _PriceRange.fromJson(Map<String, dynamic> json) => _$PriceRangeFromJson(json);

@override final  String min;
@override final  String max;

/// Create a copy of PriceRange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PriceRangeCopyWith<_PriceRange> get copyWith => __$PriceRangeCopyWithImpl<_PriceRange>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PriceRangeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PriceRange&&(identical(other.min, min) || other.min == min)&&(identical(other.max, max) || other.max == max));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,min,max);
}

@override
String toString() {
    return 'PriceRange(min: $min, max: $max)';
}


}

/// @nodoc
abstract mixin class _$PriceRangeCopyWith<$Res> implements $PriceRangeCopyWith<$Res> {
  factory _$PriceRangeCopyWith(_PriceRange value, $Res Function(_PriceRange) _then) = __$PriceRangeCopyWithImpl;
@override @useResult
$Res call({
 String min, String max
});




}
/// @nodoc
class __$PriceRangeCopyWithImpl<$Res>
    implements _$PriceRangeCopyWith<$Res> {
  __$PriceRangeCopyWithImpl(this._self, this._then);

  final _PriceRange _self;
  final $Res Function(_PriceRange) _then;

/// Create a copy of PriceRange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? min = null,Object? max = null,}) {
  return _then(_PriceRange(
min: null == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as String,max: null == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$InstantPriceProduct {

 int get id; String get name;/// `kilogram` or `piece`.
 String get unit;/// «سعر الكيلو» / «سعر القطعة» — printed under the price.
@JsonKey(name: 'unit_label') String get unitLabel;/// Sent back with «تم الاطلاع على السعر الجديد».
@JsonKey(name: 'revision_id') int get revisionId;/// «صنف جديد».
@JsonKey(name: 'is_new') bool get isNew; PriceRange get price;/// The prices this employee last saw, struck through — only when one changed.
 PriceRange? get previous;/// The yellow line above the card: «تم تحديث السعر» and its kin.
 String? get alert;@JsonKey(name: 'needs_acknowledgement') bool get needsAcknowledgement; List<InstantPriceSize> get sizes;
/// Create a copy of InstantPriceProduct
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstantPriceProductCopyWith<InstantPriceProduct> get copyWith => _$InstantPriceProductCopyWithImpl<InstantPriceProduct>(this as InstantPriceProduct, _$identity);

  /// Serializes this InstantPriceProduct to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InstantPriceProduct;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPriceProduct&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.unitLabel, _this.unitLabel) || other.unitLabel == _this.unitLabel)&&(identical(other.revisionId, _this.revisionId) || other.revisionId == _this.revisionId)&&(identical(other.isNew, _this.isNew) || other.isNew == _this.isNew)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.previous, _this.previous) || other.previous == _this.previous)&&(identical(other.alert, _this.alert) || other.alert == _this.alert)&&(identical(other.needsAcknowledgement, _this.needsAcknowledgement) || other.needsAcknowledgement == _this.needsAcknowledgement)&&const DeepCollectionEquality().equals(other.sizes, _this.sizes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InstantPriceProduct;
  return Object.hash(runtimeType,_this.id,_this.name,_this.unit,_this.unitLabel,_this.revisionId,_this.isNew,_this.price,_this.previous,_this.alert,_this.needsAcknowledgement,const DeepCollectionEquality().hash(_this.sizes));
}

@override
String toString() {
  final _this = this as InstantPriceProduct;
  return 'InstantPriceProduct(id: ${_this.id}, name: ${_this.name}, unit: ${_this.unit}, unitLabel: ${_this.unitLabel}, revisionId: ${_this.revisionId}, isNew: ${_this.isNew}, price: ${_this.price}, previous: ${_this.previous}, alert: ${_this.alert}, needsAcknowledgement: ${_this.needsAcknowledgement}, sizes: ${_this.sizes})';
}


}

/// @nodoc
abstract mixin class $InstantPriceProductCopyWith<$Res>  {
  factory $InstantPriceProductCopyWith(InstantPriceProduct value, $Res Function(InstantPriceProduct) _then) = _$InstantPriceProductCopyWithImpl;
@useResult
$Res call({
 int id, String name, String unit,@JsonKey(name: 'unit_label') String unitLabel,@JsonKey(name: 'revision_id') int revisionId,@JsonKey(name: 'is_new') bool isNew, PriceRange price, PriceRange? previous, String? alert,@JsonKey(name: 'needs_acknowledgement') bool needsAcknowledgement, List<InstantPriceSize> sizes
});


$PriceRangeCopyWith<$Res> get price;$PriceRangeCopyWith<$Res>? get previous;

}
/// @nodoc
class _$InstantPriceProductCopyWithImpl<$Res>
    implements $InstantPriceProductCopyWith<$Res> {
  _$InstantPriceProductCopyWithImpl(this._self, this._then);

  final InstantPriceProduct _self;
  final $Res Function(InstantPriceProduct) _then;

/// Create a copy of InstantPriceProduct
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? unit = null,Object? unitLabel = null,Object? revisionId = null,Object? isNew = null,Object? price = null,Object? previous = freezed,Object? alert = freezed,Object? needsAcknowledgement = null,Object? sizes = null,}) {
  return _then(InstantPriceProduct(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,unitLabel: null == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String,revisionId: null == revisionId ? _self.revisionId : revisionId // ignore: cast_nullable_to_non_nullable
as int,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PriceRange,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as PriceRange?,alert: freezed == alert ? _self.alert : alert // ignore: cast_nullable_to_non_nullable
as String?,needsAcknowledgement: null == needsAcknowledgement ? _self.needsAcknowledgement : needsAcknowledgement // ignore: cast_nullable_to_non_nullable
as bool,sizes: null == sizes ? _self.sizes : sizes // ignore: cast_nullable_to_non_nullable
as List<InstantPriceSize>,
  ));
}
/// Create a copy of InstantPriceProduct
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceRangeCopyWith<$Res> get price {
  
  return $PriceRangeCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of InstantPriceProduct
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceRangeCopyWith<$Res>? get previous {
    if (_self.previous == null) {
    return null;
  }

  return $PriceRangeCopyWith<$Res>(_self.previous!, (value) {
    return _then(_self.copyWith(previous: value));
  });
}
}


/// Adds pattern-matching-related methods to [InstantPriceProduct].
extension InstantPriceProductPatterns on InstantPriceProduct {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InstantPriceProduct value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InstantPriceProduct() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InstantPriceProduct value)  $default,){
final _that = this;
switch (_that) {
case _InstantPriceProduct():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InstantPriceProduct value)?  $default,){
final _that = this;
switch (_that) {
case _InstantPriceProduct() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String unit, @JsonKey(name: 'unit_label')  String unitLabel, @JsonKey(name: 'revision_id')  int revisionId, @JsonKey(name: 'is_new')  bool isNew,  PriceRange price,  PriceRange? previous,  String? alert, @JsonKey(name: 'needs_acknowledgement')  bool needsAcknowledgement,  List<InstantPriceSize> sizes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InstantPriceProduct() when $default != null:
return $default(_that.id,_that.name,_that.unit,_that.unitLabel,_that.revisionId,_that.isNew,_that.price,_that.previous,_that.alert,_that.needsAcknowledgement,_that.sizes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String unit, @JsonKey(name: 'unit_label')  String unitLabel, @JsonKey(name: 'revision_id')  int revisionId, @JsonKey(name: 'is_new')  bool isNew,  PriceRange price,  PriceRange? previous,  String? alert, @JsonKey(name: 'needs_acknowledgement')  bool needsAcknowledgement,  List<InstantPriceSize> sizes)  $default,) {final _that = this;
switch (_that) {
case _InstantPriceProduct():
return $default(_that.id,_that.name,_that.unit,_that.unitLabel,_that.revisionId,_that.isNew,_that.price,_that.previous,_that.alert,_that.needsAcknowledgement,_that.sizes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String unit, @JsonKey(name: 'unit_label')  String unitLabel, @JsonKey(name: 'revision_id')  int revisionId, @JsonKey(name: 'is_new')  bool isNew,  PriceRange price,  PriceRange? previous,  String? alert, @JsonKey(name: 'needs_acknowledgement')  bool needsAcknowledgement,  List<InstantPriceSize> sizes)?  $default,) {final _that = this;
switch (_that) {
case _InstantPriceProduct() when $default != null:
return $default(_that.id,_that.name,_that.unit,_that.unitLabel,_that.revisionId,_that.isNew,_that.price,_that.previous,_that.alert,_that.needsAcknowledgement,_that.sizes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InstantPriceProduct extends InstantPriceProduct {
  const _InstantPriceProduct({required this.id, required this.name, required this.unit, @JsonKey(name: 'unit_label') required this.unitLabel, @JsonKey(name: 'revision_id') required this.revisionId, @JsonKey(name: 'is_new') this.isNew = false, required this.price, this.previous, this.alert, @JsonKey(name: 'needs_acknowledgement') this.needsAcknowledgement = false,  List<InstantPriceSize> sizes = const <InstantPriceSize>[]}): _sizes = sizes,super._();
  factory _InstantPriceProduct.fromJson(Map<String, dynamic> json) => _$InstantPriceProductFromJson(json);

@override final  int id;
@override final  String name;
/// `kilogram` or `piece`.
@override final  String unit;
/// «سعر الكيلو» / «سعر القطعة» — printed under the price.
@override@JsonKey(name: 'unit_label') final  String unitLabel;
/// Sent back with «تم الاطلاع على السعر الجديد».
@override@JsonKey(name: 'revision_id') final  int revisionId;
/// «صنف جديد».
@override@JsonKey(name: 'is_new') final  bool isNew;
@override final  PriceRange price;
/// The prices this employee last saw, struck through — only when one changed.
@override final  PriceRange? previous;
/// The yellow line above the card: «تم تحديث السعر» and its kin.
@override final  String? alert;
@override@JsonKey(name: 'needs_acknowledgement') final  bool needsAcknowledgement;
 final  List<InstantPriceSize> _sizes;
@override@JsonKey() List<InstantPriceSize> get sizes {
  if (_sizes is EqualUnmodifiableListView) return _sizes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sizes);
}


/// Create a copy of InstantPriceProduct
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InstantPriceProductCopyWith<_InstantPriceProduct> get copyWith => __$InstantPriceProductCopyWithImpl<_InstantPriceProduct>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InstantPriceProductToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InstantPriceProduct&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitLabel, unitLabel) || other.unitLabel == unitLabel)&&(identical(other.revisionId, revisionId) || other.revisionId == revisionId)&&(identical(other.isNew, isNew) || other.isNew == isNew)&&(identical(other.price, price) || other.price == price)&&(identical(other.previous, previous) || other.previous == previous)&&(identical(other.alert, alert) || other.alert == alert)&&(identical(other.needsAcknowledgement, needsAcknowledgement) || other.needsAcknowledgement == needsAcknowledgement)&&const DeepCollectionEquality().equals(other.sizes, _sizes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,unit,unitLabel,revisionId,isNew,price,previous,alert,needsAcknowledgement,const DeepCollectionEquality().hash(_sizes));
}

@override
String toString() {
    return 'InstantPriceProduct(id: $id, name: $name, unit: $unit, unitLabel: $unitLabel, revisionId: $revisionId, isNew: $isNew, price: $price, previous: $previous, alert: $alert, needsAcknowledgement: $needsAcknowledgement, sizes: $sizes)';
}


}

/// @nodoc
abstract mixin class _$InstantPriceProductCopyWith<$Res> implements $InstantPriceProductCopyWith<$Res> {
  factory _$InstantPriceProductCopyWith(_InstantPriceProduct value, $Res Function(_InstantPriceProduct) _then) = __$InstantPriceProductCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String unit,@JsonKey(name: 'unit_label') String unitLabel,@JsonKey(name: 'revision_id') int revisionId,@JsonKey(name: 'is_new') bool isNew, PriceRange price, PriceRange? previous, String? alert,@JsonKey(name: 'needs_acknowledgement') bool needsAcknowledgement, List<InstantPriceSize> sizes
});


@override $PriceRangeCopyWith<$Res> get price;@override $PriceRangeCopyWith<$Res>? get previous;

}
/// @nodoc
class __$InstantPriceProductCopyWithImpl<$Res>
    implements _$InstantPriceProductCopyWith<$Res> {
  __$InstantPriceProductCopyWithImpl(this._self, this._then);

  final _InstantPriceProduct _self;
  final $Res Function(_InstantPriceProduct) _then;

/// Create a copy of InstantPriceProduct
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? unit = null,Object? unitLabel = null,Object? revisionId = null,Object? isNew = null,Object? price = null,Object? previous = freezed,Object? alert = freezed,Object? needsAcknowledgement = null,Object? sizes = null,}) {
  return _then(_InstantPriceProduct(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,unitLabel: null == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String,revisionId: null == revisionId ? _self.revisionId : revisionId // ignore: cast_nullable_to_non_nullable
as int,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PriceRange,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as PriceRange?,alert: freezed == alert ? _self.alert : alert // ignore: cast_nullable_to_non_nullable
as String?,needsAcknowledgement: null == needsAcknowledgement ? _self.needsAcknowledgement : needsAcknowledgement // ignore: cast_nullable_to_non_nullable
as bool,sizes: null == sizes ? _self._sizes : sizes // ignore: cast_nullable_to_non_nullable
as List<InstantPriceSize>,
  ));
}

/// Create a copy of InstantPriceProduct
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceRangeCopyWith<$Res> get price {
  
  return $PriceRangeCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of InstantPriceProduct
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceRangeCopyWith<$Res>? get previous {
    if (_self.previous == null) {
    return null;
  }

  return $PriceRangeCopyWith<$Res>(_self.previous!, (value) {
    return _then(_self.copyWith(previous: value));
  });
}
}


/// @nodoc
mixin _$InstantPriceSize {

 int get id; String get label;@JsonKey(name: 'width_cm') int? get widthCm;@JsonKey(name: 'height_cm') int? get heightCm;/// The first quantity tier's price.
 String get price;/// More than one tier: the price is written «يبدأ من».
 bool get tiered;/// The price this employee last saw, when it differs.
@JsonKey(name: 'previous_price') String? get previousPrice;/// «مقاس جديد».
@JsonKey(name: 'is_new') bool get isNew;/// What the branch's warehouse holds — null when there is no branch to ask.
@JsonKey(name: 'available_quantity') String? get availableQuantity;@JsonKey(name: 'is_available') bool? get isAvailable;
/// Create a copy of InstantPriceSize
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstantPriceSizeCopyWith<InstantPriceSize> get copyWith => _$InstantPriceSizeCopyWithImpl<InstantPriceSize>(this as InstantPriceSize, _$identity);

  /// Serializes this InstantPriceSize to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InstantPriceSize;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPriceSize&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.widthCm, _this.widthCm) || other.widthCm == _this.widthCm)&&(identical(other.heightCm, _this.heightCm) || other.heightCm == _this.heightCm)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.tiered, _this.tiered) || other.tiered == _this.tiered)&&(identical(other.previousPrice, _this.previousPrice) || other.previousPrice == _this.previousPrice)&&(identical(other.isNew, _this.isNew) || other.isNew == _this.isNew)&&(identical(other.availableQuantity, _this.availableQuantity) || other.availableQuantity == _this.availableQuantity)&&(identical(other.isAvailable, _this.isAvailable) || other.isAvailable == _this.isAvailable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InstantPriceSize;
  return Object.hash(runtimeType,_this.id,_this.label,_this.widthCm,_this.heightCm,_this.price,_this.tiered,_this.previousPrice,_this.isNew,_this.availableQuantity,_this.isAvailable);
}

@override
String toString() {
  final _this = this as InstantPriceSize;
  return 'InstantPriceSize(id: ${_this.id}, label: ${_this.label}, widthCm: ${_this.widthCm}, heightCm: ${_this.heightCm}, price: ${_this.price}, tiered: ${_this.tiered}, previousPrice: ${_this.previousPrice}, isNew: ${_this.isNew}, availableQuantity: ${_this.availableQuantity}, isAvailable: ${_this.isAvailable})';
}


}

/// @nodoc
abstract mixin class $InstantPriceSizeCopyWith<$Res>  {
  factory $InstantPriceSizeCopyWith(InstantPriceSize value, $Res Function(InstantPriceSize) _then) = _$InstantPriceSizeCopyWithImpl;
@useResult
$Res call({
 int id, String label,@JsonKey(name: 'width_cm') int? widthCm,@JsonKey(name: 'height_cm') int? heightCm, String price, bool tiered,@JsonKey(name: 'previous_price') String? previousPrice,@JsonKey(name: 'is_new') bool isNew,@JsonKey(name: 'available_quantity') String? availableQuantity,@JsonKey(name: 'is_available') bool? isAvailable
});




}
/// @nodoc
class _$InstantPriceSizeCopyWithImpl<$Res>
    implements $InstantPriceSizeCopyWith<$Res> {
  _$InstantPriceSizeCopyWithImpl(this._self, this._then);

  final InstantPriceSize _self;
  final $Res Function(InstantPriceSize) _then;

/// Create a copy of InstantPriceSize
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,Object? widthCm = freezed,Object? heightCm = freezed,Object? price = null,Object? tiered = null,Object? previousPrice = freezed,Object? isNew = null,Object? availableQuantity = freezed,Object? isAvailable = freezed,}) {
  return _then(InstantPriceSize(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,widthCm: freezed == widthCm ? _self.widthCm : widthCm // ignore: cast_nullable_to_non_nullable
as int?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as int?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,tiered: null == tiered ? _self.tiered : tiered // ignore: cast_nullable_to_non_nullable
as bool,previousPrice: freezed == previousPrice ? _self.previousPrice : previousPrice // ignore: cast_nullable_to_non_nullable
as String?,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,availableQuantity: freezed == availableQuantity ? _self.availableQuantity : availableQuantity // ignore: cast_nullable_to_non_nullable
as String?,isAvailable: freezed == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [InstantPriceSize].
extension InstantPriceSizePatterns on InstantPriceSize {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InstantPriceSize value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InstantPriceSize() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InstantPriceSize value)  $default,){
final _that = this;
switch (_that) {
case _InstantPriceSize():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InstantPriceSize value)?  $default,){
final _that = this;
switch (_that) {
case _InstantPriceSize() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String label, @JsonKey(name: 'width_cm')  int? widthCm, @JsonKey(name: 'height_cm')  int? heightCm,  String price,  bool tiered, @JsonKey(name: 'previous_price')  String? previousPrice, @JsonKey(name: 'is_new')  bool isNew, @JsonKey(name: 'available_quantity')  String? availableQuantity, @JsonKey(name: 'is_available')  bool? isAvailable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InstantPriceSize() when $default != null:
return $default(_that.id,_that.label,_that.widthCm,_that.heightCm,_that.price,_that.tiered,_that.previousPrice,_that.isNew,_that.availableQuantity,_that.isAvailable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String label, @JsonKey(name: 'width_cm')  int? widthCm, @JsonKey(name: 'height_cm')  int? heightCm,  String price,  bool tiered, @JsonKey(name: 'previous_price')  String? previousPrice, @JsonKey(name: 'is_new')  bool isNew, @JsonKey(name: 'available_quantity')  String? availableQuantity, @JsonKey(name: 'is_available')  bool? isAvailable)  $default,) {final _that = this;
switch (_that) {
case _InstantPriceSize():
return $default(_that.id,_that.label,_that.widthCm,_that.heightCm,_that.price,_that.tiered,_that.previousPrice,_that.isNew,_that.availableQuantity,_that.isAvailable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String label, @JsonKey(name: 'width_cm')  int? widthCm, @JsonKey(name: 'height_cm')  int? heightCm,  String price,  bool tiered, @JsonKey(name: 'previous_price')  String? previousPrice, @JsonKey(name: 'is_new')  bool isNew, @JsonKey(name: 'available_quantity')  String? availableQuantity, @JsonKey(name: 'is_available')  bool? isAvailable)?  $default,) {final _that = this;
switch (_that) {
case _InstantPriceSize() when $default != null:
return $default(_that.id,_that.label,_that.widthCm,_that.heightCm,_that.price,_that.tiered,_that.previousPrice,_that.isNew,_that.availableQuantity,_that.isAvailable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InstantPriceSize extends InstantPriceSize {
  const _InstantPriceSize({required this.id, required this.label, @JsonKey(name: 'width_cm') this.widthCm, @JsonKey(name: 'height_cm') this.heightCm, required this.price, this.tiered = false, @JsonKey(name: 'previous_price') this.previousPrice, @JsonKey(name: 'is_new') this.isNew = false, @JsonKey(name: 'available_quantity') this.availableQuantity, @JsonKey(name: 'is_available') this.isAvailable}): super._();
  factory _InstantPriceSize.fromJson(Map<String, dynamic> json) => _$InstantPriceSizeFromJson(json);

@override final  int id;
@override final  String label;
@override@JsonKey(name: 'width_cm') final  int? widthCm;
@override@JsonKey(name: 'height_cm') final  int? heightCm;
/// The first quantity tier's price.
@override final  String price;
/// More than one tier: the price is written «يبدأ من».
@override@JsonKey() final  bool tiered;
/// The price this employee last saw, when it differs.
@override@JsonKey(name: 'previous_price') final  String? previousPrice;
/// «مقاس جديد».
@override@JsonKey(name: 'is_new') final  bool isNew;
/// What the branch's warehouse holds — null when there is no branch to ask.
@override@JsonKey(name: 'available_quantity') final  String? availableQuantity;
@override@JsonKey(name: 'is_available') final  bool? isAvailable;

/// Create a copy of InstantPriceSize
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InstantPriceSizeCopyWith<_InstantPriceSize> get copyWith => __$InstantPriceSizeCopyWithImpl<_InstantPriceSize>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InstantPriceSizeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InstantPriceSize&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.widthCm, widthCm) || other.widthCm == widthCm)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.price, price) || other.price == price)&&(identical(other.tiered, tiered) || other.tiered == tiered)&&(identical(other.previousPrice, previousPrice) || other.previousPrice == previousPrice)&&(identical(other.isNew, isNew) || other.isNew == isNew)&&(identical(other.availableQuantity, availableQuantity) || other.availableQuantity == availableQuantity)&&(identical(other.isAvailable, isAvailable) || other.isAvailable == isAvailable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,label,widthCm,heightCm,price,tiered,previousPrice,isNew,availableQuantity,isAvailable);
}

@override
String toString() {
    return 'InstantPriceSize(id: $id, label: $label, widthCm: $widthCm, heightCm: $heightCm, price: $price, tiered: $tiered, previousPrice: $previousPrice, isNew: $isNew, availableQuantity: $availableQuantity, isAvailable: $isAvailable)';
}


}

/// @nodoc
abstract mixin class _$InstantPriceSizeCopyWith<$Res> implements $InstantPriceSizeCopyWith<$Res> {
  factory _$InstantPriceSizeCopyWith(_InstantPriceSize value, $Res Function(_InstantPriceSize) _then) = __$InstantPriceSizeCopyWithImpl;
@override @useResult
$Res call({
 int id, String label,@JsonKey(name: 'width_cm') int? widthCm,@JsonKey(name: 'height_cm') int? heightCm, String price, bool tiered,@JsonKey(name: 'previous_price') String? previousPrice,@JsonKey(name: 'is_new') bool isNew,@JsonKey(name: 'available_quantity') String? availableQuantity,@JsonKey(name: 'is_available') bool? isAvailable
});




}
/// @nodoc
class __$InstantPriceSizeCopyWithImpl<$Res>
    implements _$InstantPriceSizeCopyWith<$Res> {
  __$InstantPriceSizeCopyWithImpl(this._self, this._then);

  final _InstantPriceSize _self;
  final $Res Function(_InstantPriceSize) _then;

/// Create a copy of InstantPriceSize
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,Object? widthCm = freezed,Object? heightCm = freezed,Object? price = null,Object? tiered = null,Object? previousPrice = freezed,Object? isNew = null,Object? availableQuantity = freezed,Object? isAvailable = freezed,}) {
  return _then(_InstantPriceSize(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,widthCm: freezed == widthCm ? _self.widthCm : widthCm // ignore: cast_nullable_to_non_nullable
as int?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as int?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,tiered: null == tiered ? _self.tiered : tiered // ignore: cast_nullable_to_non_nullable
as bool,previousPrice: freezed == previousPrice ? _self.previousPrice : previousPrice // ignore: cast_nullable_to_non_nullable
as String?,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,availableQuantity: freezed == availableQuantity ? _self.availableQuantity : availableQuantity // ignore: cast_nullable_to_non_nullable
as String?,isAvailable: freezed == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$InstantPriceAcknowledgement {

@JsonKey(name: 'product_id') int get productId;@JsonKey(name: 'revision_id') int get revisionId;@JsonKey(name: 'acknowledged_at') String? get acknowledgedAt;
/// Create a copy of InstantPriceAcknowledgement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstantPriceAcknowledgementCopyWith<InstantPriceAcknowledgement> get copyWith => _$InstantPriceAcknowledgementCopyWithImpl<InstantPriceAcknowledgement>(this as InstantPriceAcknowledgement, _$identity);

  /// Serializes this InstantPriceAcknowledgement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InstantPriceAcknowledgement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPriceAcknowledgement&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.revisionId, _this.revisionId) || other.revisionId == _this.revisionId)&&(identical(other.acknowledgedAt, _this.acknowledgedAt) || other.acknowledgedAt == _this.acknowledgedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InstantPriceAcknowledgement;
  return Object.hash(runtimeType,_this.productId,_this.revisionId,_this.acknowledgedAt);
}

@override
String toString() {
  final _this = this as InstantPriceAcknowledgement;
  return 'InstantPriceAcknowledgement(productId: ${_this.productId}, revisionId: ${_this.revisionId}, acknowledgedAt: ${_this.acknowledgedAt})';
}


}

/// @nodoc
abstract mixin class $InstantPriceAcknowledgementCopyWith<$Res>  {
  factory $InstantPriceAcknowledgementCopyWith(InstantPriceAcknowledgement value, $Res Function(InstantPriceAcknowledgement) _then) = _$InstantPriceAcknowledgementCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'product_id') int productId,@JsonKey(name: 'revision_id') int revisionId,@JsonKey(name: 'acknowledged_at') String? acknowledgedAt
});




}
/// @nodoc
class _$InstantPriceAcknowledgementCopyWithImpl<$Res>
    implements $InstantPriceAcknowledgementCopyWith<$Res> {
  _$InstantPriceAcknowledgementCopyWithImpl(this._self, this._then);

  final InstantPriceAcknowledgement _self;
  final $Res Function(InstantPriceAcknowledgement) _then;

/// Create a copy of InstantPriceAcknowledgement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? revisionId = null,Object? acknowledgedAt = freezed,}) {
  return _then(InstantPriceAcknowledgement(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int,revisionId: null == revisionId ? _self.revisionId : revisionId // ignore: cast_nullable_to_non_nullable
as int,acknowledgedAt: freezed == acknowledgedAt ? _self.acknowledgedAt : acknowledgedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [InstantPriceAcknowledgement].
extension InstantPriceAcknowledgementPatterns on InstantPriceAcknowledgement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InstantPriceAcknowledgement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InstantPriceAcknowledgement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InstantPriceAcknowledgement value)  $default,){
final _that = this;
switch (_that) {
case _InstantPriceAcknowledgement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InstantPriceAcknowledgement value)?  $default,){
final _that = this;
switch (_that) {
case _InstantPriceAcknowledgement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  int productId, @JsonKey(name: 'revision_id')  int revisionId, @JsonKey(name: 'acknowledged_at')  String? acknowledgedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InstantPriceAcknowledgement() when $default != null:
return $default(_that.productId,_that.revisionId,_that.acknowledgedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  int productId, @JsonKey(name: 'revision_id')  int revisionId, @JsonKey(name: 'acknowledged_at')  String? acknowledgedAt)  $default,) {final _that = this;
switch (_that) {
case _InstantPriceAcknowledgement():
return $default(_that.productId,_that.revisionId,_that.acknowledgedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'product_id')  int productId, @JsonKey(name: 'revision_id')  int revisionId, @JsonKey(name: 'acknowledged_at')  String? acknowledgedAt)?  $default,) {final _that = this;
switch (_that) {
case _InstantPriceAcknowledgement() when $default != null:
return $default(_that.productId,_that.revisionId,_that.acknowledgedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InstantPriceAcknowledgement implements InstantPriceAcknowledgement {
  const _InstantPriceAcknowledgement({@JsonKey(name: 'product_id') required this.productId, @JsonKey(name: 'revision_id') required this.revisionId, @JsonKey(name: 'acknowledged_at') this.acknowledgedAt});
  factory _InstantPriceAcknowledgement.fromJson(Map<String, dynamic> json) => _$InstantPriceAcknowledgementFromJson(json);

@override@JsonKey(name: 'product_id') final  int productId;
@override@JsonKey(name: 'revision_id') final  int revisionId;
@override@JsonKey(name: 'acknowledged_at') final  String? acknowledgedAt;

/// Create a copy of InstantPriceAcknowledgement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InstantPriceAcknowledgementCopyWith<_InstantPriceAcknowledgement> get copyWith => __$InstantPriceAcknowledgementCopyWithImpl<_InstantPriceAcknowledgement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InstantPriceAcknowledgementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InstantPriceAcknowledgement&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.revisionId, revisionId) || other.revisionId == revisionId)&&(identical(other.acknowledgedAt, acknowledgedAt) || other.acknowledgedAt == acknowledgedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,productId,revisionId,acknowledgedAt);
}

@override
String toString() {
    return 'InstantPriceAcknowledgement(productId: $productId, revisionId: $revisionId, acknowledgedAt: $acknowledgedAt)';
}


}

/// @nodoc
abstract mixin class _$InstantPriceAcknowledgementCopyWith<$Res> implements $InstantPriceAcknowledgementCopyWith<$Res> {
  factory _$InstantPriceAcknowledgementCopyWith(_InstantPriceAcknowledgement value, $Res Function(_InstantPriceAcknowledgement) _then) = __$InstantPriceAcknowledgementCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'product_id') int productId,@JsonKey(name: 'revision_id') int revisionId,@JsonKey(name: 'acknowledged_at') String? acknowledgedAt
});




}
/// @nodoc
class __$InstantPriceAcknowledgementCopyWithImpl<$Res>
    implements _$InstantPriceAcknowledgementCopyWith<$Res> {
  __$InstantPriceAcknowledgementCopyWithImpl(this._self, this._then);

  final _InstantPriceAcknowledgement _self;
  final $Res Function(_InstantPriceAcknowledgement) _then;

/// Create a copy of InstantPriceAcknowledgement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? revisionId = null,Object? acknowledgedAt = freezed,}) {
  return _then(_InstantPriceAcknowledgement(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int,revisionId: null == revisionId ? _self.revisionId : revisionId // ignore: cast_nullable_to_non_nullable
as int,acknowledgedAt: freezed == acknowledgedAt ? _self.acknowledgedAt : acknowledgedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$InstantPriceReadership {

/// Null when the product has never been on instant sale.
 InstantPriceChangeInfo? get revision; ReadershipCounts get counts; List<InstantPriceReader> get employees;
/// Create a copy of InstantPriceReadership
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstantPriceReadershipCopyWith<InstantPriceReadership> get copyWith => _$InstantPriceReadershipCopyWithImpl<InstantPriceReadership>(this as InstantPriceReadership, _$identity);

  /// Serializes this InstantPriceReadership to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InstantPriceReadership;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPriceReadership&&(identical(other.revision, _this.revision) || other.revision == _this.revision)&&(identical(other.counts, _this.counts) || other.counts == _this.counts)&&const DeepCollectionEquality().equals(other.employees, _this.employees));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InstantPriceReadership;
  return Object.hash(runtimeType,_this.revision,_this.counts,const DeepCollectionEquality().hash(_this.employees));
}

@override
String toString() {
  final _this = this as InstantPriceReadership;
  return 'InstantPriceReadership(revision: ${_this.revision}, counts: ${_this.counts}, employees: ${_this.employees})';
}


}

/// @nodoc
abstract mixin class $InstantPriceReadershipCopyWith<$Res>  {
  factory $InstantPriceReadershipCopyWith(InstantPriceReadership value, $Res Function(InstantPriceReadership) _then) = _$InstantPriceReadershipCopyWithImpl;
@useResult
$Res call({
 InstantPriceChangeInfo? revision, ReadershipCounts counts, List<InstantPriceReader> employees
});


$InstantPriceChangeInfoCopyWith<$Res>? get revision;$ReadershipCountsCopyWith<$Res> get counts;

}
/// @nodoc
class _$InstantPriceReadershipCopyWithImpl<$Res>
    implements $InstantPriceReadershipCopyWith<$Res> {
  _$InstantPriceReadershipCopyWithImpl(this._self, this._then);

  final InstantPriceReadership _self;
  final $Res Function(InstantPriceReadership) _then;

/// Create a copy of InstantPriceReadership
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? revision = freezed,Object? counts = null,Object? employees = null,}) {
  return _then(InstantPriceReadership(
revision: freezed == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as InstantPriceChangeInfo?,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as ReadershipCounts,employees: null == employees ? _self.employees : employees // ignore: cast_nullable_to_non_nullable
as List<InstantPriceReader>,
  ));
}
/// Create a copy of InstantPriceReadership
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InstantPriceChangeInfoCopyWith<$Res>? get revision {
    if (_self.revision == null) {
    return null;
  }

  return $InstantPriceChangeInfoCopyWith<$Res>(_self.revision!, (value) {
    return _then(_self.copyWith(revision: value));
  });
}/// Create a copy of InstantPriceReadership
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReadershipCountsCopyWith<$Res> get counts {
  
  return $ReadershipCountsCopyWith<$Res>(_self.counts, (value) {
    return _then(_self.copyWith(counts: value));
  });
}
}


/// Adds pattern-matching-related methods to [InstantPriceReadership].
extension InstantPriceReadershipPatterns on InstantPriceReadership {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InstantPriceReadership value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InstantPriceReadership() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InstantPriceReadership value)  $default,){
final _that = this;
switch (_that) {
case _InstantPriceReadership():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InstantPriceReadership value)?  $default,){
final _that = this;
switch (_that) {
case _InstantPriceReadership() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( InstantPriceChangeInfo? revision,  ReadershipCounts counts,  List<InstantPriceReader> employees)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InstantPriceReadership() when $default != null:
return $default(_that.revision,_that.counts,_that.employees);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( InstantPriceChangeInfo? revision,  ReadershipCounts counts,  List<InstantPriceReader> employees)  $default,) {final _that = this;
switch (_that) {
case _InstantPriceReadership():
return $default(_that.revision,_that.counts,_that.employees);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( InstantPriceChangeInfo? revision,  ReadershipCounts counts,  List<InstantPriceReader> employees)?  $default,) {final _that = this;
switch (_that) {
case _InstantPriceReadership() when $default != null:
return $default(_that.revision,_that.counts,_that.employees);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InstantPriceReadership implements InstantPriceReadership {
  const _InstantPriceReadership({this.revision, this.counts = const ReadershipCounts(),  List<InstantPriceReader> employees = const <InstantPriceReader>[]}): _employees = employees;
  factory _InstantPriceReadership.fromJson(Map<String, dynamic> json) => _$InstantPriceReadershipFromJson(json);

/// Null when the product has never been on instant sale.
@override final  InstantPriceChangeInfo? revision;
@override@JsonKey() final  ReadershipCounts counts;
 final  List<InstantPriceReader> _employees;
@override@JsonKey() List<InstantPriceReader> get employees {
  if (_employees is EqualUnmodifiableListView) return _employees;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_employees);
}


/// Create a copy of InstantPriceReadership
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InstantPriceReadershipCopyWith<_InstantPriceReadership> get copyWith => __$InstantPriceReadershipCopyWithImpl<_InstantPriceReadership>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InstantPriceReadershipToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InstantPriceReadership&&(identical(other.revision, revision) || other.revision == revision)&&(identical(other.counts, counts) || other.counts == counts)&&const DeepCollectionEquality().equals(other.employees, _employees));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,revision,counts,const DeepCollectionEquality().hash(_employees));
}

@override
String toString() {
    return 'InstantPriceReadership(revision: $revision, counts: $counts, employees: $employees)';
}


}

/// @nodoc
abstract mixin class _$InstantPriceReadershipCopyWith<$Res> implements $InstantPriceReadershipCopyWith<$Res> {
  factory _$InstantPriceReadershipCopyWith(_InstantPriceReadership value, $Res Function(_InstantPriceReadership) _then) = __$InstantPriceReadershipCopyWithImpl;
@override @useResult
$Res call({
 InstantPriceChangeInfo? revision, ReadershipCounts counts, List<InstantPriceReader> employees
});


@override $InstantPriceChangeInfoCopyWith<$Res>? get revision;@override $ReadershipCountsCopyWith<$Res> get counts;

}
/// @nodoc
class __$InstantPriceReadershipCopyWithImpl<$Res>
    implements _$InstantPriceReadershipCopyWith<$Res> {
  __$InstantPriceReadershipCopyWithImpl(this._self, this._then);

  final _InstantPriceReadership _self;
  final $Res Function(_InstantPriceReadership) _then;

/// Create a copy of InstantPriceReadership
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? revision = freezed,Object? counts = null,Object? employees = null,}) {
  return _then(_InstantPriceReadership(
revision: freezed == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as InstantPriceChangeInfo?,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as ReadershipCounts,employees: null == employees ? _self._employees : employees // ignore: cast_nullable_to_non_nullable
as List<InstantPriceReader>,
  ));
}

/// Create a copy of InstantPriceReadership
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InstantPriceChangeInfoCopyWith<$Res>? get revision {
    if (_self.revision == null) {
    return null;
  }

  return $InstantPriceChangeInfoCopyWith<$Res>(_self.revision!, (value) {
    return _then(_self.copyWith(revision: value));
  });
}/// Create a copy of InstantPriceReadership
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReadershipCountsCopyWith<$Res> get counts {
  
  return $ReadershipCountsCopyWith<$Res>(_self.counts, (value) {
    return _then(_self.copyWith(counts: value));
  });
}
}


/// @nodoc
mixin _$InstantPriceChangeInfo {

 int get id;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'changed_by') NamedRef? get changedBy; PriceRange get price; PriceRange? get previous;/// «تم تحديث السعر», «صنف جديد» … — null for the first price on record.
 String? get summary;
/// Create a copy of InstantPriceChangeInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstantPriceChangeInfoCopyWith<InstantPriceChangeInfo> get copyWith => _$InstantPriceChangeInfoCopyWithImpl<InstantPriceChangeInfo>(this as InstantPriceChangeInfo, _$identity);

  /// Serializes this InstantPriceChangeInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InstantPriceChangeInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPriceChangeInfo&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.changedBy, _this.changedBy) || other.changedBy == _this.changedBy)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.previous, _this.previous) || other.previous == _this.previous)&&(identical(other.summary, _this.summary) || other.summary == _this.summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InstantPriceChangeInfo;
  return Object.hash(runtimeType,_this.id,_this.createdAt,_this.changedBy,_this.price,_this.previous,_this.summary);
}

@override
String toString() {
  final _this = this as InstantPriceChangeInfo;
  return 'InstantPriceChangeInfo(id: ${_this.id}, createdAt: ${_this.createdAt}, changedBy: ${_this.changedBy}, price: ${_this.price}, previous: ${_this.previous}, summary: ${_this.summary})';
}


}

/// @nodoc
abstract mixin class $InstantPriceChangeInfoCopyWith<$Res>  {
  factory $InstantPriceChangeInfoCopyWith(InstantPriceChangeInfo value, $Res Function(InstantPriceChangeInfo) _then) = _$InstantPriceChangeInfoCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'changed_by') NamedRef? changedBy, PriceRange price, PriceRange? previous, String? summary
});


$NamedRefCopyWith<$Res>? get changedBy;$PriceRangeCopyWith<$Res> get price;$PriceRangeCopyWith<$Res>? get previous;

}
/// @nodoc
class _$InstantPriceChangeInfoCopyWithImpl<$Res>
    implements $InstantPriceChangeInfoCopyWith<$Res> {
  _$InstantPriceChangeInfoCopyWithImpl(this._self, this._then);

  final InstantPriceChangeInfo _self;
  final $Res Function(InstantPriceChangeInfo) _then;

/// Create a copy of InstantPriceChangeInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = freezed,Object? changedBy = freezed,Object? price = null,Object? previous = freezed,Object? summary = freezed,}) {
  return _then(InstantPriceChangeInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,changedBy: freezed == changedBy ? _self.changedBy : changedBy // ignore: cast_nullable_to_non_nullable
as NamedRef?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PriceRange,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as PriceRange?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of InstantPriceChangeInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get changedBy {
    if (_self.changedBy == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.changedBy!, (value) {
    return _then(_self.copyWith(changedBy: value));
  });
}/// Create a copy of InstantPriceChangeInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceRangeCopyWith<$Res> get price {
  
  return $PriceRangeCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of InstantPriceChangeInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceRangeCopyWith<$Res>? get previous {
    if (_self.previous == null) {
    return null;
  }

  return $PriceRangeCopyWith<$Res>(_self.previous!, (value) {
    return _then(_self.copyWith(previous: value));
  });
}
}


/// Adds pattern-matching-related methods to [InstantPriceChangeInfo].
extension InstantPriceChangeInfoPatterns on InstantPriceChangeInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InstantPriceChangeInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InstantPriceChangeInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InstantPriceChangeInfo value)  $default,){
final _that = this;
switch (_that) {
case _InstantPriceChangeInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InstantPriceChangeInfo value)?  $default,){
final _that = this;
switch (_that) {
case _InstantPriceChangeInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'changed_by')  NamedRef? changedBy,  PriceRange price,  PriceRange? previous,  String? summary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InstantPriceChangeInfo() when $default != null:
return $default(_that.id,_that.createdAt,_that.changedBy,_that.price,_that.previous,_that.summary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'changed_by')  NamedRef? changedBy,  PriceRange price,  PriceRange? previous,  String? summary)  $default,) {final _that = this;
switch (_that) {
case _InstantPriceChangeInfo():
return $default(_that.id,_that.createdAt,_that.changedBy,_that.price,_that.previous,_that.summary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'changed_by')  NamedRef? changedBy,  PriceRange price,  PriceRange? previous,  String? summary)?  $default,) {final _that = this;
switch (_that) {
case _InstantPriceChangeInfo() when $default != null:
return $default(_that.id,_that.createdAt,_that.changedBy,_that.price,_that.previous,_that.summary);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InstantPriceChangeInfo implements InstantPriceChangeInfo {
  const _InstantPriceChangeInfo({required this.id, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'changed_by') this.changedBy, required this.price, this.previous, this.summary});
  factory _InstantPriceChangeInfo.fromJson(Map<String, dynamic> json) => _$InstantPriceChangeInfoFromJson(json);

@override final  int id;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'changed_by') final  NamedRef? changedBy;
@override final  PriceRange price;
@override final  PriceRange? previous;
/// «تم تحديث السعر», «صنف جديد» … — null for the first price on record.
@override final  String? summary;

/// Create a copy of InstantPriceChangeInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InstantPriceChangeInfoCopyWith<_InstantPriceChangeInfo> get copyWith => __$InstantPriceChangeInfoCopyWithImpl<_InstantPriceChangeInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InstantPriceChangeInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InstantPriceChangeInfo&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.changedBy, changedBy) || other.changedBy == changedBy)&&(identical(other.price, price) || other.price == price)&&(identical(other.previous, previous) || other.previous == previous)&&(identical(other.summary, summary) || other.summary == summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,createdAt,changedBy,price,previous,summary);
}

@override
String toString() {
    return 'InstantPriceChangeInfo(id: $id, createdAt: $createdAt, changedBy: $changedBy, price: $price, previous: $previous, summary: $summary)';
}


}

/// @nodoc
abstract mixin class _$InstantPriceChangeInfoCopyWith<$Res> implements $InstantPriceChangeInfoCopyWith<$Res> {
  factory _$InstantPriceChangeInfoCopyWith(_InstantPriceChangeInfo value, $Res Function(_InstantPriceChangeInfo) _then) = __$InstantPriceChangeInfoCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'changed_by') NamedRef? changedBy, PriceRange price, PriceRange? previous, String? summary
});


@override $NamedRefCopyWith<$Res>? get changedBy;@override $PriceRangeCopyWith<$Res> get price;@override $PriceRangeCopyWith<$Res>? get previous;

}
/// @nodoc
class __$InstantPriceChangeInfoCopyWithImpl<$Res>
    implements _$InstantPriceChangeInfoCopyWith<$Res> {
  __$InstantPriceChangeInfoCopyWithImpl(this._self, this._then);

  final _InstantPriceChangeInfo _self;
  final $Res Function(_InstantPriceChangeInfo) _then;

/// Create a copy of InstantPriceChangeInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? createdAt = freezed,Object? changedBy = freezed,Object? price = null,Object? previous = freezed,Object? summary = freezed,}) {
  return _then(_InstantPriceChangeInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,changedBy: freezed == changedBy ? _self.changedBy : changedBy // ignore: cast_nullable_to_non_nullable
as NamedRef?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PriceRange,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as PriceRange?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of InstantPriceChangeInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get changedBy {
    if (_self.changedBy == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.changedBy!, (value) {
    return _then(_self.copyWith(changedBy: value));
  });
}/// Create a copy of InstantPriceChangeInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceRangeCopyWith<$Res> get price {
  
  return $PriceRangeCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of InstantPriceChangeInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceRangeCopyWith<$Res>? get previous {
    if (_self.previous == null) {
    return null;
  }

  return $PriceRangeCopyWith<$Res>(_self.previous!, (value) {
    return _then(_self.copyWith(previous: value));
  });
}
}


/// @nodoc
mixin _$ReadershipCounts {

 int get seen;@JsonKey(name: 'not_seen') int get notSeen;@JsonKey(name: 'not_required') int get notRequired;
/// Create a copy of ReadershipCounts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReadershipCountsCopyWith<ReadershipCounts> get copyWith => _$ReadershipCountsCopyWithImpl<ReadershipCounts>(this as ReadershipCounts, _$identity);

  /// Serializes this ReadershipCounts to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReadershipCounts;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReadershipCounts&&(identical(other.seen, _this.seen) || other.seen == _this.seen)&&(identical(other.notSeen, _this.notSeen) || other.notSeen == _this.notSeen)&&(identical(other.notRequired, _this.notRequired) || other.notRequired == _this.notRequired));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReadershipCounts;
  return Object.hash(runtimeType,_this.seen,_this.notSeen,_this.notRequired);
}

@override
String toString() {
  final _this = this as ReadershipCounts;
  return 'ReadershipCounts(seen: ${_this.seen}, notSeen: ${_this.notSeen}, notRequired: ${_this.notRequired})';
}


}

/// @nodoc
abstract mixin class $ReadershipCountsCopyWith<$Res>  {
  factory $ReadershipCountsCopyWith(ReadershipCounts value, $Res Function(ReadershipCounts) _then) = _$ReadershipCountsCopyWithImpl;
@useResult
$Res call({
 int seen,@JsonKey(name: 'not_seen') int notSeen,@JsonKey(name: 'not_required') int notRequired
});




}
/// @nodoc
class _$ReadershipCountsCopyWithImpl<$Res>
    implements $ReadershipCountsCopyWith<$Res> {
  _$ReadershipCountsCopyWithImpl(this._self, this._then);

  final ReadershipCounts _self;
  final $Res Function(ReadershipCounts) _then;

/// Create a copy of ReadershipCounts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seen = null,Object? notSeen = null,Object? notRequired = null,}) {
  return _then(ReadershipCounts(
seen: null == seen ? _self.seen : seen // ignore: cast_nullable_to_non_nullable
as int,notSeen: null == notSeen ? _self.notSeen : notSeen // ignore: cast_nullable_to_non_nullable
as int,notRequired: null == notRequired ? _self.notRequired : notRequired // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ReadershipCounts].
extension ReadershipCountsPatterns on ReadershipCounts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReadershipCounts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReadershipCounts() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReadershipCounts value)  $default,){
final _that = this;
switch (_that) {
case _ReadershipCounts():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReadershipCounts value)?  $default,){
final _that = this;
switch (_that) {
case _ReadershipCounts() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int seen, @JsonKey(name: 'not_seen')  int notSeen, @JsonKey(name: 'not_required')  int notRequired)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReadershipCounts() when $default != null:
return $default(_that.seen,_that.notSeen,_that.notRequired);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int seen, @JsonKey(name: 'not_seen')  int notSeen, @JsonKey(name: 'not_required')  int notRequired)  $default,) {final _that = this;
switch (_that) {
case _ReadershipCounts():
return $default(_that.seen,_that.notSeen,_that.notRequired);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int seen, @JsonKey(name: 'not_seen')  int notSeen, @JsonKey(name: 'not_required')  int notRequired)?  $default,) {final _that = this;
switch (_that) {
case _ReadershipCounts() when $default != null:
return $default(_that.seen,_that.notSeen,_that.notRequired);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReadershipCounts implements ReadershipCounts {
  const _ReadershipCounts({this.seen = 0, @JsonKey(name: 'not_seen') this.notSeen = 0, @JsonKey(name: 'not_required') this.notRequired = 0});
  factory _ReadershipCounts.fromJson(Map<String, dynamic> json) => _$ReadershipCountsFromJson(json);

@override@JsonKey() final  int seen;
@override@JsonKey(name: 'not_seen') final  int notSeen;
@override@JsonKey(name: 'not_required') final  int notRequired;

/// Create a copy of ReadershipCounts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReadershipCountsCopyWith<_ReadershipCounts> get copyWith => __$ReadershipCountsCopyWithImpl<_ReadershipCounts>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReadershipCountsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReadershipCounts&&(identical(other.seen, seen) || other.seen == seen)&&(identical(other.notSeen, notSeen) || other.notSeen == notSeen)&&(identical(other.notRequired, notRequired) || other.notRequired == notRequired));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,seen,notSeen,notRequired);
}

@override
String toString() {
    return 'ReadershipCounts(seen: $seen, notSeen: $notSeen, notRequired: $notRequired)';
}


}

/// @nodoc
abstract mixin class _$ReadershipCountsCopyWith<$Res> implements $ReadershipCountsCopyWith<$Res> {
  factory _$ReadershipCountsCopyWith(_ReadershipCounts value, $Res Function(_ReadershipCounts) _then) = __$ReadershipCountsCopyWithImpl;
@override @useResult
$Res call({
 int seen,@JsonKey(name: 'not_seen') int notSeen,@JsonKey(name: 'not_required') int notRequired
});




}
/// @nodoc
class __$ReadershipCountsCopyWithImpl<$Res>
    implements _$ReadershipCountsCopyWith<$Res> {
  __$ReadershipCountsCopyWithImpl(this._self, this._then);

  final _ReadershipCounts _self;
  final $Res Function(_ReadershipCounts) _then;

/// Create a copy of ReadershipCounts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seen = null,Object? notSeen = null,Object? notRequired = null,}) {
  return _then(_ReadershipCounts(
seen: null == seen ? _self.seen : seen // ignore: cast_nullable_to_non_nullable
as int,notSeen: null == notSeen ? _self.notSeen : notSeen // ignore: cast_nullable_to_non_nullable
as int,notRequired: null == notRequired ? _self.notRequired : notRequired // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$InstantPriceReader {

 int get id; String get name;/// `seen`, `not_seen` or `not_required`.
 String get status;@JsonKey(name: 'seen_at') DateTime? get seenAt;
/// Create a copy of InstantPriceReader
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstantPriceReaderCopyWith<InstantPriceReader> get copyWith => _$InstantPriceReaderCopyWithImpl<InstantPriceReader>(this as InstantPriceReader, _$identity);

  /// Serializes this InstantPriceReader to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InstantPriceReader;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPriceReader&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.seenAt, _this.seenAt) || other.seenAt == _this.seenAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InstantPriceReader;
  return Object.hash(runtimeType,_this.id,_this.name,_this.status,_this.seenAt);
}

@override
String toString() {
  final _this = this as InstantPriceReader;
  return 'InstantPriceReader(id: ${_this.id}, name: ${_this.name}, status: ${_this.status}, seenAt: ${_this.seenAt})';
}


}

/// @nodoc
abstract mixin class $InstantPriceReaderCopyWith<$Res>  {
  factory $InstantPriceReaderCopyWith(InstantPriceReader value, $Res Function(InstantPriceReader) _then) = _$InstantPriceReaderCopyWithImpl;
@useResult
$Res call({
 int id, String name, String status,@JsonKey(name: 'seen_at') DateTime? seenAt
});




}
/// @nodoc
class _$InstantPriceReaderCopyWithImpl<$Res>
    implements $InstantPriceReaderCopyWith<$Res> {
  _$InstantPriceReaderCopyWithImpl(this._self, this._then);

  final InstantPriceReader _self;
  final $Res Function(InstantPriceReader) _then;

/// Create a copy of InstantPriceReader
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? seenAt = freezed,}) {
  return _then(InstantPriceReader(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,seenAt: freezed == seenAt ? _self.seenAt : seenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [InstantPriceReader].
extension InstantPriceReaderPatterns on InstantPriceReader {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InstantPriceReader value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InstantPriceReader() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InstantPriceReader value)  $default,){
final _that = this;
switch (_that) {
case _InstantPriceReader():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InstantPriceReader value)?  $default,){
final _that = this;
switch (_that) {
case _InstantPriceReader() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String status, @JsonKey(name: 'seen_at')  DateTime? seenAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InstantPriceReader() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.seenAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String status, @JsonKey(name: 'seen_at')  DateTime? seenAt)  $default,) {final _that = this;
switch (_that) {
case _InstantPriceReader():
return $default(_that.id,_that.name,_that.status,_that.seenAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String status, @JsonKey(name: 'seen_at')  DateTime? seenAt)?  $default,) {final _that = this;
switch (_that) {
case _InstantPriceReader() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.seenAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InstantPriceReader extends InstantPriceReader {
  const _InstantPriceReader({required this.id, required this.name, required this.status, @JsonKey(name: 'seen_at') this.seenAt}): super._();
  factory _InstantPriceReader.fromJson(Map<String, dynamic> json) => _$InstantPriceReaderFromJson(json);

@override final  int id;
@override final  String name;
/// `seen`, `not_seen` or `not_required`.
@override final  String status;
@override@JsonKey(name: 'seen_at') final  DateTime? seenAt;

/// Create a copy of InstantPriceReader
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InstantPriceReaderCopyWith<_InstantPriceReader> get copyWith => __$InstantPriceReaderCopyWithImpl<_InstantPriceReader>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InstantPriceReaderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InstantPriceReader&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.seenAt, seenAt) || other.seenAt == seenAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,status,seenAt);
}

@override
String toString() {
    return 'InstantPriceReader(id: $id, name: $name, status: $status, seenAt: $seenAt)';
}


}

/// @nodoc
abstract mixin class _$InstantPriceReaderCopyWith<$Res> implements $InstantPriceReaderCopyWith<$Res> {
  factory _$InstantPriceReaderCopyWith(_InstantPriceReader value, $Res Function(_InstantPriceReader) _then) = __$InstantPriceReaderCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String status,@JsonKey(name: 'seen_at') DateTime? seenAt
});




}
/// @nodoc
class __$InstantPriceReaderCopyWithImpl<$Res>
    implements _$InstantPriceReaderCopyWith<$Res> {
  __$InstantPriceReaderCopyWithImpl(this._self, this._then);

  final _InstantPriceReader _self;
  final $Res Function(_InstantPriceReader) _then;

/// Create a copy of InstantPriceReader
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? seenAt = freezed,}) {
  return _then(_InstantPriceReader(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,seenAt: freezed == seenAt ? _self.seenAt : seenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
