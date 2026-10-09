// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'station.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Station {

 String get id; double get lat; double get lon; String get cp; String get adresse; String get ville; String get brand; Map<String, double> get prices; bool get automate24; DateTime? get lastUpdate; List<String> get amenities; double get distanceKm;
/// Create a copy of Station
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StationCopyWith<Station> get copyWith => _$StationCopyWithImpl<Station>(this as Station, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Station;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Station&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lon, _this.lon) || other.lon == _this.lon)&&(identical(other.cp, _this.cp) || other.cp == _this.cp)&&(identical(other.adresse, _this.adresse) || other.adresse == _this.adresse)&&(identical(other.ville, _this.ville) || other.ville == _this.ville)&&(identical(other.brand, _this.brand) || other.brand == _this.brand)&&const DeepCollectionEquality().equals(other.prices, _this.prices)&&(identical(other.automate24, _this.automate24) || other.automate24 == _this.automate24)&&(identical(other.lastUpdate, _this.lastUpdate) || other.lastUpdate == _this.lastUpdate)&&const DeepCollectionEquality().equals(other.amenities, _this.amenities)&&(identical(other.distanceKm, _this.distanceKm) || other.distanceKm == _this.distanceKm));
}


@override
int get hashCode {
  final _this = this as Station;
  return Object.hash(runtimeType,_this.id,_this.lat,_this.lon,_this.cp,_this.adresse,_this.ville,_this.brand,const DeepCollectionEquality().hash(_this.prices),_this.automate24,_this.lastUpdate,const DeepCollectionEquality().hash(_this.amenities),_this.distanceKm);
}

@override
String toString() {
  final _this = this as Station;
  return 'Station(id: ${_this.id}, lat: ${_this.lat}, lon: ${_this.lon}, cp: ${_this.cp}, adresse: ${_this.adresse}, ville: ${_this.ville}, brand: ${_this.brand}, prices: ${_this.prices}, automate24: ${_this.automate24}, lastUpdate: ${_this.lastUpdate}, amenities: ${_this.amenities}, distanceKm: ${_this.distanceKm})';
}


}

/// @nodoc
abstract mixin class $StationCopyWith<$Res>  {
  factory $StationCopyWith(Station value, $Res Function(Station) _then) = _$StationCopyWithImpl;
@useResult
$Res call({
 String id, double lat, double lon, String cp, String adresse, String ville, String brand, Map<String, double> prices, bool automate24, DateTime? lastUpdate, List<String> amenities, double distanceKm
});




}
/// @nodoc
class _$StationCopyWithImpl<$Res>
    implements $StationCopyWith<$Res> {
  _$StationCopyWithImpl(this._self, this._then);

  final Station _self;
  final $Res Function(Station) _then;

/// Create a copy of Station
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? lat = null,Object? lon = null,Object? cp = null,Object? adresse = null,Object? ville = null,Object? brand = null,Object? prices = null,Object? automate24 = null,Object? lastUpdate = freezed,Object? amenities = null,Object? distanceKm = null,}) {
  return _then(Station(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,cp: null == cp ? _self.cp : cp // ignore: cast_nullable_to_non_nullable
as String,adresse: null == adresse ? _self.adresse : adresse // ignore: cast_nullable_to_non_nullable
as String,ville: null == ville ? _self.ville : ville // ignore: cast_nullable_to_non_nullable
as String,brand: null == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String,prices: null == prices ? _self.prices : prices // ignore: cast_nullable_to_non_nullable
as Map<String, double>,automate24: null == automate24 ? _self.automate24 : automate24 // ignore: cast_nullable_to_non_nullable
as bool,lastUpdate: freezed == lastUpdate ? _self.lastUpdate : lastUpdate // ignore: cast_nullable_to_non_nullable
as DateTime?,amenities: null == amenities ? _self.amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,distanceKm: null == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Station].
extension StationPatterns on Station {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Station value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Station() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Station value)  $default,){
final _that = this;
switch (_that) {
case _Station():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Station value)?  $default,){
final _that = this;
switch (_that) {
case _Station() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  double lat,  double lon,  String cp,  String adresse,  String ville,  String brand,  Map<String, double> prices,  bool automate24,  DateTime? lastUpdate,  List<String> amenities,  double distanceKm)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Station() when $default != null:
return $default(_that.id,_that.lat,_that.lon,_that.cp,_that.adresse,_that.ville,_that.brand,_that.prices,_that.automate24,_that.lastUpdate,_that.amenities,_that.distanceKm);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  double lat,  double lon,  String cp,  String adresse,  String ville,  String brand,  Map<String, double> prices,  bool automate24,  DateTime? lastUpdate,  List<String> amenities,  double distanceKm)  $default,) {final _that = this;
switch (_that) {
case _Station():
return $default(_that.id,_that.lat,_that.lon,_that.cp,_that.adresse,_that.ville,_that.brand,_that.prices,_that.automate24,_that.lastUpdate,_that.amenities,_that.distanceKm);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  double lat,  double lon,  String cp,  String adresse,  String ville,  String brand,  Map<String, double> prices,  bool automate24,  DateTime? lastUpdate,  List<String> amenities,  double distanceKm)?  $default,) {final _that = this;
switch (_that) {
case _Station() when $default != null:
return $default(_that.id,_that.lat,_that.lon,_that.cp,_that.adresse,_that.ville,_that.brand,_that.prices,_that.automate24,_that.lastUpdate,_that.amenities,_that.distanceKm);case _:
  return null;

}
}

}

