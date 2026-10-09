// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TripStop {

 Station get station;/// Round-trip extra distance (km) to leave the route, refuel and rejoin.
 double get detourKm;/// Price per litre for the selected fuel at this station.
 double get pricePerL;/// Distance (km) from the departure to this station's projection on the
/// route — used to order stations and to build the refuel plan.
 double get routeKm;/// Extra fuel cost (€) caused by the round-trip detour, given the vehicle's
/// consumption. Computed by the service so ranking reflects real money.
 double get detourCostEur;/// Litres to fill at this stop when it is part of the mandatory refuel
/// plan. `null` for a plain corridor candidate.
 double? get litersToFill;
/// Create a copy of TripStop
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripStopCopyWith<TripStop> get copyWith => _$TripStopCopyWithImpl<TripStop>(this as TripStop, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TripStop;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripStop&&(identical(other.station, _this.station) || other.station == _this.station)&&(identical(other.detourKm, _this.detourKm) || other.detourKm == _this.detourKm)&&(identical(other.pricePerL, _this.pricePerL) || other.pricePerL == _this.pricePerL)&&(identical(other.routeKm, _this.routeKm) || other.routeKm == _this.routeKm)&&(identical(other.detourCostEur, _this.detourCostEur) || other.detourCostEur == _this.detourCostEur)&&(identical(other.litersToFill, _this.litersToFill) || other.litersToFill == _this.litersToFill));
}


@override
int get hashCode {
  final _this = this as TripStop;
  return Object.hash(runtimeType,_this.station,_this.detourKm,_this.pricePerL,_this.routeKm,_this.detourCostEur,_this.litersToFill);
}

@override
String toString() {
  final _this = this as TripStop;
  return 'TripStop(station: ${_this.station}, detourKm: ${_this.detourKm}, pricePerL: ${_this.pricePerL}, routeKm: ${_this.routeKm}, detourCostEur: ${_this.detourCostEur}, litersToFill: ${_this.litersToFill})';
}


}

/// @nodoc
abstract mixin class $TripStopCopyWith<$Res>  {
  factory $TripStopCopyWith(TripStop value, $Res Function(TripStop) _then) = _$TripStopCopyWithImpl;
@useResult
$Res call({
 Station station, double detourKm, double pricePerL, double routeKm, double detourCostEur, double? litersToFill
});


$StationCopyWith<$Res> get station;

}
/// @nodoc
class _$TripStopCopyWithImpl<$Res>
    implements $TripStopCopyWith<$Res> {
  _$TripStopCopyWithImpl(this._self, this._then);

  final TripStop _self;
  final $Res Function(TripStop) _then;

/// Create a copy of TripStop
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? station = null,Object? detourKm = null,Object? pricePerL = null,Object? routeKm = null,Object? detourCostEur = null,Object? litersToFill = freezed,}) {
  return _then(TripStop(
station: null == station ? _self.station : station // ignore: cast_nullable_to_non_nullable
as Station,detourKm: null == detourKm ? _self.detourKm : detourKm // ignore: cast_nullable_to_non_nullable
as double,pricePerL: null == pricePerL ? _self.pricePerL : pricePerL // ignore: cast_nullable_to_non_nullable
as double,routeKm: null == routeKm ? _self.routeKm : routeKm // ignore: cast_nullable_to_non_nullable
as double,detourCostEur: null == detourCostEur ? _self.detourCostEur : detourCostEur // ignore: cast_nullable_to_non_nullable
as double,litersToFill: freezed == litersToFill ? _self.litersToFill : litersToFill // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}
/// Create a copy of TripStop
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get station {
  
  return $StationCopyWith<$Res>(_self.station, (value) {
    return _then(_self.copyWith(station: value));
  });
}
}


/// Adds pattern-matching-related methods to [TripStop].
extension TripStopPatterns on TripStop {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripStop value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripStop() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripStop value)  $default,){
final _that = this;
switch (_that) {
case _TripStop():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripStop value)?  $default,){
final _that = this;
switch (_that) {
case _TripStop() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Station station,  double detourKm,  double pricePerL,  double routeKm,  double detourCostEur,  double? litersToFill)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripStop() when $default != null:
return $default(_that.station,_that.detourKm,_that.pricePerL,_that.routeKm,_that.detourCostEur,_that.litersToFill);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Station station,  double detourKm,  double pricePerL,  double routeKm,  double detourCostEur,  double? litersToFill)  $default,) {final _that = this;
switch (_that) {
case _TripStop():
return $default(_that.station,_that.detourKm,_that.pricePerL,_that.routeKm,_that.detourCostEur,_that.litersToFill);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Station station,  double detourKm,  double pricePerL,  double routeKm,  double detourCostEur,  double? litersToFill)?  $default,) {final _that = this;
switch (_that) {
case _TripStop() when $default != null:
return $default(_that.station,_that.detourKm,_that.pricePerL,_that.routeKm,_that.detourCostEur,_that.litersToFill);case _:
  return null;

}
}

}

