// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'radio_station.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RadioStation {

 String get uuid; String get name; String get url; String? get homepage; String? get favicon; String? get country; String? get countryCode; String? get language; String? get tags; String? get codec; int? get bitrate; double? get geoLat; double? get geoLon; int? get clickCount; int? get votes;
/// Create a copy of RadioStation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RadioStationCopyWith<RadioStation> get copyWith => _$RadioStationCopyWithImpl<RadioStation>(this as RadioStation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RadioStation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RadioStation&&(identical(other.uuid, _this.uuid) || other.uuid == _this.uuid)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.homepage, _this.homepage) || other.homepage == _this.homepage)&&(identical(other.favicon, _this.favicon) || other.favicon == _this.favicon)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.countryCode, _this.countryCode) || other.countryCode == _this.countryCode)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.tags, _this.tags) || other.tags == _this.tags)&&(identical(other.codec, _this.codec) || other.codec == _this.codec)&&(identical(other.bitrate, _this.bitrate) || other.bitrate == _this.bitrate)&&(identical(other.geoLat, _this.geoLat) || other.geoLat == _this.geoLat)&&(identical(other.geoLon, _this.geoLon) || other.geoLon == _this.geoLon)&&(identical(other.clickCount, _this.clickCount) || other.clickCount == _this.clickCount)&&(identical(other.votes, _this.votes) || other.votes == _this.votes));
}


@override
int get hashCode {
  final _this = this as RadioStation;
  return Object.hash(runtimeType,_this.uuid,_this.name,_this.url,_this.homepage,_this.favicon,_this.country,_this.countryCode,_this.language,_this.tags,_this.codec,_this.bitrate,_this.geoLat,_this.geoLon,_this.clickCount,_this.votes);
}

@override
String toString() {
  final _this = this as RadioStation;
  return 'RadioStation(uuid: ${_this.uuid}, name: ${_this.name}, url: ${_this.url}, homepage: ${_this.homepage}, favicon: ${_this.favicon}, country: ${_this.country}, countryCode: ${_this.countryCode}, language: ${_this.language}, tags: ${_this.tags}, codec: ${_this.codec}, bitrate: ${_this.bitrate}, geoLat: ${_this.geoLat}, geoLon: ${_this.geoLon}, clickCount: ${_this.clickCount}, votes: ${_this.votes})';
}


}

