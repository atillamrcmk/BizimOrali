// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'managed_business.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MyBusiness {

 String get id; String get name; String get categoryName; String get categoryIcon; String get categoryColor; String? get city; String? get district; BusinessStatus get status; VerificationStatus get verification; String? get moderationNote; double get averageRating; int get reviewCount;
/// Create a copy of MyBusiness
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyBusinessCopyWith<MyBusiness> get copyWith => _$MyBusinessCopyWithImpl<MyBusiness>(this as MyBusiness, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyBusiness;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyBusiness&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.categoryName, _this.categoryName) || other.categoryName == _this.categoryName)&&(identical(other.categoryIcon, _this.categoryIcon) || other.categoryIcon == _this.categoryIcon)&&(identical(other.categoryColor, _this.categoryColor) || other.categoryColor == _this.categoryColor)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.verification, _this.verification) || other.verification == _this.verification)&&(identical(other.moderationNote, _this.moderationNote) || other.moderationNote == _this.moderationNote)&&(identical(other.averageRating, _this.averageRating) || other.averageRating == _this.averageRating)&&(identical(other.reviewCount, _this.reviewCount) || other.reviewCount == _this.reviewCount));
}


@override
int get hashCode {
  final _this = this as MyBusiness;
  return Object.hash(runtimeType,_this.id,_this.name,_this.categoryName,_this.categoryIcon,_this.categoryColor,_this.city,_this.district,_this.status,_this.verification,_this.moderationNote,_this.averageRating,_this.reviewCount);
}

@override
String toString() {
  final _this = this as MyBusiness;
  return 'MyBusiness(id: ${_this.id}, name: ${_this.name}, categoryName: ${_this.categoryName}, categoryIcon: ${_this.categoryIcon}, categoryColor: ${_this.categoryColor}, city: ${_this.city}, district: ${_this.district}, status: ${_this.status}, verification: ${_this.verification}, moderationNote: ${_this.moderationNote}, averageRating: ${_this.averageRating}, reviewCount: ${_this.reviewCount})';
}


}

