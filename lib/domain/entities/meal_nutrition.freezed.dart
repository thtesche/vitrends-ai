// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_nutrition.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealNutrition {

 String get name; int get calories; double get proteinGrams; double get fatGrams; double get carbsGrams; double get magnesiumMg;
/// Create a copy of MealNutrition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealNutritionCopyWith<MealNutrition> get copyWith => _$MealNutritionCopyWithImpl<MealNutrition>(this as MealNutrition, _$identity);

  /// Serializes this MealNutrition to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealNutrition&&(identical(other.name, name) || other.name == name)&&(identical(other.calories, calories) || other.calories == calories)&&(identical(other.proteinGrams, proteinGrams) || other.proteinGrams == proteinGrams)&&(identical(other.fatGrams, fatGrams) || other.fatGrams == fatGrams)&&(identical(other.carbsGrams, carbsGrams) || other.carbsGrams == carbsGrams)&&(identical(other.magnesiumMg, magnesiumMg) || other.magnesiumMg == magnesiumMg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,calories,proteinGrams,fatGrams,carbsGrams,magnesiumMg);

@override
String toString() {
  return 'MealNutrition(name: $name, calories: $calories, proteinGrams: $proteinGrams, fatGrams: $fatGrams, carbsGrams: $carbsGrams, magnesiumMg: $magnesiumMg)';
}


}

/// @nodoc
abstract mixin class $MealNutritionCopyWith<$Res>  {
  factory $MealNutritionCopyWith(MealNutrition value, $Res Function(MealNutrition) _then) = _$MealNutritionCopyWithImpl;
@useResult
$Res call({
 String name, int calories, double proteinGrams, double fatGrams, double carbsGrams, double magnesiumMg
});




}
/// @nodoc
class _$MealNutritionCopyWithImpl<$Res>
    implements $MealNutritionCopyWith<$Res> {
  _$MealNutritionCopyWithImpl(this._self, this._then);

  final MealNutrition _self;
  final $Res Function(MealNutrition) _then;

/// Create a copy of MealNutrition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? calories = null,Object? proteinGrams = null,Object? fatGrams = null,Object? carbsGrams = null,Object? magnesiumMg = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,calories: null == calories ? _self.calories : calories // ignore: cast_nullable_to_non_nullable
as int,proteinGrams: null == proteinGrams ? _self.proteinGrams : proteinGrams // ignore: cast_nullable_to_non_nullable
as double,fatGrams: null == fatGrams ? _self.fatGrams : fatGrams // ignore: cast_nullable_to_non_nullable
as double,carbsGrams: null == carbsGrams ? _self.carbsGrams : carbsGrams // ignore: cast_nullable_to_non_nullable
as double,magnesiumMg: null == magnesiumMg ? _self.magnesiumMg : magnesiumMg // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [MealNutrition].
extension MealNutritionPatterns on MealNutrition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealNutrition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealNutrition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealNutrition value)  $default,){
final _that = this;
switch (_that) {
case _MealNutrition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealNutrition value)?  $default,){
final _that = this;
switch (_that) {
case _MealNutrition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int calories,  double proteinGrams,  double fatGrams,  double carbsGrams,  double magnesiumMg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealNutrition() when $default != null:
return $default(_that.name,_that.calories,_that.proteinGrams,_that.fatGrams,_that.carbsGrams,_that.magnesiumMg);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int calories,  double proteinGrams,  double fatGrams,  double carbsGrams,  double magnesiumMg)  $default,) {final _that = this;
switch (_that) {
case _MealNutrition():
return $default(_that.name,_that.calories,_that.proteinGrams,_that.fatGrams,_that.carbsGrams,_that.magnesiumMg);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int calories,  double proteinGrams,  double fatGrams,  double carbsGrams,  double magnesiumMg)?  $default,) {final _that = this;
switch (_that) {
case _MealNutrition() when $default != null:
return $default(_that.name,_that.calories,_that.proteinGrams,_that.fatGrams,_that.carbsGrams,_that.magnesiumMg);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealNutrition extends MealNutrition {
  const _MealNutrition({required this.name, required this.calories, required this.proteinGrams, required this.fatGrams, required this.carbsGrams, required this.magnesiumMg}): super._();
  factory _MealNutrition.fromJson(Map<String, dynamic> json) => _$MealNutritionFromJson(json);

@override final  String name;
@override final  int calories;
@override final  double proteinGrams;
@override final  double fatGrams;
@override final  double carbsGrams;
@override final  double magnesiumMg;

/// Create a copy of MealNutrition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealNutritionCopyWith<_MealNutrition> get copyWith => __$MealNutritionCopyWithImpl<_MealNutrition>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealNutritionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealNutrition&&(identical(other.name, name) || other.name == name)&&(identical(other.calories, calories) || other.calories == calories)&&(identical(other.proteinGrams, proteinGrams) || other.proteinGrams == proteinGrams)&&(identical(other.fatGrams, fatGrams) || other.fatGrams == fatGrams)&&(identical(other.carbsGrams, carbsGrams) || other.carbsGrams == carbsGrams)&&(identical(other.magnesiumMg, magnesiumMg) || other.magnesiumMg == magnesiumMg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,calories,proteinGrams,fatGrams,carbsGrams,magnesiumMg);

@override
String toString() {
  return 'MealNutrition(name: $name, calories: $calories, proteinGrams: $proteinGrams, fatGrams: $fatGrams, carbsGrams: $carbsGrams, magnesiumMg: $magnesiumMg)';
}


}

/// @nodoc
abstract mixin class _$MealNutritionCopyWith<$Res> implements $MealNutritionCopyWith<$Res> {
  factory _$MealNutritionCopyWith(_MealNutrition value, $Res Function(_MealNutrition) _then) = __$MealNutritionCopyWithImpl;
@override @useResult
$Res call({
 String name, int calories, double proteinGrams, double fatGrams, double carbsGrams, double magnesiumMg
});




}
/// @nodoc
class __$MealNutritionCopyWithImpl<$Res>
    implements _$MealNutritionCopyWith<$Res> {
  __$MealNutritionCopyWithImpl(this._self, this._then);

  final _MealNutrition _self;
  final $Res Function(_MealNutrition) _then;

/// Create a copy of MealNutrition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? calories = null,Object? proteinGrams = null,Object? fatGrams = null,Object? carbsGrams = null,Object? magnesiumMg = null,}) {
  return _then(_MealNutrition(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,calories: null == calories ? _self.calories : calories // ignore: cast_nullable_to_non_nullable
as int,proteinGrams: null == proteinGrams ? _self.proteinGrams : proteinGrams // ignore: cast_nullable_to_non_nullable
as double,fatGrams: null == fatGrams ? _self.fatGrams : fatGrams // ignore: cast_nullable_to_non_nullable
as double,carbsGrams: null == carbsGrams ? _self.carbsGrams : carbsGrams // ignore: cast_nullable_to_non_nullable
as double,magnesiumMg: null == magnesiumMg ? _self.magnesiumMg : magnesiumMg // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
