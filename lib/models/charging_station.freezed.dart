// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'charging_station.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChargingStation {

 String get id; double get lat; double get lon; String get adresse; String get ville; String get operateur; double get puissanceMax; int get nbPrises; List<String> get priseTypes; bool get accesFee; String get tarification; double get distanceKm;
/// Create a copy of ChargingStation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChargingStationCopyWith<ChargingStation> get copyWith => _$ChargingStationCopyWithImpl<ChargingStation>(this as ChargingStation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChargingStation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChargingStation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lon, _this.lon) || other.lon == _this.lon)&&(identical(other.adresse, _this.adresse) || other.adresse == _this.adresse)&&(identical(other.ville, _this.ville) || other.ville == _this.ville)&&(identical(other.operateur, _this.operateur) || other.operateur == _this.operateur)&&(identical(other.puissanceMax, _this.puissanceMax) || other.puissanceMax == _this.puissanceMax)&&(identical(other.nbPrises, _this.nbPrises) || other.nbPrises == _this.nbPrises)&&const DeepCollectionEquality().equals(other.priseTypes, _this.priseTypes)&&(identical(other.accesFee, _this.accesFee) || other.accesFee == _this.accesFee)&&(identical(other.tarification, _this.tarification) || other.tarification == _this.tarification)&&(identical(other.distanceKm, _this.distanceKm) || other.distanceKm == _this.distanceKm));
}


@override
int get hashCode {
  final _this = this as ChargingStation;
  return Object.hash(runtimeType,_this.id,_this.lat,_this.lon,_this.adresse,_this.ville,_this.operateur,_this.puissanceMax,_this.nbPrises,const DeepCollectionEquality().hash(_this.priseTypes),_this.accesFee,_this.tarification,_this.distanceKm);
}

@override
String toString() {
  final _this = this as ChargingStation;
  return 'ChargingStation(id: ${_this.id}, lat: ${_this.lat}, lon: ${_this.lon}, adresse: ${_this.adresse}, ville: ${_this.ville}, operateur: ${_this.operateur}, puissanceMax: ${_this.puissanceMax}, nbPrises: ${_this.nbPrises}, priseTypes: ${_this.priseTypes}, accesFee: ${_this.accesFee}, tarification: ${_this.tarification}, distanceKm: ${_this.distanceKm})';
}


}

/// @nodoc
abstract mixin class $ChargingStationCopyWith<$Res>  {
  factory $ChargingStationCopyWith(ChargingStation value, $Res Function(ChargingStation) _then) = _$ChargingStationCopyWithImpl;
@useResult
$Res call({
 String id, double lat, double lon, String adresse, String ville, String operateur, double puissanceMax, int nbPrises, List<String> priseTypes, bool accesFee, String tarification, double distanceKm
});




}
/// @nodoc
class _$ChargingStationCopyWithImpl<$Res>
    implements $ChargingStationCopyWith<$Res> {
  _$ChargingStationCopyWithImpl(this._self, this._then);

  final ChargingStation _self;
  final $Res Function(ChargingStation) _then;

/// Create a copy of ChargingStation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? lat = null,Object? lon = null,Object? adresse = null,Object? ville = null,Object? operateur = null,Object? puissanceMax = null,Object? nbPrises = null,Object? priseTypes = null,Object? accesFee = null,Object? tarification = null,Object? distanceKm = null,}) {
  return _then(ChargingStation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,adresse: null == adresse ? _self.adresse : adresse // ignore: cast_nullable_to_non_nullable
as String,ville: null == ville ? _self.ville : ville // ignore: cast_nullable_to_non_nullable
as String,operateur: null == operateur ? _self.operateur : operateur // ignore: cast_nullable_to_non_nullable
as String,puissanceMax: null == puissanceMax ? _self.puissanceMax : puissanceMax // ignore: cast_nullable_to_non_nullable
as double,nbPrises: null == nbPrises ? _self.nbPrises : nbPrises // ignore: cast_nullable_to_non_nullable
as int,priseTypes: null == priseTypes ? _self.priseTypes : priseTypes // ignore: cast_nullable_to_non_nullable
as List<String>,accesFee: null == accesFee ? _self.accesFee : accesFee // ignore: cast_nullable_to_non_nullable
as bool,tarification: null == tarification ? _self.tarification : tarification // ignore: cast_nullable_to_non_nullable
as String,distanceKm: null == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [ChargingStation].
extension ChargingStationPatterns on ChargingStation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChargingStation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChargingStation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChargingStation value)  $default,){
final _that = this;
switch (_that) {
case _ChargingStation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChargingStation value)?  $default,){
final _that = this;
switch (_that) {
case _ChargingStation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  double lat,  double lon,  String adresse,  String ville,  String operateur,  double puissanceMax,  int nbPrises,  List<String> priseTypes,  bool accesFee,  String tarification,  double distanceKm)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChargingStation() when $default != null:
return $default(_that.id,_that.lat,_that.lon,_that.adresse,_that.ville,_that.operateur,_that.puissanceMax,_that.nbPrises,_that.priseTypes,_that.accesFee,_that.tarification,_that.distanceKm);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  double lat,  double lon,  String adresse,  String ville,  String operateur,  double puissanceMax,  int nbPrises,  List<String> priseTypes,  bool accesFee,  String tarification,  double distanceKm)  $default,) {final _that = this;
switch (_that) {
case _ChargingStation():
return $default(_that.id,_that.lat,_that.lon,_that.adresse,_that.ville,_that.operateur,_that.puissanceMax,_that.nbPrises,_that.priseTypes,_that.accesFee,_that.tarification,_that.distanceKm);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  double lat,  double lon,  String adresse,  String ville,  String operateur,  double puissanceMax,  int nbPrises,  List<String> priseTypes,  bool accesFee,  String tarification,  double distanceKm)?  $default,) {final _that = this;
switch (_that) {
case _ChargingStation() when $default != null:
return $default(_that.id,_that.lat,_that.lon,_that.adresse,_that.ville,_that.operateur,_that.puissanceMax,_that.nbPrises,_that.priseTypes,_that.accesFee,_that.tarification,_that.distanceKm);case _:
  return null;

}
}

}