/// @nodoc
abstract mixin class $MyBusinessCopyWith<$Res>  {
  factory $MyBusinessCopyWith(MyBusiness value, $Res Function(MyBusiness) _then) = _$MyBusinessCopyWithImpl;
@useResult
$Res call({
 String id, String name, String categoryName, String categoryIcon, String categoryColor, String? city, String? district, BusinessStatus status, VerificationStatus verification, String? moderationNote, double averageRating, int reviewCount
});




}
/// @nodoc
class _$MyBusinessCopyWithImpl<$Res>
    implements $MyBusinessCopyWith<$Res> {
  _$MyBusinessCopyWithImpl(this._self, this._then);

  final MyBusiness _self;
  final $Res Function(MyBusiness) _then;

/// Create a copy of MyBusiness
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? categoryName = null,Object? categoryIcon = null,Object? categoryColor = null,Object? city = freezed,Object? district = freezed,Object? status = null,Object? verification = null,Object? moderationNote = freezed,Object? averageRating = null,Object? reviewCount = null,}) {
  return _then(MyBusiness(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,categoryIcon: null == categoryIcon ? _self.categoryIcon : categoryIcon // ignore: cast_nullable_to_non_nullable
as String,categoryColor: null == categoryColor ? _self.categoryColor : categoryColor // ignore: cast_nullable_to_non_nullable
as String,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BusinessStatus,verification: null == verification ? _self.verification : verification // ignore: cast_nullable_to_non_nullable
as VerificationStatus,moderationNote: freezed == moderationNote ? _self.moderationNote : moderationNote // ignore: cast_nullable_to_non_nullable
as String?,averageRating: null == averageRating ? _self.averageRating : averageRating // ignore: cast_nullable_to_non_nullable
as double,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MyBusiness].
extension MyBusinessPatterns on MyBusiness {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyBusiness value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyBusiness() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyBusiness value)  $default,){
final _that = this;
switch (_that) {
case _MyBusiness():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyBusiness value)?  $default,){
final _that = this;
switch (_that) {
case _MyBusiness() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String categoryName,  String categoryIcon,  String categoryColor,  String? city,  String? district,  BusinessStatus status,  VerificationStatus verification,  String? moderationNote,  double averageRating,  int reviewCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyBusiness() when $default != null:
return $default(_that.id,_that.name,_that.categoryName,_that.categoryIcon,_that.categoryColor,_that.city,_that.district,_that.status,_that.verification,_that.moderationNote,_that.averageRating,_that.reviewCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String categoryName,  String categoryIcon,  String categoryColor,  String? city,  String? district,  BusinessStatus status,  VerificationStatus verification,  String? moderationNote,  double averageRating,  int reviewCount)  $default,) {final _that = this;
switch (_that) {
case _MyBusiness():
return $default(_that.id,_that.name,_that.categoryName,_that.categoryIcon,_that.categoryColor,_that.city,_that.district,_that.status,_that.verification,_that.moderationNote,_that.averageRating,_that.reviewCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String categoryName,  String categoryIcon,  String categoryColor,  String? city,  String? district,  BusinessStatus status,  VerificationStatus verification,  String? moderationNote,  double averageRating,  int reviewCount)?  $default,) {final _that = this;
switch (_that) {
case _MyBusiness() when $default != null:
return $default(_that.id,_that.name,_that.categoryName,_that.categoryIcon,_that.categoryColor,_that.city,_that.district,_that.status,_that.verification,_that.moderationNote,_that.averageRating,_that.reviewCount);case _:
  return null;

}
}

}

/// @nodoc


class _MyBusiness implements MyBusiness {
  const _MyBusiness({required this.id, required this.name, required this.categoryName, required this.categoryIcon, required this.categoryColor, this.city, this.district, required this.status, required this.verification, this.moderationNote, this.averageRating = 0, this.reviewCount = 0});
  

@override final  String id;
@override final  String name;
@override final  String categoryName;
@override final  String categoryIcon;
@override final  String categoryColor;
@override final  String? city;
@override final  String? district;
@override final  BusinessStatus status;
@override final  VerificationStatus verification;
@override final  String? moderationNote;
@override@JsonKey() final  double averageRating;
@override@JsonKey() final  int reviewCount;

/// Create a copy of MyBusiness
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyBusinessCopyWith<_MyBusiness> get copyWith => __$MyBusinessCopyWithImpl<_MyBusiness>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyBusiness&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.categoryIcon, categoryIcon) || other.categoryIcon == categoryIcon)&&(identical(other.categoryColor, categoryColor) || other.categoryColor == categoryColor)&&(identical(other.city, city) || other.city == city)&&(identical(other.district, district) || other.district == district)&&(identical(other.status, status) || other.status == status)&&(identical(other.verification, verification) || other.verification == verification)&&(identical(other.moderationNote, moderationNote) || other.moderationNote == moderationNote)&&(identical(other.averageRating, averageRating) || other.averageRating == averageRating)&&(identical(other.reviewCount, reviewCount) || other.reviewCount == reviewCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,categoryName,categoryIcon,categoryColor,city,district,status,verification,moderationNote,averageRating,reviewCount);
}

@override
String toString() {
    return 'MyBusiness(id: $id, name: $name, categoryName: $categoryName, categoryIcon: $categoryIcon, categoryColor: $categoryColor, city: $city, district: $district, status: $status, verification: $verification, moderationNote: $moderationNote, averageRating: $averageRating, reviewCount: $reviewCount)';
}


}

