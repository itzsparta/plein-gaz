// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserProfile {

 String get pseudo; String get country; String? get marque; String? get modele; String? get version; String? get activeVehicleId; String get fuel; double get conso; double get annualKm; double get cacheRadiusKm; ThemeMode get themeMode;
/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileCopyWith<UserProfile> get copyWith => _$UserProfileCopyWithImpl<UserProfile>(this as UserProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UserProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfile&&(identical(other.pseudo, _this.pseudo) || other.pseudo == _this.pseudo)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.marque, _this.marque) || other.marque == _this.marque)&&(identical(other.modele, _this.modele) || other.modele == _this.modele)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.activeVehicleId, _this.activeVehicleId) || other.activeVehicleId == _this.activeVehicleId)&&(identical(other.fuel, _this.fuel) || other.fuel == _this.fuel)&&(identical(other.conso, _this.conso) || other.conso == _this.conso)&&(identical(other.annualKm, _this.annualKm) || other.annualKm == _this.annualKm)&&(identical(other.cacheRadiusKm, _this.cacheRadiusKm) || other.cacheRadiusKm == _this.cacheRadiusKm)&&(identical(other.themeMode, _this.themeMode) || other.themeMode == _this.themeMode));
}


@override
int get hashCode {
  final _this = this as UserProfile;
  return Object.hash(runtimeType,_this.pseudo,_this.country,_this.marque,_this.modele,_this.version,_this.activeVehicleId,_this.fuel,_this.conso,_this.annualKm,_this.cacheRadiusKm,_this.themeMode);
}

@override
String toString() {
  final _this = this as UserProfile;
  return 'UserProfile(pseudo: ${_this.pseudo}, country: ${_this.country}, marque: ${_this.marque}, modele: ${_this.modele}, version: ${_this.version}, activeVehicleId: ${_this.activeVehicleId}, fuel: ${_this.fuel}, conso: ${_this.conso}, annualKm: ${_this.annualKm}, cacheRadiusKm: ${_this.cacheRadiusKm}, themeMode: ${_this.themeMode})';
}


}

/// @nodoc
abstract mixin class $UserProfileCopyWith<$Res>  {
  factory $UserProfileCopyWith(UserProfile value, $Res Function(UserProfile) _then) = _$UserProfileCopyWithImpl;
@useResult
$Res call({
 String pseudo, String country, String? marque, String? modele, String? version, String? activeVehicleId, String fuel, double conso, double annualKm, double cacheRadiusKm, ThemeMode themeMode
});




}
/// @nodoc
class _$UserProfileCopyWithImpl<$Res>
    implements $UserProfileCopyWith<$Res> {
  _$UserProfileCopyWithImpl(this._self, this._then);

  final UserProfile _self;
  final $Res Function(UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pseudo = null,Object? country = null,Object? marque = freezed,Object? modele = freezed,Object? version = freezed,Object? activeVehicleId = freezed,Object? fuel = null,Object? conso = null,Object? annualKm = null,Object? cacheRadiusKm = null,Object? themeMode = null,}) {
  return _then(UserProfile(
pseudo: null == pseudo ? _self.pseudo : pseudo // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,marque: freezed == marque ? _self.marque : marque // ignore: cast_nullable_to_non_nullable
as String?,modele: freezed == modele ? _self.modele : modele // ignore: cast_nullable_to_non_nullable
as String?,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,activeVehicleId: freezed == activeVehicleId ? _self.activeVehicleId : activeVehicleId // ignore: cast_nullable_to_non_nullable
as String?,fuel: null == fuel ? _self.fuel : fuel // ignore: cast_nullable_to_non_nullable
as String,conso: null == conso ? _self.conso : conso // ignore: cast_nullable_to_non_nullable
as double,annualKm: null == annualKm ? _self.annualKm : annualKm // ignore: cast_nullable_to_non_nullable
as double,cacheRadiusKm: null == cacheRadiusKm ? _self.cacheRadiusKm : cacheRadiusKm // ignore: cast_nullable_to_non_nullable
as double,themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,
  ));
}

}


