// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Profile {

 String get id; String get displayName; String? get avatarPath; int? get hometownCityId; int? get hometownDistrictId; int? get residenceCityId; int? get residenceDistrictId; String? get bio; bool get showHometown;
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCopyWith<Profile> get copyWith => _$ProfileCopyWithImpl<Profile>(this as Profile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Profile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.avatarPath, _this.avatarPath) || other.avatarPath == _this.avatarPath)&&(identical(other.hometownCityId, _this.hometownCityId) || other.hometownCityId == _this.hometownCityId)&&(identical(other.hometownDistrictId, _this.hometownDistrictId) || other.hometownDistrictId == _this.hometownDistrictId)&&(identical(other.residenceCityId, _this.residenceCityId) || other.residenceCityId == _this.residenceCityId)&&(identical(other.residenceDistrictId, _this.residenceDistrictId) || other.residenceDistrictId == _this.residenceDistrictId)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.showHometown, _this.showHometown) || other.showHometown == _this.showHometown));
}


@override
int get hashCode {
  final _this = this as Profile;
  return Object.hash(runtimeType,_this.id,_this.displayName,_this.avatarPath,_this.hometownCityId,_this.hometownDistrictId,_this.residenceCityId,_this.residenceDistrictId,_this.bio,_this.showHometown);
}

@override
String toString() {
  final _this = this as Profile;
  return 'Profile(id: ${_this.id}, displayName: ${_this.displayName}, avatarPath: ${_this.avatarPath}, hometownCityId: ${_this.hometownCityId}, hometownDistrictId: ${_this.hometownDistrictId}, residenceCityId: ${_this.residenceCityId}, residenceDistrictId: ${_this.residenceDistrictId}, bio: ${_this.bio}, showHometown: ${_this.showHometown})';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 String id, String displayName, String? avatarPath, int? hometownCityId, int? hometownDistrictId, int? residenceCityId, int? residenceDistrictId, String? bio, bool showHometown
});




}
/// @nodoc
class _$ProfileCopyWithImpl<$Res>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._self, this._then);

  final Profile _self;
  final $Res Function(Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayName = null,Object? avatarPath = freezed,Object? hometownCityId = freezed,Object? hometownDistrictId = freezed,Object? residenceCityId = freezed,Object? residenceDistrictId = freezed,Object? bio = freezed,Object? showHometown = null,}) {
  return _then(Profile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,avatarPath: freezed == avatarPath ? _self.avatarPath : avatarPath // ignore: cast_nullable_to_non_nullable
as String?,hometownCityId: freezed == hometownCityId ? _self.hometownCityId : hometownCityId // ignore: cast_nullable_to_non_nullable
as int?,hometownDistrictId: freezed == hometownDistrictId ? _self.hometownDistrictId : hometownDistrictId // ignore: cast_nullable_to_non_nullable
as int?,residenceCityId: freezed == residenceCityId ? _self.residenceCityId : residenceCityId // ignore: cast_nullable_to_non_nullable
as int?,residenceDistrictId: freezed == residenceDistrictId ? _self.residenceDistrictId : residenceDistrictId // ignore: cast_nullable_to_non_nullable
as int?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,showHometown: null == showHometown ? _self.showHometown : showHometown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Profile].
extension ProfilePatterns on Profile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Profile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Profile value)  $default,){
final _that = this;
switch (_that) {
case _Profile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Profile value)?  $default,){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String displayName,  String? avatarPath,  int? hometownCityId,  int? hometownDistrictId,  int? residenceCityId,  int? residenceDistrictId,  String? bio,  bool showHometown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.id,_that.displayName,_that.avatarPath,_that.hometownCityId,_that.hometownDistrictId,_that.residenceCityId,_that.residenceDistrictId,_that.bio,_that.showHometown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String displayName,  String? avatarPath,  int? hometownCityId,  int? hometownDistrictId,  int? residenceCityId,  int? residenceDistrictId,  String? bio,  bool showHometown)  $default,) {final _that = this;
switch (_that) {
case _Profile():
return $default(_that.id,_that.displayName,_that.avatarPath,_that.hometownCityId,_that.hometownDistrictId,_that.residenceCityId,_that.residenceDistrictId,_that.bio,_that.showHometown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String displayName,  String? avatarPath,  int? hometownCityId,  int? hometownDistrictId,  int? residenceCityId,  int? residenceDistrictId,  String? bio,  bool showHometown)?  $default,) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.id,_that.displayName,_that.avatarPath,_that.hometownCityId,_that.hometownDistrictId,_that.residenceCityId,_that.residenceDistrictId,_that.bio,_that.showHometown);case _:
  return null;

}
}

}