/// @nodoc
abstract mixin class _$MyBusinessCopyWith<$Res> implements $MyBusinessCopyWith<$Res> {
  factory _$MyBusinessCopyWith(_MyBusiness value, $Res Function(_MyBusiness) _then) = __$MyBusinessCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String categoryName, String categoryIcon, String categoryColor, String? city, String? district, BusinessStatus status, VerificationStatus verification, String? moderationNote, double averageRating, int reviewCount
});




}
/// @nodoc
class __$MyBusinessCopyWithImpl<$Res>
    implements _$MyBusinessCopyWith<$Res> {
  __$MyBusinessCopyWithImpl(this._self, this._then);

  final _MyBusiness _self;
  final $Res Function(_MyBusiness) _then;

/// Create a copy of MyBusiness
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? categoryName = null,Object? categoryIcon = null,Object? categoryColor = null,Object? city = freezed,Object? district = freezed,Object? status = null,Object? verification = null,Object? moderationNote = freezed,Object? averageRating = null,Object? reviewCount = null,}) {
  return _then(_MyBusiness(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,categoryIcon: null == categoryIcon ? _self.categoryIcon : categoryIcon // ignore: cast_nullable_to_non_nullable
as String,categoryColor: null == categoryColor ? _self.categoryColor : categoryColor // ignore: cast_nullable_to_non_nullable
as String,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BusinessStatus,verification: null == verification ? _self.verification : verification // ignore: cast_nullable_to_non_nullable
as VerificationStatus,moderationNote: freezed == moderationNote ? _self.moderationNote : moderationNote // ignore: cast_nullable_to_non_nullable
as String?,averageRating: null == averageRating ? _self.averageRating : averageRating // ignore: cast_nullable_to_non_nullable
as double,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ManagedImage {

 String get id; BusinessImageKind get kind; String get thumbnailPath; String get storagePath;/// pending | approved | rejected
 String get moderation;
/// Create a copy of ManagedImage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManagedImageCopyWith<ManagedImage> get copyWith => _$ManagedImageCopyWithImpl<ManagedImage>(this as ManagedImage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ManagedImage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManagedImage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.thumbnailPath, _this.thumbnailPath) || other.thumbnailPath == _this.thumbnailPath)&&(identical(other.storagePath, _this.storagePath) || other.storagePath == _this.storagePath)&&(identical(other.moderation, _this.moderation) || other.moderation == _this.moderation));
}


@override
int get hashCode {
  final _this = this as ManagedImage;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.thumbnailPath,_this.storagePath,_this.moderation);
}

@override
String toString() {
  final _this = this as ManagedImage;
  return 'ManagedImage(id: ${_this.id}, kind: ${_this.kind}, thumbnailPath: ${_this.thumbnailPath}, storagePath: ${_this.storagePath}, moderation: ${_this.moderation})';
}


}

/// @nodoc
abstract mixin class $ManagedImageCopyWith<$Res>  {
  factory $ManagedImageCopyWith(ManagedImage value, $Res Function(ManagedImage) _then) = _$ManagedImageCopyWithImpl;
@useResult
$Res call({
 String id, BusinessImageKind kind, String thumbnailPath, String storagePath, String moderation
});




}
/// @nodoc
class _$ManagedImageCopyWithImpl<$Res>
    implements $ManagedImageCopyWith<$Res> {
  _$ManagedImageCopyWithImpl(this._self, this._then);

  final ManagedImage _self;
  final $Res Function(ManagedImage) _then;

/// Create a copy of ManagedImage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? thumbnailPath = null,Object? storagePath = null,Object? moderation = null,}) {
  return _then(ManagedImage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as BusinessImageKind,thumbnailPath: null == thumbnailPath ? _self.thumbnailPath : thumbnailPath // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,moderation: null == moderation ? _self.moderation : moderation // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ManagedImage].
extension ManagedImagePatterns on ManagedImage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManagedImage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManagedImage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManagedImage value)  $default,){
final _that = this;
switch (_that) {
case _ManagedImage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManagedImage value)?  $default,){
final _that = this;
switch (_that) {
case _ManagedImage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  BusinessImageKind kind,  String thumbnailPath,  String storagePath,  String moderation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManagedImage() when $default != null:
return $default(_that.id,_that.kind,_that.thumbnailPath,_that.storagePath,_that.moderation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  BusinessImageKind kind,  String thumbnailPath,  String storagePath,  String moderation)  $default,) {final _that = this;
switch (_that) {
case _ManagedImage():
return $default(_that.id,_that.kind,_that.thumbnailPath,_that.storagePath,_that.moderation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  BusinessImageKind kind,  String thumbnailPath,  String storagePath,  String moderation)?  $default,) {final _that = this;
switch (_that) {
case _ManagedImage() when $default != null:
return $default(_that.id,_that.kind,_that.thumbnailPath,_that.storagePath,_that.moderation);case _:
  return null;

}
}

}

/// @nodoc


class _ManagedImage implements ManagedImage {
  const _ManagedImage({required this.id, required this.kind, required this.thumbnailPath, required this.storagePath, required this.moderation});
  

@override final  String id;
@override final  BusinessImageKind kind;
@override final  String thumbnailPath;
@override final  String storagePath;
/// pending | approved | rejected
@override final  String moderation;

/// Create a copy of ManagedImage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManagedImageCopyWith<_ManagedImage> get copyWith => __$ManagedImageCopyWithImpl<_ManagedImage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManagedImage&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.thumbnailPath, thumbnailPath) || other.thumbnailPath == thumbnailPath)&&(identical(other.storagePath, storagePath) || other.storagePath == storagePath)&&(identical(other.moderation, moderation) || other.moderation == moderation));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,thumbnailPath,storagePath,moderation);
}

@override
String toString() {
    return 'ManagedImage(id: $id, kind: $kind, thumbnailPath: $thumbnailPath, storagePath: $storagePath, moderation: $moderation)';
}


}

/// @nodoc
abstract mixin class _$ManagedImageCopyWith<$Res> implements $ManagedImageCopyWith<$Res> {
  factory _$ManagedImageCopyWith(_ManagedImage value, $Res Function(_ManagedImage) _then) = __$ManagedImageCopyWithImpl;
@override @useResult
$Res call({
 String id, BusinessImageKind kind, String thumbnailPath, String storagePath, String moderation
});




}
/// @nodoc
class __$ManagedImageCopyWithImpl<$Res>
    implements _$ManagedImageCopyWith<$Res> {
  __$ManagedImageCopyWithImpl(this._self, this._then);

  final _ManagedImage _self;
  final $Res Function(_ManagedImage) _then;

/// Create a copy of ManagedImage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? thumbnailPath = null,Object? storagePath = null,Object? moderation = null,}) {
  return _then(_ManagedImage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as BusinessImageKind,thumbnailPath: null == thumbnailPath ? _self.thumbnailPath : thumbnailPath // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,moderation: null == moderation ? _self.moderation : moderation // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ManagedBusiness {

 String? get id; int get version; String get name; String? get description; String? get categoryId; int? get hometownCityId; int? get hometownDistrictId; int? get cityId; int? get districtId; String? get neighborhood; String? get address; GeoPoint? get location; String? get phone; String? get whatsapp; String? get website; String? get instagram; BusinessStatus get status; VerificationStatus get verification; String? get moderationNote; List<WorkingDay> get workingHours; List<ServiceItem> get services; List<ManagedImage> get images; List<Campaign> get campaigns;
/// Create a copy of ManagedBusiness
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManagedBusinessCopyWith<ManagedBusiness> get copyWith => _$ManagedBusinessCopyWithImpl<ManagedBusiness>(this as ManagedBusiness, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ManagedBusiness;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManagedBusiness&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.hometownCityId, _this.hometownCityId) || other.hometownCityId == _this.hometownCityId)&&(identical(other.hometownDistrictId, _this.hometownDistrictId) || other.hometownDistrictId == _this.hometownDistrictId)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.districtId, _this.districtId) || other.districtId == _this.districtId)&&(identical(other.neighborhood, _this.neighborhood) || other.neighborhood == _this.neighborhood)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.whatsapp, _this.whatsapp) || other.whatsapp == _this.whatsapp)&&(identical(other.website, _this.website) || other.website == _this.website)&&(identical(other.instagram, _this.instagram) || other.instagram == _this.instagram)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.verification, _this.verification) || other.verification == _this.verification)&&(identical(other.moderationNote, _this.moderationNote) || other.moderationNote == _this.moderationNote)&&const DeepCollectionEquality().equals(other.workingHours, _this.workingHours)&&const DeepCollectionEquality().equals(other.services, _this.services)&&const DeepCollectionEquality().equals(other.images, _this.images)&&const DeepCollectionEquality().equals(other.campaigns, _this.campaigns));
}