/// Adds pattern-matching-related methods to [UserProfile].
extension UserProfilePatterns on UserProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserProfile value)  $default,){
final _that = this;
switch (_that) {
case _UserProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserProfile value)?  $default,){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String pseudo,  String country,  String? marque,  String? modele,  String? version,  String? activeVehicleId,  String fuel,  double conso,  double annualKm,  double cacheRadiusKm,  ThemeMode themeMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.pseudo,_that.country,_that.marque,_that.modele,_that.version,_that.activeVehicleId,_that.fuel,_that.conso,_that.annualKm,_that.cacheRadiusKm,_that.themeMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String pseudo,  String country,  String? marque,  String? modele,  String? version,  String? activeVehicleId,  String fuel,  double conso,  double annualKm,  double cacheRadiusKm,  ThemeMode themeMode)  $default,) {final _that = this;
switch (_that) {
case _UserProfile():
return $default(_that.pseudo,_that.country,_that.marque,_that.modele,_that.version,_that.activeVehicleId,_that.fuel,_that.conso,_that.annualKm,_that.cacheRadiusKm,_that.themeMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String pseudo,  String country,  String? marque,  String? modele,  String? version,  String? activeVehicleId,  String fuel,  double conso,  double annualKm,  double cacheRadiusKm,  ThemeMode themeMode)?  $default,) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.pseudo,_that.country,_that.marque,_that.modele,_that.version,_that.activeVehicleId,_that.fuel,_that.conso,_that.annualKm,_that.cacheRadiusKm,_that.themeMode);case _:
  return null;

}
}

}

/// @nodoc


class _UserProfile extends UserProfile {
  const _UserProfile({required this.pseudo, required this.country, required this.marque, required this.modele, required this.version, required this.activeVehicleId, required this.fuel, required this.conso, required this.annualKm, required this.cacheRadiusKm, required this.themeMode}): super._();
  

@override final  String pseudo;
@override final  String country;
@override final  String? marque;
@override final  String? modele;
@override final  String? version;
@override final  String? activeVehicleId;
@override final  String fuel;
@override final  double conso;
@override final  double annualKm;
@override final  double cacheRadiusKm;
@override final  ThemeMode themeMode;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProfileCopyWith<_UserProfile> get copyWith => __$UserProfileCopyWithImpl<_UserProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProfile&&(identical(other.pseudo, pseudo) || other.pseudo == pseudo)&&(identical(other.country, country) || other.country == country)&&(identical(other.marque, marque) || other.marque == marque)&&(identical(other.modele, modele) || other.modele == modele)&&(identical(other.version, version) || other.version == version)&&(identical(other.activeVehicleId, activeVehicleId) || other.activeVehicleId == activeVehicleId)&&(identical(other.fuel, fuel) || other.fuel == fuel)&&(identical(other.conso, conso) || other.conso == conso)&&(identical(other.annualKm, annualKm) || other.annualKm == annualKm)&&(identical(other.cacheRadiusKm, cacheRadiusKm) || other.cacheRadiusKm == cacheRadiusKm)&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pseudo,country,marque,modele,version,activeVehicleId,fuel,conso,annualKm,cacheRadiusKm,themeMode);
}

@override
String toString() {
    return 'UserProfile(pseudo: $pseudo, country: $country, marque: $marque, modele: $modele, version: $version, activeVehicleId: $activeVehicleId, fuel: $fuel, conso: $conso, annualKm: $annualKm, cacheRadiusKm: $cacheRadiusKm, themeMode: $themeMode)';
}


}

/// @nodoc
abstract mixin class _$UserProfileCopyWith<$Res> implements $UserProfileCopyWith<$Res> {
  factory _$UserProfileCopyWith(_UserProfile value, $Res Function(_UserProfile) _then) = __$UserProfileCopyWithImpl;
@override @useResult
$Res call({
 String pseudo, String country, String? marque, String? modele, String? version, String? activeVehicleId, String fuel, double conso, double annualKm, double cacheRadiusKm, ThemeMode themeMode
});




}
/// @nodoc
class __$UserProfileCopyWithImpl<$Res>
    implements _$UserProfileCopyWith<$Res> {
  __$UserProfileCopyWithImpl(this._self, this._then);

  final _UserProfile _self;
  final $Res Function(_UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pseudo = null,Object? country = null,Object? marque = freezed,Object? modele = freezed,Object? version = freezed,Object? activeVehicleId = freezed,Object? fuel = null,Object? conso = null,Object? annualKm = null,Object? cacheRadiusKm = null,Object? themeMode = null,}) {
  return _then(_UserProfile(
pseudo: null == pseudo ? _self.pseudo : pseudo // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,marque: freezed == marque ? _self.marque : marque // ignore: cast_nullable_to_non_nullable
as String?,modele: freezed == modele ? _self.modele : modele // ignore: cast_nullable_to_non_nullable
as String?,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,activeVehicleId: freezed == activeVehicleId ? _self.activeVehicleId : activeVehicleId // ignore: cast_nullable_to_non_nullable
as String?,fuel: null == fuel ? _self.fuel : fuel // ignore: cast_nullable_to_non_nullable
as String,conso: null == conso ? _self.conso : conso // ignore: cast_nullable_to_non_nullable
as double,annualKm: null == annualKm ? _self.annualKm : annualKm // ignore: cast_nullable_to_non_nullable
as double,cacheRadiusKm: null == cacheRadiusKm ? _self.cacheRadiusKm : cacheRadiusKm // ignore: cast_nullable_to_non_nullable
as double,themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,
  ));
}


}

// dart format on
