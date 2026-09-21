// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vehicles_store.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Vehicle {

 String get id; String get name; String get fuel; VehicleType get vehicleType; String? get marque; String? get modele; String? get version; String? get plaque; double? get conso;
/// Create a copy of Vehicle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VehicleCopyWith<Vehicle> get copyWith => _$VehicleCopyWithImpl<Vehicle>(this as Vehicle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Vehicle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Vehicle&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.fuel, _this.fuel) || other.fuel == _this.fuel)&&(identical(other.vehicleType, _this.vehicleType) || other.vehicleType == _this.vehicleType)&&(identical(other.marque, _this.marque) || other.marque == _this.marque)&&(identical(other.modele, _this.modele) || other.modele == _this.modele)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.plaque, _this.plaque) || other.plaque == _this.plaque)&&(identical(other.conso, _this.conso) || other.conso == _this.conso));
}


@override
int get hashCode {
  final _this = this as Vehicle;
  return Object.hash(runtimeType,_this.id,_this.name,_this.fuel,_this.vehicleType,_this.marque,_this.modele,_this.version,_this.plaque,_this.conso);
}

@override
String toString() {
  final _this = this as Vehicle;
  return 'Vehicle(id: ${_this.id}, name: ${_this.name}, fuel: ${_this.fuel}, vehicleType: ${_this.vehicleType}, marque: ${_this.marque}, modele: ${_this.modele}, version: ${_this.version}, plaque: ${_this.plaque}, conso: ${_this.conso})';
}


}

/// @nodoc
abstract mixin class $VehicleCopyWith<$Res>  {
  factory $VehicleCopyWith(Vehicle value, $Res Function(Vehicle) _then) = _$VehicleCopyWithImpl;
@useResult
$Res call({
 String id, String name, String fuel, VehicleType vehicleType, String? marque, String? modele, String? version, String? plaque, double? conso
});




}
/// @nodoc
class _$VehicleCopyWithImpl<$Res>
    implements $VehicleCopyWith<$Res> {
  _$VehicleCopyWithImpl(this._self, this._then);

  final Vehicle _self;
  final $Res Function(Vehicle) _then;

/// Create a copy of Vehicle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? fuel = null,Object? vehicleType = null,Object? marque = freezed,Object? modele = freezed,Object? version = freezed,Object? plaque = freezed,Object? conso = freezed,}) {
  return _then(Vehicle(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,fuel: null == fuel ? _self.fuel : fuel // ignore: cast_nullable_to_non_nullable
as String,vehicleType: null == vehicleType ? _self.vehicleType : vehicleType // ignore: cast_nullable_to_non_nullable
as VehicleType,marque: freezed == marque ? _self.marque : marque // ignore: cast_nullable_to_non_nullable
as String?,modele: freezed == modele ? _self.modele : modele // ignore: cast_nullable_to_non_nullable
as String?,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,plaque: freezed == plaque ? _self.plaque : plaque // ignore: cast_nullable_to_non_nullable
as String?,conso: freezed == conso ? _self.conso : conso // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [Vehicle].
extension VehiclePatterns on Vehicle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Vehicle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Vehicle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Vehicle value)  $default,){
final _that = this;
switch (_that) {
case _Vehicle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Vehicle value)?  $default,){
final _that = this;
switch (_that) {
case _Vehicle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String fuel,  VehicleType vehicleType,  String? marque,  String? modele,  String? version,  String? plaque,  double? conso)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Vehicle() when $default != null:
return $default(_that.id,_that.name,_that.fuel,_that.vehicleType,_that.marque,_that.modele,_that.version,_that.plaque,_that.conso);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String fuel,  VehicleType vehicleType,  String? marque,  String? modele,  String? version,  String? plaque,  double? conso)  $default,) {final _that = this;
switch (_that) {
case _Vehicle():
return $default(_that.id,_that.name,_that.fuel,_that.vehicleType,_that.marque,_that.modele,_that.version,_that.plaque,_that.conso);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String fuel,  VehicleType vehicleType,  String? marque,  String? modele,  String? version,  String? plaque,  double? conso)?  $default,) {final _that = this;
switch (_that) {
case _Vehicle() when $default != null:
return $default(_that.id,_that.name,_that.fuel,_that.vehicleType,_that.marque,_that.modele,_that.version,_that.plaque,_that.conso);case _:
  return null;

}
}

}

/// @nodoc


class _Vehicle extends Vehicle {
  const _Vehicle({required this.id, required this.name, required this.fuel, this.vehicleType = VehicleType.voiture, this.marque, this.modele, this.version, this.plaque, this.conso}): super._();
  

@override final  String id;
@override final  String name;
@override final  String fuel;
@override@JsonKey() final  VehicleType vehicleType;
@override final  String? marque;
@override final  String? modele;
@override final  String? version;
@override final  String? plaque;
@override final  double? conso;

/// Create a copy of Vehicle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VehicleCopyWith<_Vehicle> get copyWith => __$VehicleCopyWithImpl<_Vehicle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Vehicle&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.fuel, fuel) || other.fuel == fuel)&&(identical(other.vehicleType, vehicleType) || other.vehicleType == vehicleType)&&(identical(other.marque, marque) || other.marque == marque)&&(identical(other.modele, modele) || other.modele == modele)&&(identical(other.version, version) || other.version == version)&&(identical(other.plaque, plaque) || other.plaque == plaque)&&(identical(other.conso, conso) || other.conso == conso));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,fuel,vehicleType,marque,modele,version,plaque,conso);
}

@override
String toString() {
    return 'Vehicle(id: $id, name: $name, fuel: $fuel, vehicleType: $vehicleType, marque: $marque, modele: $modele, version: $version, plaque: $plaque, conso: $conso)';
}


}

/// @nodoc
abstract mixin class _$VehicleCopyWith<$Res> implements $VehicleCopyWith<$Res> {
  factory _$VehicleCopyWith(_Vehicle value, $Res Function(_Vehicle) _then) = __$VehicleCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String fuel, VehicleType vehicleType, String? marque, String? modele, String? version, String? plaque, double? conso
});




}
/// @nodoc
class __$VehicleCopyWithImpl<$Res>
    implements _$VehicleCopyWith<$Res> {
  __$VehicleCopyWithImpl(this._self, this._then);

  final _Vehicle _self;
  final $Res Function(_Vehicle) _then;

/// Create a copy of Vehicle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? fuel = null,Object? vehicleType = null,Object? marque = freezed,Object? modele = freezed,Object? version = freezed,Object? plaque = freezed,Object? conso = freezed,}) {
  return _then(_Vehicle(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,fuel: null == fuel ? _self.fuel : fuel // ignore: cast_nullable_to_non_nullable
as String,vehicleType: null == vehicleType ? _self.vehicleType : vehicleType // ignore: cast_nullable_to_non_nullable
as VehicleType,marque: freezed == marque ? _self.marque : marque // ignore: cast_nullable_to_non_nullable
as String?,modele: freezed == modele ? _self.modele : modele // ignore: cast_nullable_to_non_nullable
as String?,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,plaque: freezed == plaque ? _self.plaque : plaque // ignore: cast_nullable_to_non_nullable
as String?,conso: freezed == conso ? _self.conso : conso // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