@override
int get hashCode {
  final _this = this as ManagedBusiness;
  return Object.hashAll([runtimeType,_this.id,_this.version,_this.name,_this.description,_this.categoryId,_this.hometownCityId,_this.hometownDistrictId,_this.cityId,_this.districtId,_this.neighborhood,_this.address,_this.location,_this.phone,_this.whatsapp,_this.website,_this.instagram,_this.status,_this.verification,_this.moderationNote,const DeepCollectionEquality().hash(_this.workingHours),const DeepCollectionEquality().hash(_this.services),const DeepCollectionEquality().hash(_this.images),const DeepCollectionEquality().hash(_this.campaigns)]);
}

@override
String toString() {
  final _this = this as ManagedBusiness;
  return 'ManagedBusiness(id: ${_this.id}, version: ${_this.version}, name: ${_this.name}, description: ${_this.description}, categoryId: ${_this.categoryId}, hometownCityId: ${_this.hometownCityId}, hometownDistrictId: ${_this.hometownDistrictId}, cityId: ${_this.cityId}, districtId: ${_this.districtId}, neighborhood: ${_this.neighborhood}, address: ${_this.address}, location: ${_this.location}, phone: ${_this.phone}, whatsapp: ${_this.whatsapp}, website: ${_this.website}, instagram: ${_this.instagram}, status: ${_this.status}, verification: ${_this.verification}, moderationNote: ${_this.moderationNote}, workingHours: ${_this.workingHours}, services: ${_this.services}, images: ${_this.images}, campaigns: ${_this.campaigns})';
}


}

