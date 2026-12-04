// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nawris_geography_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NawrisGeographyState {

/// The latest run that was not a dry run, from the runs list: it carries no report.
 NawrisGeographyRun? get latestRun;/// The last dry run, with its report: what a real run would do, written nowhere.
 NawrisGeographyRun? get preview; List<NawrisGeographyChange> get pending;/// How many changes wait on the server, from the list's `meta.total`: more than [pending]
/// holds when the read stopped at its page cap. Null until a load succeeds.
 int? get pendingTotal; List<NawrisGeographyChange> get history; bool get loading; bool get syncing; String? get error;
/// Create a copy of NawrisGeographyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NawrisGeographyStateCopyWith<NawrisGeographyState> get copyWith => _$NawrisGeographyStateCopyWithImpl<NawrisGeographyState>(this as NawrisGeographyState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NawrisGeographyState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NawrisGeographyState&&(identical(other.latestRun, _this.latestRun) || other.latestRun == _this.latestRun)&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&const DeepCollectionEquality().equals(other.pending, _this.pending)&&(identical(other.pendingTotal, _this.pendingTotal) || other.pendingTotal == _this.pendingTotal)&&const DeepCollectionEquality().equals(other.history, _this.history)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.syncing, _this.syncing) || other.syncing == _this.syncing)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as NawrisGeographyState;
  return Object.hash(runtimeType,_this.latestRun,_this.preview,const DeepCollectionEquality().hash(_this.pending),_this.pendingTotal,const DeepCollectionEquality().hash(_this.history),_this.loading,_this.syncing,_this.error);
}

@override
String toString() {
  final _this = this as NawrisGeographyState;
  return 'NawrisGeographyState(latestRun: ${_this.latestRun}, preview: ${_this.preview}, pending: ${_this.pending}, pendingTotal: ${_this.pendingTotal}, history: ${_this.history}, loading: ${_this.loading}, syncing: ${_this.syncing}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $NawrisGeographyStateCopyWith<$Res>  {
  factory $NawrisGeographyStateCopyWith(NawrisGeographyState value, $Res Function(NawrisGeographyState) _then) = _$NawrisGeographyStateCopyWithImpl;
@useResult
$Res call({
 NawrisGeographyRun? latestRun, NawrisGeographyRun? preview, List<NawrisGeographyChange> pending, int? pendingTotal, List<NawrisGeographyChange> history, bool loading, bool syncing, String? error
});


$NawrisGeographyRunCopyWith<$Res>? get latestRun;$NawrisGeographyRunCopyWith<$Res>? get preview;

}
/// @nodoc
class _$NawrisGeographyStateCopyWithImpl<$Res>
    implements $NawrisGeographyStateCopyWith<$Res> {
  _$NawrisGeographyStateCopyWithImpl(this._self, this._then);

  final NawrisGeographyState _self;
  final $Res Function(NawrisGeographyState) _then;

/// Create a copy of NawrisGeographyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? latestRun = freezed,Object? preview = freezed,Object? pending = null,Object? pendingTotal = freezed,Object? history = null,Object? loading = null,Object? syncing = null,Object? error = freezed,}) {
  return _then(NawrisGeographyState(
latestRun: freezed == latestRun ? _self.latestRun : latestRun // ignore: cast_nullable_to_non_nullable
as NawrisGeographyRun?,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as NawrisGeographyRun?,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as List<NawrisGeographyChange>,pendingTotal: freezed == pendingTotal ? _self.pendingTotal : pendingTotal // ignore: cast_nullable_to_non_nullable
as int?,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<NawrisGeographyChange>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,syncing: null == syncing ? _self.syncing : syncing // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of NawrisGeographyState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NawrisGeographyRunCopyWith<$Res>? get latestRun {
    if (_self.latestRun == null) {
    return null;
  }

  return $NawrisGeographyRunCopyWith<$Res>(_self.latestRun!, (value) {
    return _then(_self.copyWith(latestRun: value));
  });
}/// Create a copy of NawrisGeographyState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NawrisGeographyRunCopyWith<$Res>? get preview {
    if (_self.preview == null) {
    return null;
  }

  return $NawrisGeographyRunCopyWith<$Res>(_self.preview!, (value) {
    return _then(_self.copyWith(preview: value));
  });
}
}