/// @nodoc
abstract mixin class $RadioStationCopyWith<$Res>  {
  factory $RadioStationCopyWith(RadioStation value, $Res Function(RadioStation) _then) = _$RadioStationCopyWithImpl;
@useResult
$Res call({
 String uuid, String name, String url, String? homepage, String? favicon, String? country, String? countryCode, String? language, String? tags, String? codec, int? bitrate, double? geoLat, double? geoLon, int? clickCount, int? votes
});




}
/// @nodoc
class _$RadioStationCopyWithImpl<$Res>
    implements $RadioStationCopyWith<$Res> {
  _$RadioStationCopyWithImpl(this._self, this._then);

  final RadioStation _self;
  final $Res Function(RadioStation) _then;

/// Create a copy of RadioStation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uuid = null,Object? name = null,Object? url = null,Object? homepage = freezed,Object? favicon = freezed,Object? country = freezed,Object? countryCode = freezed,Object? language = freezed,Object? tags = freezed,Object? codec = freezed,Object? bitrate = freezed,Object? geoLat = freezed,Object? geoLon = freezed,Object? clickCount = freezed,Object? votes = freezed,}) {
  return _then(RadioStation(
uuid: null == uuid ? _self.uuid : uuid // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,homepage: freezed == homepage ? _self.homepage : homepage // ignore: cast_nullable_to_non_nullable
as String?,favicon: freezed == favicon ? _self.favicon : favicon // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,tags: freezed == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as String?,codec: freezed == codec ? _self.codec : codec // ignore: cast_nullable_to_non_nullable
as String?,bitrate: freezed == bitrate ? _self.bitrate : bitrate // ignore: cast_nullable_to_non_nullable
as int?,geoLat: freezed == geoLat ? _self.geoLat : geoLat // ignore: cast_nullable_to_non_nullable
as double?,geoLon: freezed == geoLon ? _self.geoLon : geoLon // ignore: cast_nullable_to_non_nullable
as double?,clickCount: freezed == clickCount ? _self.clickCount : clickCount // ignore: cast_nullable_to_non_nullable
as int?,votes: freezed == votes ? _self.votes : votes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [RadioStation].
extension RadioStationPatterns on RadioStation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RadioStation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RadioStation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RadioStation value)  $default,){
final _that = this;
switch (_that) {
case _RadioStation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RadioStation value)?  $default,){
final _that = this;
switch (_that) {
case _RadioStation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uuid,  String name,  String url,  String? homepage,  String? favicon,  String? country,  String? countryCode,  String? language,  String? tags,  String? codec,  int? bitrate,  double? geoLat,  double? geoLon,  int? clickCount,  int? votes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RadioStation() when $default != null:
return $default(_that.uuid,_that.name,_that.url,_that.homepage,_that.favicon,_that.country,_that.countryCode,_that.language,_that.tags,_that.codec,_that.bitrate,_that.geoLat,_that.geoLon,_that.clickCount,_that.votes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uuid,  String name,  String url,  String? homepage,  String? favicon,  String? country,  String? countryCode,  String? language,  String? tags,  String? codec,  int? bitrate,  double? geoLat,  double? geoLon,  int? clickCount,  int? votes)  $default,) {final _that = this;
switch (_that) {
case _RadioStation():
return $default(_that.uuid,_that.name,_that.url,_that.homepage,_that.favicon,_that.country,_that.countryCode,_that.language,_that.tags,_that.codec,_that.bitrate,_that.geoLat,_that.geoLon,_that.clickCount,_that.votes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uuid,  String name,  String url,  String? homepage,  String? favicon,  String? country,  String? countryCode,  String? language,  String? tags,  String? codec,  int? bitrate,  double? geoLat,  double? geoLon,  int? clickCount,  int? votes)?  $default,) {final _that = this;
switch (_that) {
case _RadioStation() when $default != null:
return $default(_that.uuid,_that.name,_that.url,_that.homepage,_that.favicon,_that.country,_that.countryCode,_that.language,_that.tags,_that.codec,_that.bitrate,_that.geoLat,_that.geoLon,_that.clickCount,_that.votes);case _:
  return null;

}
}

}

/// @nodoc


class _RadioStation extends RadioStation {
  const _RadioStation({required this.uuid, required this.name, required this.url, this.homepage, this.favicon, this.country, this.countryCode, this.language, this.tags, this.codec, this.bitrate, this.geoLat, this.geoLon, this.clickCount, this.votes}): super._();
  

@override final  String uuid;
@override final  String name;
@override final  String url;
@override final  String? homepage;
@override final  String? favicon;
@override final  String? country;
@override final  String? countryCode;
@override final  String? language;
@override final  String? tags;
@override final  String? codec;
@override final  int? bitrate;
@override final  double? geoLat;
@override final  double? geoLon;
@override final  int? clickCount;
@override final  int? votes;

/// Create a copy of RadioStation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RadioStationCopyWith<_RadioStation> get copyWith => __$RadioStationCopyWithImpl<_RadioStation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RadioStation&&(identical(other.uuid, uuid) || other.uuid == uuid)&&(identical(other.name, name) || other.name == name)&&(identical(other.url, url) || other.url == url)&&(identical(other.homepage, homepage) || other.homepage == homepage)&&(identical(other.favicon, favicon) || other.favicon == favicon)&&(identical(other.country, country) || other.country == country)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.language, language) || other.language == language)&&(identical(other.tags, tags) || other.tags == tags)&&(identical(other.codec, codec) || other.codec == codec)&&(identical(other.bitrate, bitrate) || other.bitrate == bitrate)&&(identical(other.geoLat, geoLat) || other.geoLat == geoLat)&&(identical(other.geoLon, geoLon) || other.geoLon == geoLon)&&(identical(other.clickCount, clickCount) || other.clickCount == clickCount)&&(identical(other.votes, votes) || other.votes == votes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uuid,name,url,homepage,favicon,country,countryCode,language,tags,codec,bitrate,geoLat,geoLon,clickCount,votes);
}

@override
String toString() {
    return 'RadioStation(uuid: $uuid, name: $name, url: $url, homepage: $homepage, favicon: $favicon, country: $country, countryCode: $countryCode, language: $language, tags: $tags, codec: $codec, bitrate: $bitrate, geoLat: $geoLat, geoLon: $geoLon, clickCount: $clickCount, votes: $votes)';
}


}

/// @nodoc
abstract mixin class _$RadioStationCopyWith<$Res> implements $RadioStationCopyWith<$Res> {
  factory _$RadioStationCopyWith(_RadioStation value, $Res Function(_RadioStation) _then) = __$RadioStationCopyWithImpl;
@override @useResult
$Res call({
 String uuid, String name, String url, String? homepage, String? favicon, String? country, String? countryCode, String? language, String? tags, String? codec, int? bitrate, double? geoLat, double? geoLon, int? clickCount, int? votes
});




}
/// @nodoc
class __$RadioStationCopyWithImpl<$Res>
    implements _$RadioStationCopyWith<$Res> {
  __$RadioStationCopyWithImpl(this._self, this._then);

  final _RadioStation _self;
  final $Res Function(_RadioStation) _then;

/// Create a copy of RadioStation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uuid = null,Object? name = null,Object? url = null,Object? homepage = freezed,Object? favicon = freezed,Object? country = freezed,Object? countryCode = freezed,Object? language = freezed,Object? tags = freezed,Object? codec = freezed,Object? bitrate = freezed,Object? geoLat = freezed,Object? geoLon = freezed,Object? clickCount = freezed,Object? votes = freezed,}) {
  return _then(_RadioStation(
uuid: null == uuid ? _self.uuid : uuid // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,homepage: freezed == homepage ? _self.homepage : homepage // ignore: cast_nullable_to_non_nullable
as String?,favicon: freezed == favicon ? _self.favicon : favicon // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,tags: freezed == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as String?,codec: freezed == codec ? _self.codec : codec // ignore: cast_nullable_to_non_nullable
as String?,bitrate: freezed == bitrate ? _self.bitrate : bitrate // ignore: cast_nullable_to_non_nullable
as int?,geoLat: freezed == geoLat ? _self.geoLat : geoLat // ignore: cast_nullable_to_non_nullable
as double?,geoLon: freezed == geoLon ? _self.geoLon : geoLon // ignore: cast_nullable_to_non_nullable
as double?,clickCount: freezed == clickCount ? _self.clickCount : clickCount // ignore: cast_nullable_to_non_nullable
as int?,votes: freezed == votes ? _self.votes : votes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