/// @nodoc
abstract mixin class $ManagedBusinessCopyWith<$Res>  {
  factory $ManagedBusinessCopyWith(ManagedBusiness value, $Res Function(ManagedBusiness) _then) = _$ManagedBusinessCopyWithImpl;
@useResult
$Res call({
 String? id, int version, String name, String? description, String? categoryId, int? hometownCityId, int? hometownDistrictId, int? cityId, int? districtId, String? neighborhood, String? address, GeoPoint? location, String? phone, String? whatsapp, String? website, String? instagram, BusinessStatus status, VerificationStatus verification, String? moderationNote, List<WorkingDay> workingHours, List<ServiceItem> services, List<ManagedImage> images, List<Campaign> campaigns
});




}
/// @nodoc
class _$ManagedBusinessCopyWithImpl<$Res>
    implements $ManagedBusinessCopyWith<$Res> {
  _$ManagedBusinessCopyWithImpl(this._self, this._then);

  final ManagedBusiness _self;
  final $Res Function(ManagedBusiness) _then;

/// Create a copy of ManagedBusiness
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? version = null,Object? name = null,Object? description = freezed,Object? categoryId = freezed,Object? hometownCityId = freezed,Object? hometownDistrictId = freezed,Object? cityId = freezed,Object? districtId = freezed,Object? neighborhood = freezed,Object? address = freezed,Object? location = freezed,Object? phone = freezed,Object? whatsapp = freezed,Object? website = freezed,Object? instagram = freezed,Object? status = null,Object? verification = null,Object? moderationNote = freezed,Object? workingHours = null,Object? services = null,Object? images = null,Object? campaigns = null,}) {
  return _then(ManagedBusiness(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,hometownCityId: freezed == hometownCityId ? _self.hometownCityId : hometownCityId // ignore: cast_nullable_to_non_nullable
as int?,hometownDistrictId: freezed == hometownDistrictId ? _self.hometownDistrictId : hometownDistrictId // ignore: cast_nullable_to_non_nullable
as int?,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as int?,districtId: freezed == districtId ? _self.districtId : districtId // ignore: cast_nullable_to_non_nullable
as int?,neighborhood: freezed == neighborhood ? _self.neighborhood : neighborhood // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as GeoPoint?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,instagram: freezed == instagram ? _self.instagram : instagram // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BusinessStatus,verification: null == verification ? _self.verification : verification // ignore: cast_nullable_to_non_nullable
as VerificationStatus,moderationNote: freezed == moderationNote ? _self.moderationNote : moderationNote // ignore: cast_nullable_to_non_nullable
as String?,workingHours: null == workingHours ? _self.workingHours : workingHours // ignore: cast_nullable_to_non_nullable
as List<WorkingDay>,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<ServiceItem>,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<ManagedImage>,campaigns: null == campaigns ? _self.campaigns : campaigns // ignore: cast_nullable_to_non_nullable
as List<Campaign>,
  ));
}

}


