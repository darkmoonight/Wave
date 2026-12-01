// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fm_station.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FmStation {

 int get frequencyKhz; String? get name; String? get rdsPi; String? get rdsPs; String? get radioBrowserUuid; String? get streamUrl;
/// Create a copy of FmStation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FmStationCopyWith<FmStation> get copyWith => _$FmStationCopyWithImpl<FmStation>(this as FmStation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FmStation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FmStation&&(identical(other.frequencyKhz, _this.frequencyKhz) || other.frequencyKhz == _this.frequencyKhz)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.rdsPi, _this.rdsPi) || other.rdsPi == _this.rdsPi)&&(identical(other.rdsPs, _this.rdsPs) || other.rdsPs == _this.rdsPs)&&(identical(other.radioBrowserUuid, _this.radioBrowserUuid) || other.radioBrowserUuid == _this.radioBrowserUuid)&&(identical(other.streamUrl, _this.streamUrl) || other.streamUrl == _this.streamUrl));
}


@override
int get hashCode {
  final _this = this as FmStation;
  return Object.hash(runtimeType,_this.frequencyKhz,_this.name,_this.rdsPi,_this.rdsPs,_this.radioBrowserUuid,_this.streamUrl);
}

@override
String toString() {
  final _this = this as FmStation;
  return 'FmStation(frequencyKhz: ${_this.frequencyKhz}, name: ${_this.name}, rdsPi: ${_this.rdsPi}, rdsPs: ${_this.rdsPs}, radioBrowserUuid: ${_this.radioBrowserUuid}, streamUrl: ${_this.streamUrl})';
}


}

/// @nodoc
abstract mixin class $FmStationCopyWith<$Res>  {
  factory $FmStationCopyWith(FmStation value, $Res Function(FmStation) _then) = _$FmStationCopyWithImpl;
@useResult
$Res call({
 int frequencyKhz, String? name, String? rdsPi, String? rdsPs, String? radioBrowserUuid, String? streamUrl
});




}
/// @nodoc
class _$FmStationCopyWithImpl<$Res>
    implements $FmStationCopyWith<$Res> {
  _$FmStationCopyWithImpl(this._self, this._then);

  final FmStation _self;
  final $Res Function(FmStation) _then;

/// Create a copy of FmStation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? frequencyKhz = null,Object? name = freezed,Object? rdsPi = freezed,Object? rdsPs = freezed,Object? radioBrowserUuid = freezed,Object? streamUrl = freezed,}) {
  return _then(FmStation(
frequencyKhz: null == frequencyKhz ? _self.frequencyKhz : frequencyKhz // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,rdsPi: freezed == rdsPi ? _self.rdsPi : rdsPi // ignore: cast_nullable_to_non_nullable
as String?,rdsPs: freezed == rdsPs ? _self.rdsPs : rdsPs // ignore: cast_nullable_to_non_nullable
as String?,radioBrowserUuid: freezed == radioBrowserUuid ? _self.radioBrowserUuid : radioBrowserUuid // ignore: cast_nullable_to_non_nullable
as String?,streamUrl: freezed == streamUrl ? _self.streamUrl : streamUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FmStation].
extension FmStationPatterns on FmStation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FmStation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FmStation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FmStation value)  $default,){
final _that = this;
switch (_that) {
case _FmStation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FmStation value)?  $default,){
final _that = this;
switch (_that) {
case _FmStation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int frequencyKhz,  String? name,  String? rdsPi,  String? rdsPs,  String? radioBrowserUuid,  String? streamUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FmStation() when $default != null:
return $default(_that.frequencyKhz,_that.name,_that.rdsPi,_that.rdsPs,_that.radioBrowserUuid,_that.streamUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int frequencyKhz,  String? name,  String? rdsPi,  String? rdsPs,  String? radioBrowserUuid,  String? streamUrl)  $default,) {final _that = this;
switch (_that) {
case _FmStation():
return $default(_that.frequencyKhz,_that.name,_that.rdsPi,_that.rdsPs,_that.radioBrowserUuid,_that.streamUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int frequencyKhz,  String? name,  String? rdsPi,  String? rdsPs,  String? radioBrowserUuid,  String? streamUrl)?  $default,) {final _that = this;
switch (_that) {
case _FmStation() when $default != null:
return $default(_that.frequencyKhz,_that.name,_that.rdsPi,_that.rdsPs,_that.radioBrowserUuid,_that.streamUrl);case _:
  return null;

}
}

}

/// @nodoc


class _FmStation extends FmStation {
  const _FmStation({required this.frequencyKhz, this.name, this.rdsPi, this.rdsPs, this.radioBrowserUuid, this.streamUrl}): super._();
  

@override final  int frequencyKhz;
@override final  String? name;
@override final  String? rdsPi;
@override final  String? rdsPs;
@override final  String? radioBrowserUuid;
@override final  String? streamUrl;

/// Create a copy of FmStation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FmStationCopyWith<_FmStation> get copyWith => __$FmStationCopyWithImpl<_FmStation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FmStation&&(identical(other.frequencyKhz, frequencyKhz) || other.frequencyKhz == frequencyKhz)&&(identical(other.name, name) || other.name == name)&&(identical(other.rdsPi, rdsPi) || other.rdsPi == rdsPi)&&(identical(other.rdsPs, rdsPs) || other.rdsPs == rdsPs)&&(identical(other.radioBrowserUuid, radioBrowserUuid) || other.radioBrowserUuid == radioBrowserUuid)&&(identical(other.streamUrl, streamUrl) || other.streamUrl == streamUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,frequencyKhz,name,rdsPi,rdsPs,radioBrowserUuid,streamUrl);
}

@override
String toString() {
    return 'FmStation(frequencyKhz: $frequencyKhz, name: $name, rdsPi: $rdsPi, rdsPs: $rdsPs, radioBrowserUuid: $radioBrowserUuid, streamUrl: $streamUrl)';
}


}

/// @nodoc
abstract mixin class _$FmStationCopyWith<$Res> implements $FmStationCopyWith<$Res> {
  factory _$FmStationCopyWith(_FmStation value, $Res Function(_FmStation) _then) = __$FmStationCopyWithImpl;
@override @useResult
$Res call({
 int frequencyKhz, String? name, String? rdsPi, String? rdsPs, String? radioBrowserUuid, String? streamUrl
});




}
/// @nodoc
class __$FmStationCopyWithImpl<$Res>
    implements _$FmStationCopyWith<$Res> {
  __$FmStationCopyWithImpl(this._self, this._then);

  final _FmStation _self;
  final $Res Function(_FmStation) _then;

/// Create a copy of FmStation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? frequencyKhz = null,Object? name = freezed,Object? rdsPi = freezed,Object? rdsPs = freezed,Object? radioBrowserUuid = freezed,Object? streamUrl = freezed,}) {
  return _then(_FmStation(
frequencyKhz: null == frequencyKhz ? _self.frequencyKhz : frequencyKhz // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,rdsPi: freezed == rdsPi ? _self.rdsPi : rdsPi // ignore: cast_nullable_to_non_nullable
as String?,rdsPs: freezed == rdsPs ? _self.rdsPs : rdsPs // ignore: cast_nullable_to_non_nullable
as String?,radioBrowserUuid: freezed == radioBrowserUuid ? _self.radioBrowserUuid : radioBrowserUuid // ignore: cast_nullable_to_non_nullable
as String?,streamUrl: freezed == streamUrl ? _self.streamUrl : streamUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