/// @nodoc


class _Station extends Station {
  const _Station({required this.id, required this.lat, required this.lon, required this.cp, required this.adresse, required this.ville, required this.brand, required  Map<String, double> prices, required this.automate24, required this.lastUpdate,  List<String> amenities = const [], this.distanceKm = 0}): _prices = prices,_amenities = amenities,super._();
  

@override final  String id;
@override final  double lat;
@override final  double lon;
@override final  String cp;
@override final  String adresse;
@override final  String ville;
@override final  String brand;
 final  Map<String, double> _prices;
@override Map<String, double> get prices {
  if (_prices is EqualUnmodifiableMapView) return _prices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_prices);
}

@override final  bool automate24;
@override final  DateTime? lastUpdate;
 final  List<String> _amenities;
@override@JsonKey() List<String> get amenities {
  if (_amenities is EqualUnmodifiableListView) return _amenities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_amenities);
}

@override@JsonKey() final  double distanceKm;

/// Create a copy of Station
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StationCopyWith<_Station> get copyWith => __$StationCopyWithImpl<_Station>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Station&&(identical(other.id, id) || other.id == id)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon)&&(identical(other.cp, cp) || other.cp == cp)&&(identical(other.adresse, adresse) || other.adresse == adresse)&&(identical(other.ville, ville) || other.ville == ville)&&(identical(other.brand, brand) || other.brand == brand)&&const DeepCollectionEquality().equals(other.prices, _prices)&&(identical(other.automate24, automate24) || other.automate24 == automate24)&&(identical(other.lastUpdate, lastUpdate) || other.lastUpdate == lastUpdate)&&const DeepCollectionEquality().equals(other.amenities, _amenities)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,lat,lon,cp,adresse,ville,brand,const DeepCollectionEquality().hash(_prices),automate24,lastUpdate,const DeepCollectionEquality().hash(_amenities),distanceKm);
}

@override
String toString() {
    return 'Station(id: $id, lat: $lat, lon: $lon, cp: $cp, adresse: $adresse, ville: $ville, brand: $brand, prices: $prices, automate24: $automate24, lastUpdate: $lastUpdate, amenities: $amenities, distanceKm: $distanceKm)';
}


}

/// @nodoc
abstract mixin class _$StationCopyWith<$Res> implements $StationCopyWith<$Res> {
  factory _$StationCopyWith(_Station value, $Res Function(_Station) _then) = __$StationCopyWithImpl;
@override @useResult
$Res call({
 String id, double lat, double lon, String cp, String adresse, String ville, String brand, Map<String, double> prices, bool automate24, DateTime? lastUpdate, List<String> amenities, double distanceKm
});




}
/// @nodoc
class __$StationCopyWithImpl<$Res>
    implements _$StationCopyWith<$Res> {
  __$StationCopyWithImpl(this._self, this._then);

  final _Station _self;
  final $Res Function(_Station) _then;

/// Create a copy of Station
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? lat = null,Object? lon = null,Object? cp = null,Object? adresse = null,Object? ville = null,Object? brand = null,Object? prices = null,Object? automate24 = null,Object? lastUpdate = freezed,Object? amenities = null,Object? distanceKm = null,}) {
  return _then(_Station(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,cp: null == cp ? _self.cp : cp // ignore: cast_nullable_to_non_nullable
as String,adresse: null == adresse ? _self.adresse : adresse // ignore: cast_nullable_to_non_nullable
as String,ville: null == ville ? _self.ville : ville // ignore: cast_nullable_to_non_nullable
as String,brand: null == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String,prices: null == prices ? _self._prices : prices // ignore: cast_nullable_to_non_nullable
as Map<String, double>,automate24: null == automate24 ? _self.automate24 : automate24 // ignore: cast_nullable_to_non_nullable
as bool,lastUpdate: freezed == lastUpdate ? _self.lastUpdate : lastUpdate // ignore: cast_nullable_to_non_nullable
as DateTime?,amenities: null == amenities ? _self._amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,distanceKm: null == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
