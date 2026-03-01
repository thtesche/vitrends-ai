// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vital_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VitalData {

 String get id; String get type;// e.g., 'heart_rate', 'steps', 'sleep'
 double get value; String get unit; DateTime get timestamp;
/// Create a copy of VitalData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VitalDataCopyWith<VitalData> get copyWith => _$VitalDataCopyWithImpl<VitalData>(this as VitalData, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VitalData&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.value, value) || other.value == value)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp));
}


@override
int get hashCode => Object.hash(runtimeType,id,type,value,unit,timestamp);

@override
String toString() {
  return 'VitalData(id: $id, type: $type, value: $value, unit: $unit, timestamp: $timestamp)';
}


}

/// @nodoc
abstract mixin class $VitalDataCopyWith<$Res>  {
  factory $VitalDataCopyWith(VitalData value, $Res Function(VitalData) _then) = _$VitalDataCopyWithImpl;
@useResult
$Res call({
 String id, String type, double value, String unit, DateTime timestamp
});




}
/// @nodoc
class _$VitalDataCopyWithImpl<$Res>
    implements $VitalDataCopyWith<$Res> {
  _$VitalDataCopyWithImpl(this._self, this._then);

  final VitalData _self;
  final $Res Function(VitalData) _then;

/// Create a copy of VitalData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? value = null,Object? unit = null,Object? timestamp = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [VitalData].
extension VitalDataPatterns on VitalData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VitalData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VitalData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VitalData value)  $default,){
final _that = this;
switch (_that) {
case _VitalData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VitalData value)?  $default,){
final _that = this;
switch (_that) {
case _VitalData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  double value,  String unit,  DateTime timestamp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VitalData() when $default != null:
return $default(_that.id,_that.type,_that.value,_that.unit,_that.timestamp);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  double value,  String unit,  DateTime timestamp)  $default,) {final _that = this;
switch (_that) {
case _VitalData():
return $default(_that.id,_that.type,_that.value,_that.unit,_that.timestamp);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  double value,  String unit,  DateTime timestamp)?  $default,) {final _that = this;
switch (_that) {
case _VitalData() when $default != null:
return $default(_that.id,_that.type,_that.value,_that.unit,_that.timestamp);case _:
  return null;

}
}

}

/// @nodoc


class _VitalData extends VitalData {
  const _VitalData({required this.id, required this.type, required this.value, required this.unit, required this.timestamp}): super._();
  

@override final  String id;
@override final  String type;
// e.g., 'heart_rate', 'steps', 'sleep'
@override final  double value;
@override final  String unit;
@override final  DateTime timestamp;

/// Create a copy of VitalData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VitalDataCopyWith<_VitalData> get copyWith => __$VitalDataCopyWithImpl<_VitalData>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VitalData&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.value, value) || other.value == value)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp));
}


@override
int get hashCode => Object.hash(runtimeType,id,type,value,unit,timestamp);

@override
String toString() {
  return 'VitalData(id: $id, type: $type, value: $value, unit: $unit, timestamp: $timestamp)';
}


}

/// @nodoc
abstract mixin class _$VitalDataCopyWith<$Res> implements $VitalDataCopyWith<$Res> {
  factory _$VitalDataCopyWith(_VitalData value, $Res Function(_VitalData) _then) = __$VitalDataCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, double value, String unit, DateTime timestamp
});




}
/// @nodoc
class __$VitalDataCopyWithImpl<$Res>
    implements _$VitalDataCopyWith<$Res> {
  __$VitalDataCopyWithImpl(this._self, this._then);

  final _VitalData _self;
  final $Res Function(_VitalData) _then;

/// Create a copy of VitalData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? value = null,Object? unit = null,Object? timestamp = null,}) {
  return _then(_VitalData(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
