// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'print_schedule_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PrintScheduleState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrintScheduleState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrintScheduleState()';
}


}

/// @nodoc
class $PrintScheduleStateCopyWith<$Res>  {
$PrintScheduleStateCopyWith(PrintScheduleState _, $Res Function(PrintScheduleState) __);
}


/// Adds pattern-matching-related methods to [PrintScheduleState].
extension PrintScheduleStatePatterns on PrintScheduleState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PrintScheduleLoading value)?  loading,TResult Function( PrintScheduleFailure value)?  failure,TResult Function( PrintScheduleEmpty value)?  empty,TResult Function( PrintScheduleLoaded value)?  loaded,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PrintScheduleLoading() when loading != null:
return loading(_that);case PrintScheduleFailure() when failure != null:
return failure(_that);case PrintScheduleEmpty() when empty != null:
return empty(_that);case PrintScheduleLoaded() when loaded != null:
return loaded(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PrintScheduleLoading value)  loading,required TResult Function( PrintScheduleFailure value)  failure,required TResult Function( PrintScheduleEmpty value)  empty,required TResult Function( PrintScheduleLoaded value)  loaded,}){
final _that = this;
switch (_that) {
case PrintScheduleLoading():
return loading(_that);case PrintScheduleFailure():
return failure(_that);case PrintScheduleEmpty():
return empty(_that);case PrintScheduleLoaded():
return loaded(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PrintScheduleLoading value)?  loading,TResult? Function( PrintScheduleFailure value)?  failure,TResult? Function( PrintScheduleEmpty value)?  empty,TResult? Function( PrintScheduleLoaded value)?  loaded,}){
final _that = this;
switch (_that) {
case PrintScheduleLoading() when loading != null:
return loading(_that);case PrintScheduleFailure() when failure != null:
return failure(_that);case PrintScheduleEmpty() when empty != null:
return empty(_that);case PrintScheduleLoaded() when loaded != null:
return loaded(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( Failure failure)?  failure,TResult Function()?  empty,TResult Function( PrintSchedule schedule,  Set<int> unfolded,  PrintScheduleTab tab,  bool managing,  bool saving)?  loaded,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PrintScheduleLoading() when loading != null:
return loading();case PrintScheduleFailure() when failure != null:
return failure(_that.failure);case PrintScheduleEmpty() when empty != null:
return empty();case PrintScheduleLoaded() when loaded != null:
return loaded(_that.schedule,_that.unfolded,_that.tab,_that.managing,_that.saving);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( Failure failure)  failure,required TResult Function()  empty,required TResult Function( PrintSchedule schedule,  Set<int> unfolded,  PrintScheduleTab tab,  bool managing,  bool saving)  loaded,}) {final _that = this;
switch (_that) {
case PrintScheduleLoading():
return loading();case PrintScheduleFailure():
return failure(_that.failure);case PrintScheduleEmpty():
return empty();case PrintScheduleLoaded():
return loaded(_that.schedule,_that.unfolded,_that.tab,_that.managing,_that.saving);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( Failure failure)?  failure,TResult? Function()?  empty,TResult? Function( PrintSchedule schedule,  Set<int> unfolded,  PrintScheduleTab tab,  bool managing,  bool saving)?  loaded,}) {final _that = this;
switch (_that) {
case PrintScheduleLoading() when loading != null:
return loading();case PrintScheduleFailure() when failure != null:
return failure(_that.failure);case PrintScheduleEmpty() when empty != null:
return empty();case PrintScheduleLoaded() when loaded != null:
return loaded(_that.schedule,_that.unfolded,_that.tab,_that.managing,_that.saving);case _:
  return null;

}
}

}

/// @nodoc


class PrintScheduleLoading implements PrintScheduleState {
  const PrintScheduleLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrintScheduleLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrintScheduleState.loading()';
}


}




/// @nodoc


class PrintScheduleFailure implements PrintScheduleState {
  const PrintScheduleFailure(this.failure);
  

