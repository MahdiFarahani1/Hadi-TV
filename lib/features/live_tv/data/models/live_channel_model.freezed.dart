// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_channel_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LiveChannelModel {

 int get id;@JsonKey(name: 'title') String get channelName;@JsonKey(name: 'live_url1') String get liveUrl1;@JsonKey(name: 'live_url2') String get liveUrl2;@JsonKey(name: 'live_url3') String get liveUrl3;@JsonKey(name: 'live_url4') String get liveUrl4; String get logoUrl; String get currentProgram; String get upcomingProgram;@JsonKey(name: 'lang') String get languageCode; String get languageName;
/// Create a copy of LiveChannelModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveChannelModelCopyWith<LiveChannelModel> get copyWith => _$LiveChannelModelCopyWithImpl<LiveChannelModel>(this as LiveChannelModel, _$identity);

  /// Serializes this LiveChannelModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LiveChannelModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveChannelModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.channelName, _this.channelName) || other.channelName == _this.channelName)&&(identical(other.liveUrl1, _this.liveUrl1) || other.liveUrl1 == _this.liveUrl1)&&(identical(other.liveUrl2, _this.liveUrl2) || other.liveUrl2 == _this.liveUrl2)&&(identical(other.liveUrl3, _this.liveUrl3) || other.liveUrl3 == _this.liveUrl3)&&(identical(other.liveUrl4, _this.liveUrl4) || other.liveUrl4 == _this.liveUrl4)&&(identical(other.logoUrl, _this.logoUrl) || other.logoUrl == _this.logoUrl)&&(identical(other.currentProgram, _this.currentProgram) || other.currentProgram == _this.currentProgram)&&(identical(other.upcomingProgram, _this.upcomingProgram) || other.upcomingProgram == _this.upcomingProgram)&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode)&&(identical(other.languageName, _this.languageName) || other.languageName == _this.languageName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LiveChannelModel;
  return Object.hash(runtimeType,_this.id,_this.channelName,_this.liveUrl1,_this.liveUrl2,_this.liveUrl3,_this.liveUrl4,_this.logoUrl,_this.currentProgram,_this.upcomingProgram,_this.languageCode,_this.languageName);
}

@override
String toString() {
  final _this = this as LiveChannelModel;
  return 'LiveChannelModel(id: ${_this.id}, channelName: ${_this.channelName}, liveUrl1: ${_this.liveUrl1}, liveUrl2: ${_this.liveUrl2}, liveUrl3: ${_this.liveUrl3}, liveUrl4: ${_this.liveUrl4}, logoUrl: ${_this.logoUrl}, currentProgram: ${_this.currentProgram}, upcomingProgram: ${_this.upcomingProgram}, languageCode: ${_this.languageCode}, languageName: ${_this.languageName})';
}


}

