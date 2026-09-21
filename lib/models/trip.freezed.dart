// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Trip {

 String get id; DateTime get date; double get km; double get litres; double get priceLitre; String get fuel; String? get vehicleId; String? get stationName; String? get note; double? get odometer; bool get fullTank;
/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripCopyWith<Trip> get copyWith => _$TripCopyWithImpl<Trip>(this as Trip, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Trip;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Trip&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.km, _this.km) || other.km == _this.km)&&(identical(other.litres, _this.litres) || other.litres == _this.litres)&&(identical(other.priceLitre, _this.priceLitre) || other.priceLitre == _this.priceLitre)&&(identical(other.fuel, _this.fuel) || other.fuel == _this.fuel)&&(identical(other.vehicleId, _this.vehicleId) || other.vehicleId == _this.vehicleId)&&(identical(other.stationName, _this.stationName) || other.stationName == _this.stationName)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.odometer, _this.odometer) || other.odometer == _this.odometer)&&(identical(other.fullTank, _this.fullTank) || other.fullTank == _this.fullTank));
}


@override
int get hashCode {
  final _this = this as Trip;
  return Object.hash(runtimeType,_this.id,_this.date,_this.km,_this.litres,_this.priceLitre,_this.fuel,_this.vehicleId,_this.stationName,_this.note,_this.odometer,_this.fullTank);
}

@override
String toString() {
  final _this = this as Trip;
  return 'Trip(id: ${_this.id}, date: ${_this.date}, km: ${_this.km}, litres: ${_this.litres}, priceLitre: ${_this.priceLitre}, fuel: ${_this.fuel}, vehicleId: ${_this.vehicleId}, stationName: ${_this.stationName}, note: ${_this.note}, odometer: ${_this.odometer}, fullTank: ${_this.fullTank})';
}


}

/// @nodoc
abstract mixin class $TripCopyWith<$Res>  {
  factory $TripCopyWith(Trip value, $Res Function(Trip) _then) = _$TripCopyWithImpl;
@useResult
$Res call({
 String id, DateTime date, double km, double litres, double priceLitre, String fuel, String? vehicleId, String? stationName, String? note, double? odometer, bool fullTank
});




}
/// @nodoc
class _$TripCopyWithImpl<$Res>
    implements $TripCopyWith<$Res> {
  _$TripCopyWithImpl(this._self, this._then);

  final Trip _self;
  final $Res Function(Trip) _then;

/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? date = null,Object? km = null,Object? litres = null,Object? priceLitre = null,Object? fuel = null,Object? vehicleId = freezed,Object? stationName = freezed,Object? note = freezed,Object? odometer = freezed,Object? fullTank = null,}) {
  return _then(Trip(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,km: null == km ? _self.km : km // ignore: cast_nullable_to_non_nullable
as double,litres: null == litres ? _self.litres : litres // ignore: cast_nullable_to_non_nullable
as double,priceLitre: null == priceLitre ? _self.priceLitre : priceLitre // ignore: cast_nullable_to_non_nullable
as double,fuel: null == fuel ? _self.fuel : fuel // ignore: cast_nullable_to_non_nullable
as String,vehicleId: freezed == vehicleId ? _self.vehicleId : vehicleId // ignore: cast_nullable_to_non_nullable
as String?,stationName: freezed == stationName ? _self.stationName : stationName // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,odometer: freezed == odometer ? _self.odometer : odometer // ignore: cast_nullable_to_non_nullable
as double?,fullTank: null == fullTank ? _self.fullTank : fullTank // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Trip].
extension TripPatterns on Trip {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Trip value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Trip() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Trip value)  $default,){
final _that = this;
switch (_that) {
case _Trip():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Trip value)?  $default,){
final _that = this;
switch (_that) {
case _Trip() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime date,  double km,  double litres,  double priceLitre,  String fuel,  String? vehicleId,  String? stationName,  String? note,  double? odometer,  bool fullTank)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Trip() when $default != null:
return $default(_that.id,_that.date,_that.km,_that.litres,_that.priceLitre,_that.fuel,_that.vehicleId,_that.stationName,_that.note,_that.odometer,_that.fullTank);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime date,  double km,  double litres,  double priceLitre,  String fuel,  String? vehicleId,  String? stationName,  String? note,  double? odometer,  bool fullTank)  $default,) {final _that = this;
switch (_that) {
case _Trip():
return $default(_that.id,_that.date,_that.km,_that.litres,_that.priceLitre,_that.fuel,_that.vehicleId,_that.stationName,_that.note,_that.odometer,_that.fullTank);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime date,  double km,  double litres,  double priceLitre,  String fuel,  String? vehicleId,  String? stationName,  String? note,  double? odometer,  bool fullTank)?  $default,) {final _that = this;
switch (_that) {
case _Trip() when $default != null:
return $default(_that.id,_that.date,_that.km,_that.litres,_that.priceLitre,_that.fuel,_that.vehicleId,_that.stationName,_that.note,_that.odometer,_that.fullTank);case _:
  return null;

}
}

}