 final  Failure failure;

/// Create a copy of PrintScheduleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrintScheduleFailureCopyWith<PrintScheduleFailure> get copyWith => _$PrintScheduleFailureCopyWithImpl<PrintScheduleFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrintScheduleFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'PrintScheduleState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PrintScheduleFailureCopyWith<$Res> implements $PrintScheduleStateCopyWith<$Res> {
  factory $PrintScheduleFailureCopyWith(PrintScheduleFailure value, $Res Function(PrintScheduleFailure) _then) = _$PrintScheduleFailureCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$PrintScheduleFailureCopyWithImpl<$Res>
    implements $PrintScheduleFailureCopyWith<$Res> {
  _$PrintScheduleFailureCopyWithImpl(this._self, this._then);

  final PrintScheduleFailure _self;
  final $Res Function(PrintScheduleFailure) _then;

/// Create a copy of PrintScheduleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(PrintScheduleFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of PrintScheduleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

/// @nodoc


class PrintScheduleEmpty implements PrintScheduleState {
  const PrintScheduleEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrintScheduleEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrintScheduleState.empty()';
}


}




/// @nodoc


class PrintScheduleLoaded implements PrintScheduleState {
  const PrintScheduleLoaded({required this.schedule,  Set<int> unfolded = const <int>{}, this.tab = PrintScheduleTab.inProgress, this.managing = false, this.saving = false}): _unfolded = unfolded;
  

 final  PrintSchedule schedule;
 final  Set<int> _unfolded;
@JsonKey() Set<int> get unfolded {
  if (_unfolded is EqualUnmodifiableSetView) return _unfolded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_unfolded);
}

@JsonKey() final  PrintScheduleTab tab;
@JsonKey() final  bool managing;
@JsonKey() final  bool saving;

/// Create a copy of PrintScheduleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrintScheduleLoadedCopyWith<PrintScheduleLoaded> get copyWith => _$PrintScheduleLoadedCopyWithImpl<PrintScheduleLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrintScheduleLoaded&&(identical(other.schedule, schedule) || other.schedule == schedule)&&const DeepCollectionEquality().equals(other.unfolded, _unfolded)&&(identical(other.tab, tab) || other.tab == tab)&&(identical(other.managing, managing) || other.managing == managing)&&(identical(other.saving, saving) || other.saving == saving));
}


@override
int get hashCode {
    return Object.hash(runtimeType,schedule,const DeepCollectionEquality().hash(_unfolded),tab,managing,saving);
}

@override
String toString() {
    return 'PrintScheduleState.loaded(schedule: $schedule, unfolded: $unfolded, tab: $tab, managing: $managing, saving: $saving)';
}


}

/// @nodoc
abstract mixin class $PrintScheduleLoadedCopyWith<$Res> implements $PrintScheduleStateCopyWith<$Res> {
  factory $PrintScheduleLoadedCopyWith(PrintScheduleLoaded value, $Res Function(PrintScheduleLoaded) _then) = _$PrintScheduleLoadedCopyWithImpl;
@useResult
$Res call({
 PrintSchedule schedule, Set<int> unfolded, PrintScheduleTab tab, bool managing, bool saving
});


$PrintScheduleCopyWith<$Res> get schedule;

}
/// @nodoc
class _$PrintScheduleLoadedCopyWithImpl<$Res>
    implements $PrintScheduleLoadedCopyWith<$Res> {
  _$PrintScheduleLoadedCopyWithImpl(this._self, this._then);

  final PrintScheduleLoaded _self;
  final $Res Function(PrintScheduleLoaded) _then;

/// Create a copy of PrintScheduleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? schedule = null,Object? unfolded = null,Object? tab = null,Object? managing = null,Object? saving = null,}) {
  return _then(PrintScheduleLoaded(
schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as PrintSchedule,unfolded: null == unfolded ? _self._unfolded : unfolded // ignore: cast_nullable_to_non_nullable
as Set<int>,tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as PrintScheduleTab,managing: null == managing ? _self.managing : managing // ignore: cast_nullable_to_non_nullable
as bool,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PrintScheduleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PrintScheduleCopyWith<$Res> get schedule {
  
  return $PrintScheduleCopyWith<$Res>(_self.schedule, (value) {
    return _then(_self.copyWith(schedule: value));
  });
}
}

// dart format on