/// @nodoc


class _TripStop extends TripStop {
  const _TripStop({required this.station, required this.detourKm, required this.pricePerL, this.routeKm = 0, this.detourCostEur = 0, this.litersToFill}): super._();
  

@override final  Station station;
/// Round-trip extra distance (km) to leave the route, refuel and rejoin.
@override final  double detourKm;
/// Price per litre for the selected fuel at this station.
@override final  double pricePerL;
/// Distance (km) from the departure to this station's projection on the
/// route — used to order stations and to build the refuel plan.
@override@JsonKey() final  double routeKm;
/// Extra fuel cost (€) caused by the round-trip detour, given the vehicle's
/// consumption. Computed by the service so ranking reflects real money.
@override@JsonKey() final  double detourCostEur;
/// Litres to fill at this stop when it is part of the mandatory refuel
/// plan. `null` for a plain corridor candidate.
@override final  double? litersToFill;

/// Create a copy of TripStop
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripStopCopyWith<_TripStop> get copyWith => __$TripStopCopyWithImpl<_TripStop>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripStop&&(identical(other.station, station) || other.station == station)&&(identical(other.detourKm, detourKm) || other.detourKm == detourKm)&&(identical(other.pricePerL, pricePerL) || other.pricePerL == pricePerL)&&(identical(other.routeKm, routeKm) || other.routeKm == routeKm)&&(identical(other.detourCostEur, detourCostEur) || other.detourCostEur == detourCostEur)&&(identical(other.litersToFill, litersToFill) || other.litersToFill == litersToFill));
}


@override
int get hashCode {
    return Object.hash(runtimeType,station,detourKm,pricePerL,routeKm,detourCostEur,litersToFill);
}

@override
String toString() {
    return 'TripStop(station: $station, detourKm: $detourKm, pricePerL: $pricePerL, routeKm: $routeKm, detourCostEur: $detourCostEur, litersToFill: $litersToFill)';
}


}