/// @nodoc


class _Trip extends Trip {
  const _Trip({required this.id, required this.date, required this.km, required this.litres, required this.priceLitre, required this.fuel, this.vehicleId, this.stationName, this.note, this.odometer, this.fullTank = true}): super._();
  

@override final  String id;
@override final  DateTime date;
@override final  double km;
@override final  double litres;
@override final  double priceLitre;
@override final  String fuel;
@override final  String? vehicleId;
@override final  String? stationName;
@override final  String? note;
@override final  double? odometer;
@override@JsonKey() final  bool fullTank;

/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripCopyWith<_Trip> get copyWith => __$TripCopyWithImpl<_Trip>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Trip&&(identical(other.id, id) || other.id == id)&&(identical(other.date, date) || other.date == date)&&(identical(other.km, km) || other.km == km)&&(identical(other.litres, litres) || other.litres == litres)&&(identical(other.priceLitre, priceLitre) || other.priceLitre == priceLitre)&&(identical(other.fuel, fuel) || other.fuel == fuel)&&(identical(other.vehicleId, vehicleId) || other.vehicleId == vehicleId)&&(identical(other.stationName, stationName) || other.stationName == stationName)&&(identical(other.note, note) || other.note == note)&&(identical(other.odometer, odometer) || other.odometer == odometer)&&(identical(other.fullTank, fullTank) || other.fullTank == fullTank));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,date,km,litres,priceLitre,fuel,vehicleId,stationName,note,odometer,fullTank);
}

@override
String toString() {
    return 'Trip(id: $id, date: $date, km: $km, litres: $litres, priceLitre: $priceLitre, fuel: $fuel, vehicleId: $vehicleId, stationName: $stationName, note: $note, odometer: $odometer, fullTank: $fullTank)';
}


}

/// @nodoc
abstract mixin class _$TripCopyWith<$Res> implements $TripCopyWith<$Res> {
  factory _$TripCopyWith(_Trip value, $Res Function(_Trip) _then) = __$TripCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime date, double km, double litres, double priceLitre, String fuel, String? vehicleId, String? stationName, String? note, double? odometer, bool fullTank
});




}
/// @nodoc
class __$TripCopyWithImpl<$Res>
    implements _$TripCopyWith<$Res> {
  __$TripCopyWithImpl(this._self, this._then);

  final _Trip _self;
  final $Res Function(_Trip) _then;

/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? date = null,Object? km = null,Object? litres = null,Object? priceLitre = null,Object? fuel = null,Object? vehicleId = freezed,Object? stationName = freezed,Object? note = freezed,Object? odometer = freezed,Object? fullTank = null,}) {
  return _then(_Trip(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,km: null == km ? _self.km : km // ignore: cast_nullable_to_non_nullable
as double,litres: null == litres ? _self.litres : litres // ignore: cast_nullable_to_non_nullable
as double,priceLitre: null == priceLitre ? _self.priceLitre : priceLitre // ignore: cast_nullable_to_non_nullable
as double,fuel: null == fuel ? _self.fuel : fuel // ignore: cast_nullable_to_non_nullable
as String,vehicleId: freezed == vehicleId ? _self.vehicleId : vehicleId // ignore: cast_nullable_to_non_nullable
as String?,stationName: freezed == stationName ? _self.stationName : stationName // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,odometer: freezed == odometer ? _self.odometer : odometer // ignore: cast_nullable_to_non_nullable
as double?,fullTank: null == fullTank ? _self.fullTank : fullTank // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