/// Adds pattern-matching-related methods to [ManagedBusiness].
extension ManagedBusinessPatterns on ManagedBusiness {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManagedBusiness value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManagedBusiness() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManagedBusiness value)  $default,){
final _that = this;
switch (_that) {
case _ManagedBusiness():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManagedBusiness value)?  $default,){
final _that = this;
switch (_that) {
case _ManagedBusiness() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  int version,  String name,  String? description,  String? categoryId,  int? hometownCityId,  int? hometownDistrictId,  int? cityId,  int? districtId,  String? neighborhood,  String? address,  GeoPoint? location,  String? phone,  String? whatsapp,  String? website,  String? instagram,  BusinessStatus status,  VerificationStatus verification,  String? moderationNote,  List<WorkingDay> workingHours,  List<ServiceItem> services,  List<ManagedImage> images,  List<Campaign> campaigns)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManagedBusiness() when $default != null:
return $default(_that.id,_that.version,_that.name,_that.description,_that.categoryId,_that.hometownCityId,_that.hometownDistrictId,_that.cityId,_that.districtId,_that.neighborhood,_that.address,_that.location,_that.phone,_that.whatsapp,_that.website,_that.instagram,_that.status,_that.verification,_that.moderationNote,_that.workingHours,_that.services,_that.images,_that.campaigns);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  int version,  String name,  String? description,  String? categoryId,  int? hometownCityId,  int? hometownDistrictId,  int? cityId,  int? districtId,  String? neighborhood,  String? address,  GeoPoint? location,  String? phone,  String? whatsapp,  String? website,  String? instagram,  BusinessStatus status,  VerificationStatus verification,  String? moderationNote,  List<WorkingDay> workingHours,  List<ServiceItem> services,  List<ManagedImage> images,  List<Campaign> campaigns)  $default,) {final _that = this;
switch (_that) {
case _ManagedBusiness():
return $default(_that.id,_that.version,_that.name,_that.description,_that.categoryId,_that.hometownCityId,_that.hometownDistrictId,_that.cityId,_that.districtId,_that.neighborhood,_that.address,_that.location,_that.phone,_that.whatsapp,_that.website,_that.instagram,_that.status,_that.verification,_that.moderationNote,_that.workingHours,_that.services,_that.images,_that.campaigns);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  int version,  String name,  String? description,  String? categoryId,  int? hometownCityId,  int? hometownDistrictId,  int? cityId,  int? districtId,  String? neighborhood,  String? address,  GeoPoint? location,  String? phone,  String? whatsapp,  String? website,  String? instagram,  BusinessStatus status,  VerificationStatus verification,  String? moderationNote,  List<WorkingDay> workingHours,  List<ServiceItem> services,  List<ManagedImage> images,  List<Campaign> campaigns)?  $default,) {final _that = this;
switch (_that) {
case _ManagedBusiness() when $default != null:
return $default(_that.id,_that.version,_that.name,_that.description,_that.categoryId,_that.hometownCityId,_that.hometownDistrictId,_that.cityId,_that.districtId,_that.neighborhood,_that.address,_that.location,_that.phone,_that.whatsapp,_that.website,_that.instagram,_that.status,_that.verification,_that.moderationNote,_that.workingHours,_that.services,_that.images,_that.campaigns);case _:
  return null;

}
}

}