/// @nodoc
abstract mixin class _$TripStopCopyWith<$Res> implements $TripStopCopyWith<$Res> {
  factory _$TripStopCopyWith(_TripStop value, $Res Function(_TripStop) _then) = __$TripStopCopyWithImpl;
@override @useResult
$Res call({
 Station station, double detourKm, double pricePerL, double routeKm, double detourCostEur, double? litersToFill
});


@override $StationCopyWith<$Res> get station;

}
/// @nodoc
class __$TripStopCopyWithImpl<$Res>
    implements _$TripStopCopyWith<$Res> {
  __$TripStopCopyWithImpl(this._self, this._then);

  final _TripStop _self;
  final $Res Function(_TripStop) _then;

/// Create a copy of TripStop
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? station = null,Object? detourKm = null,Object? pricePerL = null,Object? routeKm = null,Object? detourCostEur = null,Object? litersToFill = freezed,}) {
  return _then(_TripStop(
station: null == station ? _self.station : station // ignore: cast_nullable_to_non_nullable
as Station,detourKm: null == detourKm ? _self.detourKm : detourKm // ignore: cast_nullable_to_non_nullable
as double,pricePerL: null == pricePerL ? _self.pricePerL : pricePerL // ignore: cast_nullable_to_non_nullable
as double,routeKm: null == routeKm ? _self.routeKm : routeKm // ignore: cast_nullable_to_non_nullable
as double,detourCostEur: null == detourCostEur ? _self.detourCostEur : detourCostEur // ignore: cast_nullable_to_non_nullable
as double,litersToFill: freezed == litersToFill ? _self.litersToFill : litersToFill // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

/// Create a copy of TripStop
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get station {
  
  return $StationCopyWith<$Res>(_self.station, (value) {
    return _then(_self.copyWith(station: value));
  });
}
}

/// @nodoc
mixin _$TripPlanState {

 LatLng? get departure; LatLng? get destination; String? get departureLabel; String? get destinationLabel; List<LatLng> get polyline; List<TripStop> get stops;/// Ordered mandatory refuel stops when the trip exceeds tank autonomy.
 List<TripStop> get refuelPlan; double? get distanceKm;/// Mean corridor price for the selected fuel — basis for the savings hint.
 double? get avgPriceCorridor; String? get bestStopId; String? get selectedStopId; double get tankLiters; bool get loading; TripPhase get phase; String? get error;
/// Create a copy of TripPlanState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripPlanStateCopyWith<TripPlanState> get copyWith => _$TripPlanStateCopyWithImpl<TripPlanState>(this as TripPlanState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TripPlanState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPlanState&&(identical(other.departure, _this.departure) || other.departure == _this.departure)&&(identical(other.destination, _this.destination) || other.destination == _this.destination)&&(identical(other.departureLabel, _this.departureLabel) || other.departureLabel == _this.departureLabel)&&(identical(other.destinationLabel, _this.destinationLabel) || other.destinationLabel == _this.destinationLabel)&&const DeepCollectionEquality().equals(other.polyline, _this.polyline)&&const DeepCollectionEquality().equals(other.stops, _this.stops)&&const DeepCollectionEquality().equals(other.refuelPlan, _this.refuelPlan)&&(identical(other.distanceKm, _this.distanceKm) || other.distanceKm == _this.distanceKm)&&(identical(other.avgPriceCorridor, _this.avgPriceCorridor) || other.avgPriceCorridor == _this.avgPriceCorridor)&&(identical(other.bestStopId, _this.bestStopId) || other.bestStopId == _this.bestStopId)&&(identical(other.selectedStopId, _this.selectedStopId) || other.selectedStopId == _this.selectedStopId)&&(identical(other.tankLiters, _this.tankLiters) || other.tankLiters == _this.tankLiters)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as TripPlanState;
  return Object.hash(runtimeType,_this.departure,_this.destination,_this.departureLabel,_this.destinationLabel,const DeepCollectionEquality().hash(_this.polyline),const DeepCollectionEquality().hash(_this.stops),const DeepCollectionEquality().hash(_this.refuelPlan),_this.distanceKm,_this.avgPriceCorridor,_this.bestStopId,_this.selectedStopId,_this.tankLiters,_this.loading,_this.phase,_this.error);
}

@override
String toString() {
  final _this = this as TripPlanState;
  return 'TripPlanState(departure: ${_this.departure}, destination: ${_this.destination}, departureLabel: ${_this.departureLabel}, destinationLabel: ${_this.destinationLabel}, polyline: ${_this.polyline}, stops: ${_this.stops}, refuelPlan: ${_this.refuelPlan}, distanceKm: ${_this.distanceKm}, avgPriceCorridor: ${_this.avgPriceCorridor}, bestStopId: ${_this.bestStopId}, selectedStopId: ${_this.selectedStopId}, tankLiters: ${_this.tankLiters}, loading: ${_this.loading}, phase: ${_this.phase}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $TripPlanStateCopyWith<$Res>  {
  factory $TripPlanStateCopyWith(TripPlanState value, $Res Function(TripPlanState) _then) = _$TripPlanStateCopyWithImpl;
@useResult
$Res call({
 LatLng? departure, LatLng? destination, String? departureLabel, String? destinationLabel, List<LatLng> polyline, List<TripStop> stops, List<TripStop> refuelPlan, double? distanceKm, double? avgPriceCorridor, String? bestStopId, String? selectedStopId, double tankLiters, bool loading, TripPhase phase, String? error
});




}
/// @nodoc
class _$TripPlanStateCopyWithImpl<$Res>
    implements $TripPlanStateCopyWith<$Res> {
  _$TripPlanStateCopyWithImpl(this._self, this._then);

  final TripPlanState _self;
  final $Res Function(TripPlanState) _then;

/// Create a copy of TripPlanState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? departure = freezed,Object? destination = freezed,Object? departureLabel = freezed,Object? destinationLabel = freezed,Object? polyline = null,Object? stops = null,Object? refuelPlan = null,Object? distanceKm = freezed,Object? avgPriceCorridor = freezed,Object? bestStopId = freezed,Object? selectedStopId = freezed,Object? tankLiters = null,Object? loading = null,Object? phase = null,Object? error = freezed,}) {
  return _then(TripPlanState(
departure: freezed == departure ? _self.departure : departure // ignore: cast_nullable_to_non_nullable
as LatLng?,destination: freezed == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as LatLng?,departureLabel: freezed == departureLabel ? _self.departureLabel : departureLabel // ignore: cast_nullable_to_non_nullable
as String?,destinationLabel: freezed == destinationLabel ? _self.destinationLabel : destinationLabel // ignore: cast_nullable_to_non_nullable
as String?,polyline: null == polyline ? _self.polyline : polyline // ignore: cast_nullable_to_non_nullable
as List<LatLng>,stops: null == stops ? _self.stops : stops // ignore: cast_nullable_to_non_nullable
as List<TripStop>,refuelPlan: null == refuelPlan ? _self.refuelPlan : refuelPlan // ignore: cast_nullable_to_non_nullable
as List<TripStop>,distanceKm: freezed == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double?,avgPriceCorridor: freezed == avgPriceCorridor ? _self.avgPriceCorridor : avgPriceCorridor // ignore: cast_nullable_to_non_nullable
as double?,bestStopId: freezed == bestStopId ? _self.bestStopId : bestStopId // ignore: cast_nullable_to_non_nullable
as String?,selectedStopId: freezed == selectedStopId ? _self.selectedStopId : selectedStopId // ignore: cast_nullable_to_non_nullable
as String?,tankLiters: null == tankLiters ? _self.tankLiters : tankLiters // ignore: cast_nullable_to_non_nullable
as double,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as TripPhase,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TripPlanState].
extension TripPlanStatePatterns on TripPlanState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripPlanState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripPlanState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripPlanState value)  $default,){
final _that = this;
switch (_that) {
case _TripPlanState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripPlanState value)?  $default,){
final _that = this;
switch (_that) {
case _TripPlanState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LatLng? departure,  LatLng? destination,  String? departureLabel,  String? destinationLabel,  List<LatLng> polyline,  List<TripStop> stops,  List<TripStop> refuelPlan,  double? distanceKm,  double? avgPriceCorridor,  String? bestStopId,  String? selectedStopId,  double tankLiters,  bool loading,  TripPhase phase,  String? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripPlanState() when $default != null:
return $default(_that.departure,_that.destination,_that.departureLabel,_that.destinationLabel,_that.polyline,_that.stops,_that.refuelPlan,_that.distanceKm,_that.avgPriceCorridor,_that.bestStopId,_that.selectedStopId,_that.tankLiters,_that.loading,_that.phase,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LatLng? departure,  LatLng? destination,  String? departureLabel,  String? destinationLabel,  List<LatLng> polyline,  List<TripStop> stops,  List<TripStop> refuelPlan,  double? distanceKm,  double? avgPriceCorridor,  String? bestStopId,  String? selectedStopId,  double tankLiters,  bool loading,  TripPhase phase,  String? error)  $default,) {final _that = this;
switch (_that) {
case _TripPlanState():
return $default(_that.departure,_that.destination,_that.departureLabel,_that.destinationLabel,_that.polyline,_that.stops,_that.refuelPlan,_that.distanceKm,_that.avgPriceCorridor,_that.bestStopId,_that.selectedStopId,_that.tankLiters,_that.loading,_that.phase,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LatLng? departure,  LatLng? destination,  String? departureLabel,  String? destinationLabel,  List<LatLng> polyline,  List<TripStop> stops,  List<TripStop> refuelPlan,  double? distanceKm,  double? avgPriceCorridor,  String? bestStopId,  String? selectedStopId,  double tankLiters,  bool loading,  TripPhase phase,  String? error)?  $default,) {final _that = this;
switch (_that) {
case _TripPlanState() when $default != null:
return $default(_that.departure,_that.destination,_that.departureLabel,_that.destinationLabel,_that.polyline,_that.stops,_that.refuelPlan,_that.distanceKm,_that.avgPriceCorridor,_that.bestStopId,_that.selectedStopId,_that.tankLiters,_that.loading,_that.phase,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _TripPlanState extends TripPlanState {
  const _TripPlanState({this.departure, this.destination, this.departureLabel, this.destinationLabel,  List<LatLng> polyline = const <LatLng>[],  List<TripStop> stops = const <TripStop>[],  List<TripStop> refuelPlan = const <TripStop>[], this.distanceKm, this.avgPriceCorridor, this.bestStopId, this.selectedStopId, this.tankLiters = 50, this.loading = false, this.phase = TripPhase.idle, this.error}): _polyline = polyline,_stops = stops,_refuelPlan = refuelPlan,super._();
  

@override final  LatLng? departure;
@override final  LatLng? destination;
@override final  String? departureLabel;
@override final  String? destinationLabel;
 final  List<LatLng> _polyline;
@override@JsonKey() List<LatLng> get polyline {
  if (_polyline is EqualUnmodifiableListView) return _polyline;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_polyline);
}

 final  List<TripStop> _stops;
@override@JsonKey() List<TripStop> get stops {
  if (_stops is EqualUnmodifiableListView) return _stops;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stops);
}

/// Ordered mandatory refuel stops when the trip exceeds tank autonomy.
 final  List<TripStop> _refuelPlan;
/// Ordered mandatory refuel stops when the trip exceeds tank autonomy.
@override@JsonKey() List<TripStop> get refuelPlan {
  if (_refuelPlan is EqualUnmodifiableListView) return _refuelPlan;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_refuelPlan);
}

@override final  double? distanceKm;
/// Mean corridor price for the selected fuel — basis for the savings hint.
@override final  double? avgPriceCorridor;
@override final  String? bestStopId;
@override final  String? selectedStopId;
@override@JsonKey() final  double tankLiters;
@override@JsonKey() final  bool loading;
@override@JsonKey() final  TripPhase phase;
@override final  String? error;

/// Create a copy of TripPlanState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripPlanStateCopyWith<_TripPlanState> get copyWith => __$TripPlanStateCopyWithImpl<_TripPlanState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripPlanState&&(identical(other.departure, departure) || other.departure == departure)&&(identical(other.destination, destination) || other.destination == destination)&&(identical(other.departureLabel, departureLabel) || other.departureLabel == departureLabel)&&(identical(other.destinationLabel, destinationLabel) || other.destinationLabel == destinationLabel)&&const DeepCollectionEquality().equals(other.polyline, _polyline)&&const DeepCollectionEquality().equals(other.stops, _stops)&&const DeepCollectionEquality().equals(other.refuelPlan, _refuelPlan)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm)&&(identical(other.avgPriceCorridor, avgPriceCorridor) || other.avgPriceCorridor == avgPriceCorridor)&&(identical(other.bestStopId, bestStopId) || other.bestStopId == bestStopId)&&(identical(other.selectedStopId, selectedStopId) || other.selectedStopId == selectedStopId)&&(identical(other.tankLiters, tankLiters) || other.tankLiters == tankLiters)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,departure,destination,departureLabel,destinationLabel,const DeepCollectionEquality().hash(_polyline),const DeepCollectionEquality().hash(_stops),const DeepCollectionEquality().hash(_refuelPlan),distanceKm,avgPriceCorridor,bestStopId,selectedStopId,tankLiters,loading,phase,error);
}

@override
String toString() {
    return 'TripPlanState(departure: $departure, destination: $destination, departureLabel: $departureLabel, destinationLabel: $destinationLabel, polyline: $polyline, stops: $stops, refuelPlan: $refuelPlan, distanceKm: $distanceKm, avgPriceCorridor: $avgPriceCorridor, bestStopId: $bestStopId, selectedStopId: $selectedStopId, tankLiters: $tankLiters, loading: $loading, phase: $phase, error: $error)';
}


}

/// @nodoc
abstract mixin class _$TripPlanStateCopyWith<$Res> implements $TripPlanStateCopyWith<$Res> {
  factory _$TripPlanStateCopyWith(_TripPlanState value, $Res Function(_TripPlanState) _then) = __$TripPlanStateCopyWithImpl;
@override @useResult
$Res call({
 LatLng? departure, LatLng? destination, String? departureLabel, String? destinationLabel, List<LatLng> polyline, List<TripStop> stops, List<TripStop> refuelPlan, double? distanceKm, double? avgPriceCorridor, String? bestStopId, String? selectedStopId, double tankLiters, bool loading, TripPhase phase, String? error
});




}
/// @nodoc
class __$TripPlanStateCopyWithImpl<$Res>
    implements _$TripPlanStateCopyWith<$Res> {
  __$TripPlanStateCopyWithImpl(this._self, this._then);

  final _TripPlanState _self;
  final $Res Function(_TripPlanState) _then;

/// Create a copy of TripPlanState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? departure = freezed,Object? destination = freezed,Object? departureLabel = freezed,Object? destinationLabel = freezed,Object? polyline = null,Object? stops = null,Object? refuelPlan = null,Object? distanceKm = freezed,Object? avgPriceCorridor = freezed,Object? bestStopId = freezed,Object? selectedStopId = freezed,Object? tankLiters = null,Object? loading = null,Object? phase = null,Object? error = freezed,}) {
  return _then(_TripPlanState(
departure: freezed == departure ? _self.departure : departure // ignore: cast_nullable_to_non_nullable
as LatLng?,destination: freezed == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as LatLng?,departureLabel: freezed == departureLabel ? _self.departureLabel : departureLabel // ignore: cast_nullable_to_non_nullable
as String?,destinationLabel: freezed == destinationLabel ? _self.destinationLabel : destinationLabel // ignore: cast_nullable_to_non_nullable
as String?,polyline: null == polyline ? _self._polyline : polyline // ignore: cast_nullable_to_non_nullable
as List<LatLng>,stops: null == stops ? _self._stops : stops // ignore: cast_nullable_to_non_nullable
as List<TripStop>,refuelPlan: null == refuelPlan ? _self._refuelPlan : refuelPlan // ignore: cast_nullable_to_non_nullable
as List<TripStop>,distanceKm: freezed == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double?,avgPriceCorridor: freezed == avgPriceCorridor ? _self.avgPriceCorridor : avgPriceCorridor // ignore: cast_nullable_to_non_nullable
as double?,bestStopId: freezed == bestStopId ? _self.bestStopId : bestStopId // ignore: cast_nullable_to_non_nullable
as String?,selectedStopId: freezed == selectedStopId ? _self.selectedStopId : selectedStopId // ignore: cast_nullable_to_non_nullable
as String?,tankLiters: null == tankLiters ? _self.tankLiters : tankLiters // ignore: cast_nullable_to_non_nullable
as double,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as TripPhase,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