/// Adds pattern-matching-related methods to [NawrisGeographyState].
extension NawrisGeographyStatePatterns on NawrisGeographyState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NawrisGeographyState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NawrisGeographyState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NawrisGeographyState value)  $default,){
final _that = this;
switch (_that) {
case _NawrisGeographyState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NawrisGeographyState value)?  $default,){
final _that = this;
switch (_that) {
case _NawrisGeographyState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NawrisGeographyRun? latestRun,  NawrisGeographyRun? preview,  List<NawrisGeographyChange> pending,  int? pendingTotal,  List<NawrisGeographyChange> history,  bool loading,  bool syncing,  String? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NawrisGeographyState() when $default != null:
return $default(_that.latestRun,_that.preview,_that.pending,_that.pendingTotal,_that.history,_that.loading,_that.syncing,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NawrisGeographyRun? latestRun,  NawrisGeographyRun? preview,  List<NawrisGeographyChange> pending,  int? pendingTotal,  List<NawrisGeographyChange> history,  bool loading,  bool syncing,  String? error)  $default,) {final _that = this;
switch (_that) {
case _NawrisGeographyState():
return $default(_that.latestRun,_that.preview,_that.pending,_that.pendingTotal,_that.history,_that.loading,_that.syncing,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NawrisGeographyRun? latestRun,  NawrisGeographyRun? preview,  List<NawrisGeographyChange> pending,  int? pendingTotal,  List<NawrisGeographyChange> history,  bool loading,  bool syncing,  String? error)?  $default,) {final _that = this;
switch (_that) {
case _NawrisGeographyState() when $default != null:
return $default(_that.latestRun,_that.preview,_that.pending,_that.pendingTotal,_that.history,_that.loading,_that.syncing,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _NawrisGeographyState implements NawrisGeographyState {
  const _NawrisGeographyState({this.latestRun, this.preview,  List<NawrisGeographyChange> pending = const <NawrisGeographyChange>[], this.pendingTotal,  List<NawrisGeographyChange> history = const <NawrisGeographyChange>[], this.loading = false, this.syncing = false, this.error}): _pending = pending,_history = history;
  

/// The latest run that was not a dry run, from the runs list: it carries no report.
@override final  NawrisGeographyRun? latestRun;
/// The last dry run, with its report: what a real run would do, written nowhere.
@override final  NawrisGeographyRun? preview;
 final  List<NawrisGeographyChange> _pending;
@override@JsonKey() List<NawrisGeographyChange> get pending {
  if (_pending is EqualUnmodifiableListView) return _pending;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pending);
}

/// How many changes wait on the server, from the list's `meta.total`: more than [pending]
/// holds when the read stopped at its page cap. Null until a load succeeds.
@override final  int? pendingTotal;
 final  List<NawrisGeographyChange> _history;
@override@JsonKey() List<NawrisGeographyChange> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}

@override@JsonKey() final  bool loading;
@override@JsonKey() final  bool syncing;
@override final  String? error;

/// Create a copy of NawrisGeographyState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NawrisGeographyStateCopyWith<_NawrisGeographyState> get copyWith => __$NawrisGeographyStateCopyWithImpl<_NawrisGeographyState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NawrisGeographyState&&(identical(other.latestRun, latestRun) || other.latestRun == latestRun)&&(identical(other.preview, preview) || other.preview == preview)&&const DeepCollectionEquality().equals(other.pending, _pending)&&(identical(other.pendingTotal, pendingTotal) || other.pendingTotal == pendingTotal)&&const DeepCollectionEquality().equals(other.history, _history)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.syncing, syncing) || other.syncing == syncing)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,latestRun,preview,const DeepCollectionEquality().hash(_pending),pendingTotal,const DeepCollectionEquality().hash(_history),loading,syncing,error);
}

@override
String toString() {
    return 'NawrisGeographyState(latestRun: $latestRun, preview: $preview, pending: $pending, pendingTotal: $pendingTotal, history: $history, loading: $loading, syncing: $syncing, error: $error)';
}


}

/// @nodoc
abstract mixin class _$NawrisGeographyStateCopyWith<$Res> implements $NawrisGeographyStateCopyWith<$Res> {
  factory _$NawrisGeographyStateCopyWith(_NawrisGeographyState value, $Res Function(_NawrisGeographyState) _then) = __$NawrisGeographyStateCopyWithImpl;
@override @useResult
$Res call({
 NawrisGeographyRun? latestRun, NawrisGeographyRun? preview, List<NawrisGeographyChange> pending, int? pendingTotal, List<NawrisGeographyChange> history, bool loading, bool syncing, String? error
});


@override $NawrisGeographyRunCopyWith<$Res>? get latestRun;@override $NawrisGeographyRunCopyWith<$Res>? get preview;

}
/// @nodoc
class __$NawrisGeographyStateCopyWithImpl<$Res>
    implements _$NawrisGeographyStateCopyWith<$Res> {
  __$NawrisGeographyStateCopyWithImpl(this._self, this._then);

  final _NawrisGeographyState _self;
  final $Res Function(_NawrisGeographyState) _then;

/// Create a copy of NawrisGeographyState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? latestRun = freezed,Object? preview = freezed,Object? pending = null,Object? pendingTotal = freezed,Object? history = null,Object? loading = null,Object? syncing = null,Object? error = freezed,}) {
  return _then(_NawrisGeographyState(
latestRun: freezed == latestRun ? _self.latestRun : latestRun // ignore: cast_nullable_to_non_nullable
as NawrisGeographyRun?,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as NawrisGeographyRun?,pending: null == pending ? _self._pending : pending // ignore: cast_nullable_to_non_nullable
as List<NawrisGeographyChange>,pendingTotal: freezed == pendingTotal ? _self.pendingTotal : pendingTotal // ignore: cast_nullable_to_non_nullable
as int?,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<NawrisGeographyChange>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,syncing: null == syncing ? _self.syncing : syncing // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of NawrisGeographyState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NawrisGeographyRunCopyWith<$Res>? get latestRun {
    if (_self.latestRun == null) {
    return null;
  }

  return $NawrisGeographyRunCopyWith<$Res>(_self.latestRun!, (value) {
    return _then(_self.copyWith(latestRun: value));
  });
}/// Create a copy of NawrisGeographyState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NawrisGeographyRunCopyWith<$Res>? get preview {
    if (_self.preview == null) {
    return null;
  }

  return $NawrisGeographyRunCopyWith<$Res>(_self.preview!, (value) {
    return _then(_self.copyWith(preview: value));
  });
}
}

// dart format on