/// @nodoc


class _ManagedBusiness extends ManagedBusiness {
  const _ManagedBusiness({this.id, this.version = 1, this.name = '', this.description, this.categoryId, this.hometownCityId, this.hometownDistrictId, this.cityId, this.districtId, this.neighborhood, this.address, this.location, this.phone, this.whatsapp, this.website, this.instagram, this.status = BusinessStatus.draft, this.verification = VerificationStatus.unverified, this.moderationNote,  List<WorkingDay> workingHours = const [],  List<ServiceItem> services = const [],  List<ManagedImage> images = const [],  List<Campaign> campaigns = const []}): _workingHours = workingHours,_services = services,_images = images,_campaigns = campaigns,super._();
  

@override final  String? id;
@override@JsonKey() final  int version;
@override@JsonKey() final  String name;
@override final  String? description;
@override final  String? categoryId;
@override final  int? hometownCityId;
@override final  int? hometownDistrictId;
@override final  int? cityId;
@override final  int? districtId;
@override final  String? neighborhood;
@override final  String? address;
@override final  GeoPoint? location;
@override final  String? phone;
@override final  String? whatsapp;
@override final  String? website;
@override final  String? instagram;
@override@JsonKey() final  BusinessStatus status;
@override@JsonKey() final  VerificationStatus verification;
@override final  String? moderationNote;
 final  List<WorkingDay> _workingHours;
@override@JsonKey() List<WorkingDay> get workingHours {
  if (_workingHours is EqualUnmodifiableListView) return _workingHours;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_workingHours);
}

 final  List<ServiceItem> _services;
@override@JsonKey() List<ServiceItem> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}

 final  List<ManagedImage> _images;
@override@JsonKey() List<ManagedImage> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

 final  List<Campaign> _campaigns;
@override@JsonKey() List<Campaign> get campaigns {
  if (_campaigns is EqualUnmodifiableListView) return _campaigns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_campaigns);
}


/// Create a copy of ManagedBusiness
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManagedBusinessCopyWith<_ManagedBusiness> get copyWith => __$ManagedBusinessCopyWithImpl<_ManagedBusiness>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManagedBusiness&&(identical(other.id, id) || other.id == id)&&(identical(other.version, version) || other.version == version)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.hometownCityId, hometownCityId) || other.hometownCityId == hometownCityId)&&(identical(other.hometownDistrictId, hometownDistrictId) || other.hometownDistrictId == hometownDistrictId)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.districtId, districtId) || other.districtId == districtId)&&(identical(other.neighborhood, neighborhood) || other.neighborhood == neighborhood)&&(identical(other.address, address) || other.address == address)&&(identical(other.location, location) || other.location == location)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.whatsapp, whatsapp) || other.whatsapp == whatsapp)&&(identical(other.website, website) || other.website == website)&&(identical(other.instagram, instagram) || other.instagram == instagram)&&(identical(other.status, status) || other.status == status)&&(identical(other.verification, verification) || other.verification == verification)&&(identical(other.moderationNote, moderationNote) || other.moderationNote == moderationNote)&&const DeepCollectionEquality().equals(other.workingHours, _workingHours)&&const DeepCollectionEquality().equals(other.services, _services)&&const DeepCollectionEquality().equals(other.images, _images)&&const DeepCollectionEquality().equals(other.campaigns, _campaigns));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,version,name,description,categoryId,hometownCityId,hometownDistrictId,cityId,districtId,neighborhood,address,location,phone,whatsapp,website,instagram,status,verification,moderationNote,const DeepCollectionEquality().hash(_workingHours),const DeepCollectionEquality().hash(_services),const DeepCollectionEquality().hash(_images),const DeepCollectionEquality().hash(_campaigns)]);
}