/// @nodoc
abstract mixin class $LiveChannelModelCopyWith<$Res>  {
  factory $LiveChannelModelCopyWith(LiveChannelModel value, $Res Function(LiveChannelModel) _then) = _$LiveChannelModelCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'title') String channelName,@JsonKey(name: 'live_url1') String liveUrl1,@JsonKey(name: 'live_url2') String liveUrl2,@JsonKey(name: 'live_url3') String liveUrl3,@JsonKey(name: 'live_url4') String liveUrl4, String logoUrl, String currentProgram, String upcomingProgram,@JsonKey(name: 'lang') String languageCode, String languageName
});




}
/// @nodoc
class _$LiveChannelModelCopyWithImpl<$Res>
    implements $LiveChannelModelCopyWith<$Res> {
  _$LiveChannelModelCopyWithImpl(this._self, this._then);

  final LiveChannelModel _self;
  final $Res Function(LiveChannelModel) _then;

/// Create a copy of LiveChannelModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? channelName = null,Object? liveUrl1 = null,Object? liveUrl2 = null,Object? liveUrl3 = null,Object? liveUrl4 = null,Object? logoUrl = null,Object? currentProgram = null,Object? upcomingProgram = null,Object? languageCode = null,Object? languageName = null,}) {
  return _then(LiveChannelModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,channelName: null == channelName ? _self.channelName : channelName // ignore: cast_nullable_to_non_nullable
as String,liveUrl1: null == liveUrl1 ? _self.liveUrl1 : liveUrl1 // ignore: cast_nullable_to_non_nullable
as String,liveUrl2: null == liveUrl2 ? _self.liveUrl2 : liveUrl2 // ignore: cast_nullable_to_non_nullable
as String,liveUrl3: null == liveUrl3 ? _self.liveUrl3 : liveUrl3 // ignore: cast_nullable_to_non_nullable
as String,liveUrl4: null == liveUrl4 ? _self.liveUrl4 : liveUrl4 // ignore: cast_nullable_to_non_nullable
as String,logoUrl: null == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String,currentProgram: null == currentProgram ? _self.currentProgram : currentProgram // ignore: cast_nullable_to_non_nullable
as String,upcomingProgram: null == upcomingProgram ? _self.upcomingProgram : upcomingProgram // ignore: cast_nullable_to_non_nullable
as String,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,languageName: null == languageName ? _self.languageName : languageName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveChannelModel].
extension LiveChannelModelPatterns on LiveChannelModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveChannelModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveChannelModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveChannelModel value)  $default,){
final _that = this;
switch (_that) {
case _LiveChannelModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveChannelModel value)?  $default,){
final _that = this;
switch (_that) {
case _LiveChannelModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'title')  String channelName, @JsonKey(name: 'live_url1')  String liveUrl1, @JsonKey(name: 'live_url2')  String liveUrl2, @JsonKey(name: 'live_url3')  String liveUrl3, @JsonKey(name: 'live_url4')  String liveUrl4,  String logoUrl,  String currentProgram,  String upcomingProgram, @JsonKey(name: 'lang')  String languageCode,  String languageName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveChannelModel() when $default != null:
return $default(_that.id,_that.channelName,_that.liveUrl1,_that.liveUrl2,_that.liveUrl3,_that.liveUrl4,_that.logoUrl,_that.currentProgram,_that.upcomingProgram,_that.languageCode,_that.languageName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'title')  String channelName, @JsonKey(name: 'live_url1')  String liveUrl1, @JsonKey(name: 'live_url2')  String liveUrl2, @JsonKey(name: 'live_url3')  String liveUrl3, @JsonKey(name: 'live_url4')  String liveUrl4,  String logoUrl,  String currentProgram,  String upcomingProgram, @JsonKey(name: 'lang')  String languageCode,  String languageName)  $default,) {final _that = this;
switch (_that) {
case _LiveChannelModel():
return $default(_that.id,_that.channelName,_that.liveUrl1,_that.liveUrl2,_that.liveUrl3,_that.liveUrl4,_that.logoUrl,_that.currentProgram,_that.upcomingProgram,_that.languageCode,_that.languageName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'title')  String channelName, @JsonKey(name: 'live_url1')  String liveUrl1, @JsonKey(name: 'live_url2')  String liveUrl2, @JsonKey(name: 'live_url3')  String liveUrl3, @JsonKey(name: 'live_url4')  String liveUrl4,  String logoUrl,  String currentProgram,  String upcomingProgram, @JsonKey(name: 'lang')  String languageCode,  String languageName)?  $default,) {final _that = this;
switch (_that) {
case _LiveChannelModel() when $default != null:
return $default(_that.id,_that.channelName,_that.liveUrl1,_that.liveUrl2,_that.liveUrl3,_that.liveUrl4,_that.logoUrl,_that.currentProgram,_that.upcomingProgram,_that.languageCode,_that.languageName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LiveChannelModel extends LiveChannelModel {
  const _LiveChannelModel({required this.id, @JsonKey(name: 'title') required this.channelName, @JsonKey(name: 'live_url1') this.liveUrl1 = '', @JsonKey(name: 'live_url2') this.liveUrl2 = '', @JsonKey(name: 'live_url3') this.liveUrl3 = '', @JsonKey(name: 'live_url4') this.liveUrl4 = '', this.logoUrl = '', this.currentProgram = '', this.upcomingProgram = '', @JsonKey(name: 'lang') this.languageCode = '', this.languageName = ''}): super._();
  factory _LiveChannelModel.fromJson(Map<String, dynamic> json) => _$LiveChannelModelFromJson(json);

@override final  int id;
@override@JsonKey(name: 'title') final  String channelName;
@override@JsonKey(name: 'live_url1') final  String liveUrl1;
@override@JsonKey(name: 'live_url2') final  String liveUrl2;
@override@JsonKey(name: 'live_url3') final  String liveUrl3;
@override@JsonKey(name: 'live_url4') final  String liveUrl4;
@override@JsonKey() final  String logoUrl;
@override@JsonKey() final  String currentProgram;
@override@JsonKey() final  String upcomingProgram;
@override@JsonKey(name: 'lang') final  String languageCode;
@override@JsonKey() final  String languageName;

/// Create a copy of LiveChannelModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveChannelModelCopyWith<_LiveChannelModel> get copyWith => __$LiveChannelModelCopyWithImpl<_LiveChannelModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LiveChannelModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveChannelModel&&(identical(other.id, id) || other.id == id)&&(identical(other.channelName, channelName) || other.channelName == channelName)&&(identical(other.liveUrl1, liveUrl1) || other.liveUrl1 == liveUrl1)&&(identical(other.liveUrl2, liveUrl2) || other.liveUrl2 == liveUrl2)&&(identical(other.liveUrl3, liveUrl3) || other.liveUrl3 == liveUrl3)&&(identical(other.liveUrl4, liveUrl4) || other.liveUrl4 == liveUrl4)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.currentProgram, currentProgram) || other.currentProgram == currentProgram)&&(identical(other.upcomingProgram, upcomingProgram) || other.upcomingProgram == upcomingProgram)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.languageName, languageName) || other.languageName == languageName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,channelName,liveUrl1,liveUrl2,liveUrl3,liveUrl4,logoUrl,currentProgram,upcomingProgram,languageCode,languageName);
}

@override
String toString() {
    return 'LiveChannelModel(id: $id, channelName: $channelName, liveUrl1: $liveUrl1, liveUrl2: $liveUrl2, liveUrl3: $liveUrl3, liveUrl4: $liveUrl4, logoUrl: $logoUrl, currentProgram: $currentProgram, upcomingProgram: $upcomingProgram, languageCode: $languageCode, languageName: $languageName)';
}


}

/// @nodoc
abstract mixin class _$LiveChannelModelCopyWith<$Res> implements $LiveChannelModelCopyWith<$Res> {
  factory _$LiveChannelModelCopyWith(_LiveChannelModel value, $Res Function(_LiveChannelModel) _then) = __$LiveChannelModelCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'title') String channelName,@JsonKey(name: 'live_url1') String liveUrl1,@JsonKey(name: 'live_url2') String liveUrl2,@JsonKey(name: 'live_url3') String liveUrl3,@JsonKey(name: 'live_url4') String liveUrl4, String logoUrl, String currentProgram, String upcomingProgram,@JsonKey(name: 'lang') String languageCode, String languageName
});




}
/// @nodoc
class __$LiveChannelModelCopyWithImpl<$Res>
    implements _$LiveChannelModelCopyWith<$Res> {
  __$LiveChannelModelCopyWithImpl(this._self, this._then);

  final _LiveChannelModel _self;
  final $Res Function(_LiveChannelModel) _then;

/// Create a copy of LiveChannelModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? channelName = null,Object? liveUrl1 = null,Object? liveUrl2 = null,Object? liveUrl3 = null,Object? liveUrl4 = null,Object? logoUrl = null,Object? currentProgram = null,Object? upcomingProgram = null,Object? languageCode = null,Object? languageName = null,}) {
  return _then(_LiveChannelModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,channelName: null == channelName ? _self.channelName : channelName // ignore: cast_nullable_to_non_nullable
as String,liveUrl1: null == liveUrl1 ? _self.liveUrl1 : liveUrl1 // ignore: cast_nullable_to_non_nullable
as String,liveUrl2: null == liveUrl2 ? _self.liveUrl2 : liveUrl2 // ignore: cast_nullable_to_non_nullable
as String,liveUrl3: null == liveUrl3 ? _self.liveUrl3 : liveUrl3 // ignore: cast_nullable_to_non_nullable
as String,liveUrl4: null == liveUrl4 ? _self.liveUrl4 : liveUrl4 // ignore: cast_nullable_to_non_nullable
as String,logoUrl: null == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String,currentProgram: null == currentProgram ? _self.currentProgram : currentProgram // ignore: cast_nullable_to_non_nullable
as String,upcomingProgram: null == upcomingProgram ? _self.upcomingProgram : upcomingProgram // ignore: cast_nullable_to_non_nullable
as String,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,languageName: null == languageName ? _self.languageName : languageName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
