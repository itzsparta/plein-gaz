// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'geocoded_address.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GeocodedAddress {

 double get lat; double get lon; String get label;/// ISO-3166-1 alpha-2 country code (e.g. "fr", "be").
 String get countryCode; String get subtitle;
/// Create a copy of GeocodedAddress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GeocodedAddressCopyWith<GeocodedAddress> get copyWith => _$GeocodedAddressCopyWithImpl<GeocodedAddress>(this as GeocodedAddress, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GeocodedAddress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GeocodedAddress&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lon, _this.lon) || other.lon == _this.lon)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.countryCode, _this.countryCode) || other.countryCode == _this.countryCode)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle));
}


@override
int get hashCode {
  final _this = this as GeocodedAddress;
  return Object.hash(runtimeType,_this.lat,_this.lon,_this.label,_this.countryCode,_this.subtitle);
}

@override
String toString() {
  final _this = this as GeocodedAddress;
  return 'GeocodedAddress(lat: ${_this.lat}, lon: ${_this.lon}, label: ${_this.label}, countryCode: ${_this.countryCode}, subtitle: ${_this.subtitle})';
}


}

/// @nodoc
abstract mixin class $GeocodedAddressCopyWith<$Res>  {
  factory $GeocodedAddressCopyWith(GeocodedAddress value, $Res Function(GeocodedAddress) _then) = _$GeocodedAddressCopyWithImpl;
@useResult
$Res call({
 double lat, double lon, String label, String countryCode, String subtitle
});




}
/// @nodoc
class _$GeocodedAddressCopyWithImpl<$Res>
    implements $GeocodedAddressCopyWith<$Res> {
  _$GeocodedAddressCopyWithImpl(this._self, this._then);

  final GeocodedAddress _self;
  final $Res Function(GeocodedAddress) _then;

/// Create a copy of GeocodedAddress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lat = null,Object? lon = null,Object? label = null,Object? countryCode = null,Object? subtitle = null,}) {
  return _then(GeocodedAddress(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,countryCode: null == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GeocodedAddress].
extension GeocodedAddressPatterns on GeocodedAddress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GeocodedAddress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GeocodedAddress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GeocodedAddress value)  $default,){
final _that = this;
switch (_that) {
case _GeocodedAddress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GeocodedAddress value)?  $default,){
final _that = this;
switch (_that) {
case _GeocodedAddress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double lat,  double lon,  String label,  String countryCode,  String subtitle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GeocodedAddress() when $default != null:
return $default(_that.lat,_that.lon,_that.label,_that.countryCode,_that.subtitle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double lat,  double lon,  String label,  String countryCode,  String subtitle)  $default,) {final _that = this;
switch (_that) {
case _GeocodedAddress():
return $default(_that.lat,_that.lon,_that.label,_that.countryCode,_that.subtitle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double lat,  double lon,  String label,  String countryCode,  String subtitle)?  $default,) {final _that = this;
switch (_that) {
case _GeocodedAddress() when $default != null:
return $default(_that.lat,_that.lon,_that.label,_that.countryCode,_that.subtitle);case _:
  return null;

}
}

}

/// @nodoc


class _GeocodedAddress extends GeocodedAddress {
  const _GeocodedAddress({required this.lat, required this.lon, required this.label, required this.countryCode, this.subtitle = ''}): super._();
  

@override final  double lat;
@override final  double lon;
@override final  String label;
/// ISO-3166-1 alpha-2 country code (e.g. "fr", "be").
@override final  String countryCode;
@override@JsonKey() final  String subtitle;

/// Create a copy of GeocodedAddress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GeocodedAddressCopyWith<_GeocodedAddress> get copyWith => __$GeocodedAddressCopyWithImpl<_GeocodedAddress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GeocodedAddress&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon)&&(identical(other.label, label) || other.label == label)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lat,lon,label,countryCode,subtitle);
}

@override
String toString() {
    return 'GeocodedAddress(lat: $lat, lon: $lon, label: $label, countryCode: $countryCode, subtitle: $subtitle)';
}


}

/// @nodoc
abstract mixin class _$GeocodedAddressCopyWith<$Res> implements $GeocodedAddressCopyWith<$Res> {
  factory _$GeocodedAddressCopyWith(_GeocodedAddress value, $Res Function(_GeocodedAddress) _then) = __$GeocodedAddressCopyWithImpl;
@override @useResult
$Res call({
 double lat, double lon, String label, String countryCode, String subtitle
});




}
/// @nodoc
class __$GeocodedAddressCopyWithImpl<$Res>
    implements _$GeocodedAddressCopyWith<$Res> {
  __$GeocodedAddressCopyWithImpl(this._self, this._then);

  final _GeocodedAddress _self;
  final $Res Function(_GeocodedAddress) _then;

/// Create a copy of GeocodedAddress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lat = null,Object? lon = null,Object? label = null,Object? countryCode = null,Object? subtitle = null,}) {
  return _then(_GeocodedAddress(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,countryCode: null == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