/// @nodoc


class _Profile implements Profile {
  const _Profile({required this.id, required this.displayName, this.avatarPath, this.hometownCityId, this.hometownDistrictId, this.residenceCityId, this.residenceDistrictId, this.bio, this.showHometown = false});
  

@override final  String id;
@override final  String displayName;
@override final  String? avatarPath;
@override final  int? hometownCityId;
@override final  int? hometownDistrictId;
@override final  int? residenceCityId;
@override final  int? residenceDistrictId;
@override final  String? bio;
@override@JsonKey() final  bool showHometown;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileCopyWith<_Profile> get copyWith => __$ProfileCopyWithImpl<_Profile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.avatarPath, avatarPath) || other.avatarPath == avatarPath)&&(identical(other.hometownCityId, hometownCityId) || other.hometownCityId == hometownCityId)&&(identical(other.hometownDistrictId, hometownDistrictId) || other.hometownDistrictId == hometownDistrictId)&&(identical(other.residenceCityId, residenceCityId) || other.residenceCityId == residenceCityId)&&(identical(other.residenceDistrictId, residenceDistrictId) || other.residenceDistrictId == residenceDistrictId)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.showHometown, showHometown) || other.showHometown == showHometown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,displayName,avatarPath,hometownCityId,hometownDistrictId,residenceCityId,residenceDistrictId,bio,showHometown);
}

@override
String toString() {
    return 'Profile(id: $id, displayName: $displayName, avatarPath: $avatarPath, hometownCityId: $hometownCityId, hometownDistrictId: $hometownDistrictId, residenceCityId: $residenceCityId, residenceDistrictId: $residenceDistrictId, bio: $bio, showHometown: $showHometown)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String displayName, String? avatarPath, int? hometownCityId, int? hometownDistrictId, int? residenceCityId, int? residenceDistrictId, String? bio, bool showHometown
});




}
/// @nodoc
class __$ProfileCopyWithImpl<$Res>
    implements _$ProfileCopyWith<$Res> {
  __$ProfileCopyWithImpl(this._self, this._then);

  final _Profile _self;
  final $Res Function(_Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? displayName = null,Object? avatarPath = freezed,Object? hometownCityId = freezed,Object? hometownDistrictId = freezed,Object? residenceCityId = freezed,Object? residenceDistrictId = freezed,Object? bio = freezed,Object? showHometown = null,}) {
  return _then(_Profile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,avatarPath: freezed == avatarPath ? _self.avatarPath : avatarPath // ignore: cast_nullable_to_non_nullable
as String?,hometownCityId: freezed == hometownCityId ? _self.hometownCityId : hometownCityId // ignore: cast_nullable_to_non_nullable
as int?,hometownDistrictId: freezed == hometownDistrictId ? _self.hometownDistrictId : hometownDistrictId // ignore: cast_nullable_to_non_nullable
as int?,residenceCityId: freezed == residenceCityId ? _self.residenceCityId : residenceCityId // ignore: cast_nullable_to_non_nullable
as int?,residenceDistrictId: freezed == residenceDistrictId ? _self.residenceDistrictId : residenceDistrictId // ignore: cast_nullable_to_non_nullable
as int?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,showHometown: null == showHometown ? _self.showHometown : showHometown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