/// @nodoc


class _ChargingStation extends ChargingStation {
  const _ChargingStation({required this.id, required this.lat, required this.lon, required this.adresse, required this.ville, required this.operateur, required this.puissanceMax, required this.nbPrises,  List<String> priseTypes = const [], this.accesFee = false, this.tarification = '', this.distanceKm = 0.0}): _priseTypes = priseTypes,super._();
  

@override final  String id;
@override final  double lat;
@override final  double lon;
@override final  String adresse;
@override final  String ville;
@override final  String operateur;
@override final  double puissanceMax;
@override final  int nbPrises;
 final  List<String> _priseTypes;
@override@JsonKey() List<String> get priseTypes {
  if (_priseTypes is EqualUnmodifiableListView) return _priseTypes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_priseTypes);
}

@override@JsonKey() final  bool accesFee;
@override@JsonKey() final  String tarification;
@override@JsonKey() final  double distanceKm;

/// Create a copy of ChargingStation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChargingStationCopyWith<_ChargingStation> get copyWith => __$ChargingStationCopyWithImpl<_ChargingStation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChargingStation&&(identical(other.id, id) || other.id == id)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon)&&(identical(other.adresse, adresse) || other.adresse == adresse)&&(identical(other.ville, ville) || other.ville == ville)&&(identical(other.operateur, operateur) || other.operateur == operateur)&&(identical(other.puissanceMax, puissanceMax) || other.puissanceMax == puissanceMax)&&(identical(other.nbPrises, nbPrises) || other.nbPrises == nbPrises)&&const DeepCollectionEquality().equals(other.priseTypes, _priseTypes)&&(identical(other.accesFee, accesFee) || other.accesFee == accesFee)&&(identical(other.tarification, tarification) || other.tarification == tarification)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,lat,lon,adresse,ville,operateur,puissanceMax,nbPrises,const DeepCollectionEquality().hash(_priseTypes),accesFee,tarification,distanceKm);
}

@override
String toString() {
    return 'ChargingStation(id: $id, lat: $lat, lon: $lon, adresse: $adresse, ville: $ville, operateur: $operateur, puissanceMax: $puissanceMax, nbPrises: $nbPrises, priseTypes: $priseTypes, accesFee: $accesFee, tarification: $tarification, distanceKm: $distanceKm)';
}


}

/// @nodoc
abstract mixin class _$ChargingStationCopyWith<$Res> implements $ChargingStationCopyWith<$Res> {
  factory _$ChargingStationCopyWith(_ChargingStation value, $Res Function(_ChargingStation) _then) = __$ChargingStationCopyWithImpl;
@override @useResult
$Res call({
 String id, double lat, double lon, String adresse, String ville, String operateur, double puissanceMax, int nbPrises, List<String> priseTypes, bool accesFee, String tarification, double distanceKm
});




}
/// @nodoc
class __$ChargingStationCopyWithImpl<$Res>
    implements _$ChargingStationCopyWith<$Res> {
  __$ChargingStationCopyWithImpl(this._self, this._then);

  final _ChargingStation _self;
  final $Res Function(_ChargingStation) _then;

/// Create a copy of ChargingStation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? lat = null,Object? lon = null,Object? adresse = null,Object? ville = null,Object? operateur = null,Object? puissanceMax = null,Object? nbPrises = null,Object? priseTypes = null,Object? accesFee = null,Object? tarification = null,Object? distanceKm = null,}) {
  return _then(_ChargingStation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,adresse: null == adresse ? _self.adresse : adresse // ignore: cast_nullable_to_non_nullable
as String,ville: null == ville ? _self.ville : ville // ignore: cast_nullable_to_non_nullable
as String,operateur: null == operateur ? _self.operateur : operateur // ignore: cast_nullable_to_non_nullable
as String,puissanceMax: null == puissanceMax ? _self.puissanceMax : puissanceMax // ignore: cast_nullable_to_non_nullable
as double,nbPrises: null == nbPrises ? _self.nbPrises : nbPrises // ignore: cast_nullable_to_non_nullable
as int,priseTypes: null == priseTypes ? _self._priseTypes : priseTypes // ignore: cast_nullable_to_non_nullable
as List<String>,accesFee: null == accesFee ? _self.accesFee : accesFee // ignore: cast_nullable_to_non_nullable
as bool,tarification: null == tarification ? _self.tarification : tarification // ignore: cast_nullable_to_non_nullable
as String,distanceKm: null == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