@override
String toString() {
    return 'ManagedBusiness(id: $id, version: $version, name: $name, description: $description, categoryId: $categoryId, hometownCityId: $hometownCityId, hometownDistrictId: $hometownDistrictId, cityId: $cityId, districtId: $districtId, neighborhood: $neighborhood, address: $address, location: $location, phone: $phone, whatsapp: $whatsapp, website: $website, instagram: $instagram, status: $status, verification: $verification, moderationNote: $moderationNote, workingHours: $workingHours, services: $services, images: $images, campaigns: $campaigns)';
}


}

/// @nodoc
abstract mixin class _$ManagedBusinessCopyWith<$Res> implements $ManagedBusinessCopyWith<$Res> {
  factory _$ManagedBusinessCopyWith(_ManagedBusiness value, $Res Function(_ManagedBusiness) _then) = __$ManagedBusinessCopyWithImpl;
@override @useResult
$Res call({
 String? id, int version, String name, String? description, String? categoryId, int? hometownCityId, int? hometownDistrictId, int? cityId, int? districtId, String? neighborhood, String? address, GeoPoint? location, String? phone, String? whatsapp, String? website, String? instagram, BusinessStatus status, VerificationStatus verification, String? moderationNote, List<WorkingDay> workingHours, List<ServiceItem> services, List<ManagedImage> images, List<Campaign> campaigns
});




}
/// @nodoc
class __$ManagedBusinessCopyWithImpl<$Res>
    implements _$ManagedBusinessCopyWith<$Res> {
  __$ManagedBusinessCopyWithImpl(this._self, this._then);

  final _ManagedBusiness _self;
  final $Res Function(_ManagedBusiness) _then;

/// Create a copy of ManagedBusiness
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? version = null,Object? name = null,Object? description = freezed,Object? categoryId = freezed,Object? hometownCityId = freezed,Object? hometownDistrictId = freezed,Object? cityId = freezed,Object? districtId = freezed,Object? neighborhood = freezed,Object? address = freezed,Object? location = freezed,Object? phone = freezed,Object? whatsapp = freezed,Object? website = freezed,Object? instagram = freezed,Object? status = null,Object? verification = null,Object? moderationNote = freezed,Object? workingHours = null,Object? services = null,Object? images = null,Object? campaigns = null,}) {
  return _then(_ManagedBusiness(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,hometownCityId: freezed == hometownCityId ? _self.hometownCityId : hometownCityId // ignore: cast_nullable_to_non_nullable
as int?,hometownDistrictId: freezed == hometownDistrictId ? _self.hometownDistrictId : hometownDistrictId // ignore: cast_nullable_to_non_nullable
as int?,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as int?,districtId: freezed == districtId ? _self.districtId : districtId // ignore: cast_nullable_to_non_nullable
as int?,neighborhood: freezed == neighborhood ? _self.neighborhood : neighborhood // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as GeoPoint?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,instagram: freezed == instagram ? _self.instagram : instagram // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BusinessStatus,verification: null == verification ? _self.verification : verification // ignore: cast_nullable_to_non_nullable
as VerificationStatus,moderationNote: freezed == moderationNote ? _self.moderationNote : moderationNote // ignore: cast_nullable_to_non_nullable
as String?,workingHours: null == workingHours ? _self._workingHours : workingHours // ignore: cast_nullable_to_non_nullable
as List<WorkingDay>,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<ServiceItem>,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<ManagedImage>,campaigns: null == campaigns ? _self._campaigns : campaigns // ignore: cast_nullable_to_non_nullable
as List<Campaign>,
  ));
}


}

// dart format on
