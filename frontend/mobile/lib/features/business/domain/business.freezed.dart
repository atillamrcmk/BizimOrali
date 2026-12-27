// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'business.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BusinessSummary {

 String get id; String get name; String get categoryId; String get categoryName; String get categoryIcon; String get categoryColor; String? get hometownCity; String? get hometownDistrict; String get city; String get district; String? get neighborhood; double get latitude; double get longitude; double get averageRating; int get reviewCount; bool get isVerified; bool get isSynthetic; String? get coverImagePath; String? get logoPath;/// null: işletme çalışma saati belirtmemiş.
 bool? get isOpen; String? get campaignTitle; double? get distanceMeters;
/// Create a copy of BusinessSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessSummaryCopyWith<BusinessSummary> get copyWith => _$BusinessSummaryCopyWithImpl<BusinessSummary>(this as BusinessSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BusinessSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.categoryName, _this.categoryName) || other.categoryName == _this.categoryName)&&(identical(other.categoryIcon, _this.categoryIcon) || other.categoryIcon == _this.categoryIcon)&&(identical(other.categoryColor, _this.categoryColor) || other.categoryColor == _this.categoryColor)&&(identical(other.hometownCity, _this.hometownCity) || other.hometownCity == _this.hometownCity)&&(identical(other.hometownDistrict, _this.hometownDistrict) || other.hometownDistrict == _this.hometownDistrict)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.neighborhood, _this.neighborhood) || other.neighborhood == _this.neighborhood)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.averageRating, _this.averageRating) || other.averageRating == _this.averageRating)&&(identical(other.reviewCount, _this.reviewCount) || other.reviewCount == _this.reviewCount)&&(identical(other.isVerified, _this.isVerified) || other.isVerified == _this.isVerified)&&(identical(other.isSynthetic, _this.isSynthetic) || other.isSynthetic == _this.isSynthetic)&&(identical(other.coverImagePath, _this.coverImagePath) || other.coverImagePath == _this.coverImagePath)&&(identical(other.logoPath, _this.logoPath) || other.logoPath == _this.logoPath)&&(identical(other.isOpen, _this.isOpen) || other.isOpen == _this.isOpen)&&(identical(other.campaignTitle, _this.campaignTitle) || other.campaignTitle == _this.campaignTitle)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters));
}


@override
int get hashCode {
  final _this = this as BusinessSummary;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.categoryId,_this.categoryName,_this.categoryIcon,_this.categoryColor,_this.hometownCity,_this.hometownDistrict,_this.city,_this.district,_this.neighborhood,_this.latitude,_this.longitude,_this.averageRating,_this.reviewCount,_this.isVerified,_this.isSynthetic,_this.coverImagePath,_this.logoPath,_this.isOpen,_this.campaignTitle,_this.distanceMeters]);
}

@override
String toString() {
  final _this = this as BusinessSummary;
  return 'BusinessSummary(id: ${_this.id}, name: ${_this.name}, categoryId: ${_this.categoryId}, categoryName: ${_this.categoryName}, categoryIcon: ${_this.categoryIcon}, categoryColor: ${_this.categoryColor}, hometownCity: ${_this.hometownCity}, hometownDistrict: ${_this.hometownDistrict}, city: ${_this.city}, district: ${_this.district}, neighborhood: ${_this.neighborhood}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, averageRating: ${_this.averageRating}, reviewCount: ${_this.reviewCount}, isVerified: ${_this.isVerified}, isSynthetic: ${_this.isSynthetic}, coverImagePath: ${_this.coverImagePath}, logoPath: ${_this.logoPath}, isOpen: ${_this.isOpen}, campaignTitle: ${_this.campaignTitle}, distanceMeters: ${_this.distanceMeters})';
}


}

/// @nodoc
abstract mixin class $BusinessSummaryCopyWith<$Res>  {
  factory $BusinessSummaryCopyWith(BusinessSummary value, $Res Function(BusinessSummary) _then) = _$BusinessSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String categoryId, String categoryName, String categoryIcon, String categoryColor, String? hometownCity, String? hometownDistrict, String city, String district, String? neighborhood, double latitude, double longitude, double averageRating, int reviewCount, bool isVerified, bool isSynthetic, String? coverImagePath, String? logoPath, bool? isOpen, String? campaignTitle, double? distanceMeters
});




}
/// @nodoc
class _$BusinessSummaryCopyWithImpl<$Res>
    implements $BusinessSummaryCopyWith<$Res> {
  _$BusinessSummaryCopyWithImpl(this._self, this._then);

  final BusinessSummary _self;
  final $Res Function(BusinessSummary) _then;

/// Create a copy of BusinessSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? categoryId = null,Object? categoryName = null,Object? categoryIcon = null,Object? categoryColor = null,Object? hometownCity = freezed,Object? hometownDistrict = freezed,Object? city = null,Object? district = null,Object? neighborhood = freezed,Object? latitude = null,Object? longitude = null,Object? averageRating = null,Object? reviewCount = null,Object? isVerified = null,Object? isSynthetic = null,Object? coverImagePath = freezed,Object? logoPath = freezed,Object? isOpen = freezed,Object? campaignTitle = freezed,Object? distanceMeters = freezed,}) {
  return _then(BusinessSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,categoryIcon: null == categoryIcon ? _self.categoryIcon : categoryIcon // ignore: cast_nullable_to_non_nullable
as String,categoryColor: null == categoryColor ? _self.categoryColor : categoryColor // ignore: cast_nullable_to_non_nullable
as String,hometownCity: freezed == hometownCity ? _self.hometownCity : hometownCity // ignore: cast_nullable_to_non_nullable
as String?,hometownDistrict: freezed == hometownDistrict ? _self.hometownDistrict : hometownDistrict // ignore: cast_nullable_to_non_nullable
as String?,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,neighborhood: freezed == neighborhood ? _self.neighborhood : neighborhood // ignore: cast_nullable_to_non_nullable
as String?,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,averageRating: null == averageRating ? _self.averageRating : averageRating // ignore: cast_nullable_to_non_nullable
as double,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,isVerified: null == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as bool,isSynthetic: null == isSynthetic ? _self.isSynthetic : isSynthetic // ignore: cast_nullable_to_non_nullable
as bool,coverImagePath: freezed == coverImagePath ? _self.coverImagePath : coverImagePath // ignore: cast_nullable_to_non_nullable
as String?,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,isOpen: freezed == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool?,campaignTitle: freezed == campaignTitle ? _self.campaignTitle : campaignTitle // ignore: cast_nullable_to_non_nullable
as String?,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [BusinessSummary].
extension BusinessSummaryPatterns on BusinessSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BusinessSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BusinessSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BusinessSummary value)  $default,){
final _that = this;
switch (_that) {
case _BusinessSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BusinessSummary value)?  $default,){
final _that = this;
switch (_that) {
case _BusinessSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String categoryId,  String categoryName,  String categoryIcon,  String categoryColor,  String? hometownCity,  String? hometownDistrict,  String city,  String district,  String? neighborhood,  double latitude,  double longitude,  double averageRating,  int reviewCount,  bool isVerified,  bool isSynthetic,  String? coverImagePath,  String? logoPath,  bool? isOpen,  String? campaignTitle,  double? distanceMeters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BusinessSummary() when $default != null:
return $default(_that.id,_that.name,_that.categoryId,_that.categoryName,_that.categoryIcon,_that.categoryColor,_that.hometownCity,_that.hometownDistrict,_that.city,_that.district,_that.neighborhood,_that.latitude,_that.longitude,_that.averageRating,_that.reviewCount,_that.isVerified,_that.isSynthetic,_that.coverImagePath,_that.logoPath,_that.isOpen,_that.campaignTitle,_that.distanceMeters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String categoryId,  String categoryName,  String categoryIcon,  String categoryColor,  String? hometownCity,  String? hometownDistrict,  String city,  String district,  String? neighborhood,  double latitude,  double longitude,  double averageRating,  int reviewCount,  bool isVerified,  bool isSynthetic,  String? coverImagePath,  String? logoPath,  bool? isOpen,  String? campaignTitle,  double? distanceMeters)  $default,) {final _that = this;
switch (_that) {
case _BusinessSummary():
return $default(_that.id,_that.name,_that.categoryId,_that.categoryName,_that.categoryIcon,_that.categoryColor,_that.hometownCity,_that.hometownDistrict,_that.city,_that.district,_that.neighborhood,_that.latitude,_that.longitude,_that.averageRating,_that.reviewCount,_that.isVerified,_that.isSynthetic,_that.coverImagePath,_that.logoPath,_that.isOpen,_that.campaignTitle,_that.distanceMeters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String categoryId,  String categoryName,  String categoryIcon,  String categoryColor,  String? hometownCity,  String? hometownDistrict,  String city,  String district,  String? neighborhood,  double latitude,  double longitude,  double averageRating,  int reviewCount,  bool isVerified,  bool isSynthetic,  String? coverImagePath,  String? logoPath,  bool? isOpen,  String? campaignTitle,  double? distanceMeters)?  $default,) {final _that = this;
switch (_that) {
case _BusinessSummary() when $default != null:
return $default(_that.id,_that.name,_that.categoryId,_that.categoryName,_that.categoryIcon,_that.categoryColor,_that.hometownCity,_that.hometownDistrict,_that.city,_that.district,_that.neighborhood,_that.latitude,_that.longitude,_that.averageRating,_that.reviewCount,_that.isVerified,_that.isSynthetic,_that.coverImagePath,_that.logoPath,_that.isOpen,_that.campaignTitle,_that.distanceMeters);case _:
  return null;

}
}

}

/// @nodoc


class _BusinessSummary extends BusinessSummary {
  const _BusinessSummary({required this.id, required this.name, required this.categoryId, required this.categoryName, required this.categoryIcon, required this.categoryColor, this.hometownCity, this.hometownDistrict, required this.city, required this.district, this.neighborhood, required this.latitude, required this.longitude, required this.averageRating, required this.reviewCount, this.isVerified = false, this.isSynthetic = false, this.coverImagePath, this.logoPath, this.isOpen, this.campaignTitle, this.distanceMeters}): super._();
  

@override final  String id;
@override final  String name;
@override final  String categoryId;
@override final  String categoryName;
@override final  String categoryIcon;
@override final  String categoryColor;
@override final  String? hometownCity;
@override final  String? hometownDistrict;
@override final  String city;
@override final  String district;
@override final  String? neighborhood;
@override final  double latitude;
@override final  double longitude;
@override final  double averageRating;
@override final  int reviewCount;
@override@JsonKey() final  bool isVerified;
@override@JsonKey() final  bool isSynthetic;
@override final  String? coverImagePath;
@override final  String? logoPath;
/// null: işletme çalışma saati belirtmemiş.
@override final  bool? isOpen;
@override final  String? campaignTitle;
@override final  double? distanceMeters;

/// Create a copy of BusinessSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BusinessSummaryCopyWith<_BusinessSummary> get copyWith => __$BusinessSummaryCopyWithImpl<_BusinessSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BusinessSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.categoryIcon, categoryIcon) || other.categoryIcon == categoryIcon)&&(identical(other.categoryColor, categoryColor) || other.categoryColor == categoryColor)&&(identical(other.hometownCity, hometownCity) || other.hometownCity == hometownCity)&&(identical(other.hometownDistrict, hometownDistrict) || other.hometownDistrict == hometownDistrict)&&(identical(other.city, city) || other.city == city)&&(identical(other.district, district) || other.district == district)&&(identical(other.neighborhood, neighborhood) || other.neighborhood == neighborhood)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.averageRating, averageRating) || other.averageRating == averageRating)&&(identical(other.reviewCount, reviewCount) || other.reviewCount == reviewCount)&&(identical(other.isVerified, isVerified) || other.isVerified == isVerified)&&(identical(other.isSynthetic, isSynthetic) || other.isSynthetic == isSynthetic)&&(identical(other.coverImagePath, coverImagePath) || other.coverImagePath == coverImagePath)&&(identical(other.logoPath, logoPath) || other.logoPath == logoPath)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&(identical(other.campaignTitle, campaignTitle) || other.campaignTitle == campaignTitle)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,categoryId,categoryName,categoryIcon,categoryColor,hometownCity,hometownDistrict,city,district,neighborhood,latitude,longitude,averageRating,reviewCount,isVerified,isSynthetic,coverImagePath,logoPath,isOpen,campaignTitle,distanceMeters]);
}

@override
String toString() {
    return 'BusinessSummary(id: $id, name: $name, categoryId: $categoryId, categoryName: $categoryName, categoryIcon: $categoryIcon, categoryColor: $categoryColor, hometownCity: $hometownCity, hometownDistrict: $hometownDistrict, city: $city, district: $district, neighborhood: $neighborhood, latitude: $latitude, longitude: $longitude, averageRating: $averageRating, reviewCount: $reviewCount, isVerified: $isVerified, isSynthetic: $isSynthetic, coverImagePath: $coverImagePath, logoPath: $logoPath, isOpen: $isOpen, campaignTitle: $campaignTitle, distanceMeters: $distanceMeters)';
}


}

/// @nodoc
abstract mixin class _$BusinessSummaryCopyWith<$Res> implements $BusinessSummaryCopyWith<$Res> {
  factory _$BusinessSummaryCopyWith(_BusinessSummary value, $Res Function(_BusinessSummary) _then) = __$BusinessSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String categoryId, String categoryName, String categoryIcon, String categoryColor, String? hometownCity, String? hometownDistrict, String city, String district, String? neighborhood, double latitude, double longitude, double averageRating, int reviewCount, bool isVerified, bool isSynthetic, String? coverImagePath, String? logoPath, bool? isOpen, String? campaignTitle, double? distanceMeters
});




}
/// @nodoc
class __$BusinessSummaryCopyWithImpl<$Res>
    implements _$BusinessSummaryCopyWith<$Res> {
  __$BusinessSummaryCopyWithImpl(this._self, this._then);

  final _BusinessSummary _self;
  final $Res Function(_BusinessSummary) _then;

/// Create a copy of BusinessSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? categoryId = null,Object? categoryName = null,Object? categoryIcon = null,Object? categoryColor = null,Object? hometownCity = freezed,Object? hometownDistrict = freezed,Object? city = null,Object? district = null,Object? neighborhood = freezed,Object? latitude = null,Object? longitude = null,Object? averageRating = null,Object? reviewCount = null,Object? isVerified = null,Object? isSynthetic = null,Object? coverImagePath = freezed,Object? logoPath = freezed,Object? isOpen = freezed,Object? campaignTitle = freezed,Object? distanceMeters = freezed,}) {
  return _then(_BusinessSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,categoryIcon: null == categoryIcon ? _self.categoryIcon : categoryIcon // ignore: cast_nullable_to_non_nullable
as String,categoryColor: null == categoryColor ? _self.categoryColor : categoryColor // ignore: cast_nullable_to_non_nullable
as String,hometownCity: freezed == hometownCity ? _self.hometownCity : hometownCity // ignore: cast_nullable_to_non_nullable
as String?,hometownDistrict: freezed == hometownDistrict ? _self.hometownDistrict : hometownDistrict // ignore: cast_nullable_to_non_nullable
as String?,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,neighborhood: freezed == neighborhood ? _self.neighborhood : neighborhood // ignore: cast_nullable_to_non_nullable
as String?,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,averageRating: null == averageRating ? _self.averageRating : averageRating // ignore: cast_nullable_to_non_nullable
as double,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,isVerified: null == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as bool,isSynthetic: null == isSynthetic ? _self.isSynthetic : isSynthetic // ignore: cast_nullable_to_non_nullable
as bool,coverImagePath: freezed == coverImagePath ? _self.coverImagePath : coverImagePath // ignore: cast_nullable_to_non_nullable
as String?,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,isOpen: freezed == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool?,campaignTitle: freezed == campaignTitle ? _self.campaignTitle : campaignTitle // ignore: cast_nullable_to_non_nullable
as String?,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$WorkingDay {

/// ISO: 1 = Pazartesi … 7 = Pazar
 int get dayOfWeek;/// "HH:mm"; kapanış açılıştan küçükse ertesi güne taşar.
 String? get openTime; String? get closeTime; bool get isClosed; bool get isOpen24Hours;
/// Create a copy of WorkingDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkingDayCopyWith<WorkingDay> get copyWith => _$WorkingDayCopyWithImpl<WorkingDay>(this as WorkingDay, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WorkingDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkingDay&&(identical(other.dayOfWeek, _this.dayOfWeek) || other.dayOfWeek == _this.dayOfWeek)&&(identical(other.openTime, _this.openTime) || other.openTime == _this.openTime)&&(identical(other.closeTime, _this.closeTime) || other.closeTime == _this.closeTime)&&(identical(other.isClosed, _this.isClosed) || other.isClosed == _this.isClosed)&&(identical(other.isOpen24Hours, _this.isOpen24Hours) || other.isOpen24Hours == _this.isOpen24Hours));
}


@override
int get hashCode {
  final _this = this as WorkingDay;
  return Object.hash(runtimeType,_this.dayOfWeek,_this.openTime,_this.closeTime,_this.isClosed,_this.isOpen24Hours);
}

@override
String toString() {
  final _this = this as WorkingDay;
  return 'WorkingDay(dayOfWeek: ${_this.dayOfWeek}, openTime: ${_this.openTime}, closeTime: ${_this.closeTime}, isClosed: ${_this.isClosed}, isOpen24Hours: ${_this.isOpen24Hours})';
}


}

/// @nodoc
abstract mixin class $WorkingDayCopyWith<$Res>  {
  factory $WorkingDayCopyWith(WorkingDay value, $Res Function(WorkingDay) _then) = _$WorkingDayCopyWithImpl;
@useResult
$Res call({
 int dayOfWeek, String? openTime, String? closeTime, bool isClosed, bool isOpen24Hours
});




}
/// @nodoc
class _$WorkingDayCopyWithImpl<$Res>
    implements $WorkingDayCopyWith<$Res> {
  _$WorkingDayCopyWithImpl(this._self, this._then);

  final WorkingDay _self;
  final $Res Function(WorkingDay) _then;

/// Create a copy of WorkingDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dayOfWeek = null,Object? openTime = freezed,Object? closeTime = freezed,Object? isClosed = null,Object? isOpen24Hours = null,}) {
  return _then(WorkingDay(
dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,openTime: freezed == openTime ? _self.openTime : openTime // ignore: cast_nullable_to_non_nullable
as String?,closeTime: freezed == closeTime ? _self.closeTime : closeTime // ignore: cast_nullable_to_non_nullable
as String?,isClosed: null == isClosed ? _self.isClosed : isClosed // ignore: cast_nullable_to_non_nullable
as bool,isOpen24Hours: null == isOpen24Hours ? _self.isOpen24Hours : isOpen24Hours // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkingDay].
extension WorkingDayPatterns on WorkingDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkingDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkingDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkingDay value)  $default,){
final _that = this;
switch (_that) {
case _WorkingDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkingDay value)?  $default,){
final _that = this;
switch (_that) {
case _WorkingDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int dayOfWeek,  String? openTime,  String? closeTime,  bool isClosed,  bool isOpen24Hours)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkingDay() when $default != null:
return $default(_that.dayOfWeek,_that.openTime,_that.closeTime,_that.isClosed,_that.isOpen24Hours);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int dayOfWeek,  String? openTime,  String? closeTime,  bool isClosed,  bool isOpen24Hours)  $default,) {final _that = this;
switch (_that) {
case _WorkingDay():
return $default(_that.dayOfWeek,_that.openTime,_that.closeTime,_that.isClosed,_that.isOpen24Hours);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int dayOfWeek,  String? openTime,  String? closeTime,  bool isClosed,  bool isOpen24Hours)?  $default,) {final _that = this;
switch (_that) {
case _WorkingDay() when $default != null:
return $default(_that.dayOfWeek,_that.openTime,_that.closeTime,_that.isClosed,_that.isOpen24Hours);case _:
  return null;

}
}

}

/// @nodoc


class _WorkingDay implements WorkingDay {
  const _WorkingDay({required this.dayOfWeek, this.openTime, this.closeTime, this.isClosed = false, this.isOpen24Hours = false});
  

/// ISO: 1 = Pazartesi … 7 = Pazar
@override final  int dayOfWeek;
/// "HH:mm"; kapanış açılıştan küçükse ertesi güne taşar.
@override final  String? openTime;
@override final  String? closeTime;
@override@JsonKey() final  bool isClosed;
@override@JsonKey() final  bool isOpen24Hours;

/// Create a copy of WorkingDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkingDayCopyWith<_WorkingDay> get copyWith => __$WorkingDayCopyWithImpl<_WorkingDay>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkingDay&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.openTime, openTime) || other.openTime == openTime)&&(identical(other.closeTime, closeTime) || other.closeTime == closeTime)&&(identical(other.isClosed, isClosed) || other.isClosed == isClosed)&&(identical(other.isOpen24Hours, isOpen24Hours) || other.isOpen24Hours == isOpen24Hours));
}


@override
int get hashCode {
    return Object.hash(runtimeType,dayOfWeek,openTime,closeTime,isClosed,isOpen24Hours);
}

@override
String toString() {
    return 'WorkingDay(dayOfWeek: $dayOfWeek, openTime: $openTime, closeTime: $closeTime, isClosed: $isClosed, isOpen24Hours: $isOpen24Hours)';
}


}

/// @nodoc
abstract mixin class _$WorkingDayCopyWith<$Res> implements $WorkingDayCopyWith<$Res> {
  factory _$WorkingDayCopyWith(_WorkingDay value, $Res Function(_WorkingDay) _then) = __$WorkingDayCopyWithImpl;
@override @useResult
$Res call({
 int dayOfWeek, String? openTime, String? closeTime, bool isClosed, bool isOpen24Hours
});




}
/// @nodoc
class __$WorkingDayCopyWithImpl<$Res>
    implements _$WorkingDayCopyWith<$Res> {
  __$WorkingDayCopyWithImpl(this._self, this._then);

  final _WorkingDay _self;
  final $Res Function(_WorkingDay) _then;

/// Create a copy of WorkingDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dayOfWeek = null,Object? openTime = freezed,Object? closeTime = freezed,Object? isClosed = null,Object? isOpen24Hours = null,}) {
  return _then(_WorkingDay(
dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,openTime: freezed == openTime ? _self.openTime : openTime // ignore: cast_nullable_to_non_nullable
as String?,closeTime: freezed == closeTime ? _self.closeTime : closeTime // ignore: cast_nullable_to_non_nullable
as String?,isClosed: null == isClosed ? _self.isClosed : isClosed // ignore: cast_nullable_to_non_nullable
as bool,isOpen24Hours: null == isOpen24Hours ? _self.isOpen24Hours : isOpen24Hours // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ServiceItem {

 String get id; String get name; String? get description; num? get priceFrom; num? get priceTo;
/// Create a copy of ServiceItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceItemCopyWith<ServiceItem> get copyWith => _$ServiceItemCopyWithImpl<ServiceItem>(this as ServiceItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.priceFrom, _this.priceFrom) || other.priceFrom == _this.priceFrom)&&(identical(other.priceTo, _this.priceTo) || other.priceTo == _this.priceTo));
}


@override
int get hashCode {
  final _this = this as ServiceItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.priceFrom,_this.priceTo);
}

@override
String toString() {
  final _this = this as ServiceItem;
  return 'ServiceItem(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, priceFrom: ${_this.priceFrom}, priceTo: ${_this.priceTo})';
}


}

/// @nodoc
abstract mixin class $ServiceItemCopyWith<$Res>  {
  factory $ServiceItemCopyWith(ServiceItem value, $Res Function(ServiceItem) _then) = _$ServiceItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, num? priceFrom, num? priceTo
});




}
/// @nodoc
class _$ServiceItemCopyWithImpl<$Res>
    implements $ServiceItemCopyWith<$Res> {
  _$ServiceItemCopyWithImpl(this._self, this._then);

  final ServiceItem _self;
  final $Res Function(ServiceItem) _then;

/// Create a copy of ServiceItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? priceFrom = freezed,Object? priceTo = freezed,}) {
  return _then(ServiceItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,priceFrom: freezed == priceFrom ? _self.priceFrom : priceFrom // ignore: cast_nullable_to_non_nullable
as num?,priceTo: freezed == priceTo ? _self.priceTo : priceTo // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceItem].
extension ServiceItemPatterns on ServiceItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceItem value)  $default,){
final _that = this;
switch (_that) {
case _ServiceItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceItem value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  num? priceFrom,  num? priceTo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceItem() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.priceFrom,_that.priceTo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  num? priceFrom,  num? priceTo)  $default,) {final _that = this;
switch (_that) {
case _ServiceItem():
return $default(_that.id,_that.name,_that.description,_that.priceFrom,_that.priceTo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  num? priceFrom,  num? priceTo)?  $default,) {final _that = this;
switch (_that) {
case _ServiceItem() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.priceFrom,_that.priceTo);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceItem implements ServiceItem {
  const _ServiceItem({required this.id, required this.name, this.description, this.priceFrom, this.priceTo});
  

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  num? priceFrom;
@override final  num? priceTo;

/// Create a copy of ServiceItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceItemCopyWith<_ServiceItem> get copyWith => __$ServiceItemCopyWithImpl<_ServiceItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.priceFrom, priceFrom) || other.priceFrom == priceFrom)&&(identical(other.priceTo, priceTo) || other.priceTo == priceTo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,priceFrom,priceTo);
}

@override
String toString() {
    return 'ServiceItem(id: $id, name: $name, description: $description, priceFrom: $priceFrom, priceTo: $priceTo)';
}


}

/// @nodoc
abstract mixin class _$ServiceItemCopyWith<$Res> implements $ServiceItemCopyWith<$Res> {
  factory _$ServiceItemCopyWith(_ServiceItem value, $Res Function(_ServiceItem) _then) = __$ServiceItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, num? priceFrom, num? priceTo
});




}
/// @nodoc
class __$ServiceItemCopyWithImpl<$Res>
    implements _$ServiceItemCopyWith<$Res> {
  __$ServiceItemCopyWithImpl(this._self, this._then);

  final _ServiceItem _self;
  final $Res Function(_ServiceItem) _then;

/// Create a copy of ServiceItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? priceFrom = freezed,Object? priceTo = freezed,}) {
  return _then(_ServiceItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,priceFrom: freezed == priceFrom ? _self.priceFrom : priceFrom // ignore: cast_nullable_to_non_nullable
as num?,priceTo: freezed == priceTo ? _self.priceTo : priceTo // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

/// @nodoc
mixin _$GalleryImage {

 String get id; String get storagePath; String get thumbnailPath;
/// Create a copy of GalleryImage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GalleryImageCopyWith<GalleryImage> get copyWith => _$GalleryImageCopyWithImpl<GalleryImage>(this as GalleryImage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GalleryImage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GalleryImage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.storagePath, _this.storagePath) || other.storagePath == _this.storagePath)&&(identical(other.thumbnailPath, _this.thumbnailPath) || other.thumbnailPath == _this.thumbnailPath));
}


@override
int get hashCode {
  final _this = this as GalleryImage;
  return Object.hash(runtimeType,_this.id,_this.storagePath,_this.thumbnailPath);
}

@override
String toString() {
  final _this = this as GalleryImage;
  return 'GalleryImage(id: ${_this.id}, storagePath: ${_this.storagePath}, thumbnailPath: ${_this.thumbnailPath})';
}


}

/// @nodoc
abstract mixin class $GalleryImageCopyWith<$Res>  {
  factory $GalleryImageCopyWith(GalleryImage value, $Res Function(GalleryImage) _then) = _$GalleryImageCopyWithImpl;
@useResult
$Res call({
 String id, String storagePath, String thumbnailPath
});




}
/// @nodoc
class _$GalleryImageCopyWithImpl<$Res>
    implements $GalleryImageCopyWith<$Res> {
  _$GalleryImageCopyWithImpl(this._self, this._then);

  final GalleryImage _self;
  final $Res Function(GalleryImage) _then;

/// Create a copy of GalleryImage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? storagePath = null,Object? thumbnailPath = null,}) {
  return _then(GalleryImage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,thumbnailPath: null == thumbnailPath ? _self.thumbnailPath : thumbnailPath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GalleryImage].
extension GalleryImagePatterns on GalleryImage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GalleryImage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GalleryImage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GalleryImage value)  $default,){
final _that = this;
switch (_that) {
case _GalleryImage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GalleryImage value)?  $default,){
final _that = this;
switch (_that) {
case _GalleryImage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String storagePath,  String thumbnailPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GalleryImage() when $default != null:
return $default(_that.id,_that.storagePath,_that.thumbnailPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String storagePath,  String thumbnailPath)  $default,) {final _that = this;
switch (_that) {
case _GalleryImage():
return $default(_that.id,_that.storagePath,_that.thumbnailPath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String storagePath,  String thumbnailPath)?  $default,) {final _that = this;
switch (_that) {
case _GalleryImage() when $default != null:
return $default(_that.id,_that.storagePath,_that.thumbnailPath);case _:
  return null;

}
}

}

/// @nodoc


class _GalleryImage implements GalleryImage {
  const _GalleryImage({required this.id, required this.storagePath, required this.thumbnailPath});
  

@override final  String id;
@override final  String storagePath;
@override final  String thumbnailPath;

/// Create a copy of GalleryImage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GalleryImageCopyWith<_GalleryImage> get copyWith => __$GalleryImageCopyWithImpl<_GalleryImage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GalleryImage&&(identical(other.id, id) || other.id == id)&&(identical(other.storagePath, storagePath) || other.storagePath == storagePath)&&(identical(other.thumbnailPath, thumbnailPath) || other.thumbnailPath == thumbnailPath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,storagePath,thumbnailPath);
}

@override
String toString() {
    return 'GalleryImage(id: $id, storagePath: $storagePath, thumbnailPath: $thumbnailPath)';
}


}

/// @nodoc
abstract mixin class _$GalleryImageCopyWith<$Res> implements $GalleryImageCopyWith<$Res> {
  factory _$GalleryImageCopyWith(_GalleryImage value, $Res Function(_GalleryImage) _then) = __$GalleryImageCopyWithImpl;
@override @useResult
$Res call({
 String id, String storagePath, String thumbnailPath
});




}
/// @nodoc
class __$GalleryImageCopyWithImpl<$Res>
    implements _$GalleryImageCopyWith<$Res> {
  __$GalleryImageCopyWithImpl(this._self, this._then);

  final _GalleryImage _self;
  final $Res Function(_GalleryImage) _then;

/// Create a copy of GalleryImage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? storagePath = null,Object? thumbnailPath = null,}) {
  return _then(_GalleryImage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,thumbnailPath: null == thumbnailPath ? _self.thumbnailPath : thumbnailPath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$Campaign {

 String get id; String get title; String? get description; num? get discountPercentage; DateTime get startsAt; DateTime get endsAt; CampaignStatus get status;
/// Create a copy of Campaign
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CampaignCopyWith<Campaign> get copyWith => _$CampaignCopyWithImpl<Campaign>(this as Campaign, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Campaign;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Campaign&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.discountPercentage, _this.discountPercentage) || other.discountPercentage == _this.discountPercentage)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.status, _this.status) || other.status == _this.status));
}


@override
int get hashCode {
  final _this = this as Campaign;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.discountPercentage,_this.startsAt,_this.endsAt,_this.status);
}

@override
String toString() {
  final _this = this as Campaign;
  return 'Campaign(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, discountPercentage: ${_this.discountPercentage}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $CampaignCopyWith<$Res>  {
  factory $CampaignCopyWith(Campaign value, $Res Function(Campaign) _then) = _$CampaignCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? description, num? discountPercentage, DateTime startsAt, DateTime endsAt, CampaignStatus status
});




}
/// @nodoc
class _$CampaignCopyWithImpl<$Res>
    implements $CampaignCopyWith<$Res> {
  _$CampaignCopyWithImpl(this._self, this._then);

  final Campaign _self;
  final $Res Function(Campaign) _then;

/// Create a copy of Campaign
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? discountPercentage = freezed,Object? startsAt = null,Object? endsAt = null,Object? status = null,}) {
  return _then(Campaign(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,discountPercentage: freezed == discountPercentage ? _self.discountPercentage : discountPercentage // ignore: cast_nullable_to_non_nullable
as num?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CampaignStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [Campaign].
extension CampaignPatterns on Campaign {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Campaign value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Campaign() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Campaign value)  $default,){
final _that = this;
switch (_that) {
case _Campaign():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Campaign value)?  $default,){
final _that = this;
switch (_that) {
case _Campaign() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? description,  num? discountPercentage,  DateTime startsAt,  DateTime endsAt,  CampaignStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Campaign() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.discountPercentage,_that.startsAt,_that.endsAt,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? description,  num? discountPercentage,  DateTime startsAt,  DateTime endsAt,  CampaignStatus status)  $default,) {final _that = this;
switch (_that) {
case _Campaign():
return $default(_that.id,_that.title,_that.description,_that.discountPercentage,_that.startsAt,_that.endsAt,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? description,  num? discountPercentage,  DateTime startsAt,  DateTime endsAt,  CampaignStatus status)?  $default,) {final _that = this;
switch (_that) {
case _Campaign() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.discountPercentage,_that.startsAt,_that.endsAt,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _Campaign extends Campaign {
  const _Campaign({required this.id, required this.title, this.description, this.discountPercentage, required this.startsAt, required this.endsAt, this.status = CampaignStatus.active}): super._();
  

@override final  String id;
@override final  String title;
@override final  String? description;
@override final  num? discountPercentage;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
@override@JsonKey() final  CampaignStatus status;

/// Create a copy of Campaign
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CampaignCopyWith<_Campaign> get copyWith => __$CampaignCopyWithImpl<_Campaign>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Campaign&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.discountPercentage, discountPercentage) || other.discountPercentage == discountPercentage)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,discountPercentage,startsAt,endsAt,status);
}

@override
String toString() {
    return 'Campaign(id: $id, title: $title, description: $description, discountPercentage: $discountPercentage, startsAt: $startsAt, endsAt: $endsAt, status: $status)';
}


}

/// @nodoc
abstract mixin class _$CampaignCopyWith<$Res> implements $CampaignCopyWith<$Res> {
  factory _$CampaignCopyWith(_Campaign value, $Res Function(_Campaign) _then) = __$CampaignCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? description, num? discountPercentage, DateTime startsAt, DateTime endsAt, CampaignStatus status
});




}
/// @nodoc
class __$CampaignCopyWithImpl<$Res>
    implements _$CampaignCopyWith<$Res> {
  __$CampaignCopyWithImpl(this._self, this._then);

  final _Campaign _self;
  final $Res Function(_Campaign) _then;

/// Create a copy of Campaign
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? discountPercentage = freezed,Object? startsAt = null,Object? endsAt = null,Object? status = null,}) {
  return _then(_Campaign(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,discountPercentage: freezed == discountPercentage ? _self.discountPercentage : discountPercentage // ignore: cast_nullable_to_non_nullable
as num?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CampaignStatus,
  ));
}


}

/// @nodoc
mixin _$RatingSummary {

 double get average; int get count;/// Yıldız (1–5) -> adet
 Map<int, int> get distribution;
/// Create a copy of RatingSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<RatingSummary> get copyWith => _$RatingSummaryCopyWithImpl<RatingSummary>(this as RatingSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RatingSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingSummary&&(identical(other.average, _this.average) || other.average == _this.average)&&(identical(other.count, _this.count) || other.count == _this.count)&&const DeepCollectionEquality().equals(other.distribution, _this.distribution));
}


@override
int get hashCode {
  final _this = this as RatingSummary;
  return Object.hash(runtimeType,_this.average,_this.count,const DeepCollectionEquality().hash(_this.distribution));
}

@override
String toString() {
  final _this = this as RatingSummary;
  return 'RatingSummary(average: ${_this.average}, count: ${_this.count}, distribution: ${_this.distribution})';
}


}

/// @nodoc
abstract mixin class $RatingSummaryCopyWith<$Res>  {
  factory $RatingSummaryCopyWith(RatingSummary value, $Res Function(RatingSummary) _then) = _$RatingSummaryCopyWithImpl;
@useResult
$Res call({
 double average, int count, Map<int, int> distribution
});




}
/// @nodoc
class _$RatingSummaryCopyWithImpl<$Res>
    implements $RatingSummaryCopyWith<$Res> {
  _$RatingSummaryCopyWithImpl(this._self, this._then);

  final RatingSummary _self;
  final $Res Function(RatingSummary) _then;

/// Create a copy of RatingSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? average = null,Object? count = null,Object? distribution = null,}) {
  return _then(RatingSummary(
average: null == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,distribution: null == distribution ? _self.distribution : distribution // ignore: cast_nullable_to_non_nullable
as Map<int, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [RatingSummary].
extension RatingSummaryPatterns on RatingSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RatingSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RatingSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RatingSummary value)  $default,){
final _that = this;
switch (_that) {
case _RatingSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RatingSummary value)?  $default,){
final _that = this;
switch (_that) {
case _RatingSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double average,  int count,  Map<int, int> distribution)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RatingSummary() when $default != null:
return $default(_that.average,_that.count,_that.distribution);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double average,  int count,  Map<int, int> distribution)  $default,) {final _that = this;
switch (_that) {
case _RatingSummary():
return $default(_that.average,_that.count,_that.distribution);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double average,  int count,  Map<int, int> distribution)?  $default,) {final _that = this;
switch (_that) {
case _RatingSummary() when $default != null:
return $default(_that.average,_that.count,_that.distribution);case _:
  return null;

}
}

}

/// @nodoc


class _RatingSummary implements RatingSummary {
  const _RatingSummary({this.average = 0, this.count = 0,  Map<int, int> distribution = const {}}): _distribution = distribution;
  

@override@JsonKey() final  double average;
@override@JsonKey() final  int count;
/// Yıldız (1–5) -> adet
 final  Map<int, int> _distribution;
/// Yıldız (1–5) -> adet
@override@JsonKey() Map<int, int> get distribution {
  if (_distribution is EqualUnmodifiableMapView) return _distribution;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_distribution);
}


/// Create a copy of RatingSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RatingSummaryCopyWith<_RatingSummary> get copyWith => __$RatingSummaryCopyWithImpl<_RatingSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RatingSummary&&(identical(other.average, average) || other.average == average)&&(identical(other.count, count) || other.count == count)&&const DeepCollectionEquality().equals(other.distribution, _distribution));
}


@override
int get hashCode {
    return Object.hash(runtimeType,average,count,const DeepCollectionEquality().hash(_distribution));
}

@override
String toString() {
    return 'RatingSummary(average: $average, count: $count, distribution: $distribution)';
}


}

/// @nodoc
abstract mixin class _$RatingSummaryCopyWith<$Res> implements $RatingSummaryCopyWith<$Res> {
  factory _$RatingSummaryCopyWith(_RatingSummary value, $Res Function(_RatingSummary) _then) = __$RatingSummaryCopyWithImpl;
@override @useResult
$Res call({
 double average, int count, Map<int, int> distribution
});




}
/// @nodoc
class __$RatingSummaryCopyWithImpl<$Res>
    implements _$RatingSummaryCopyWith<$Res> {
  __$RatingSummaryCopyWithImpl(this._self, this._then);

  final _RatingSummary _self;
  final $Res Function(_RatingSummary) _then;

/// Create a copy of RatingSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? average = null,Object? count = null,Object? distribution = null,}) {
  return _then(_RatingSummary(
average: null == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,distribution: null == distribution ? _self._distribution : distribution // ignore: cast_nullable_to_non_nullable
as Map<int, int>,
  ));
}


}

/// @nodoc
mixin _$BusinessDetail {

 BusinessSummary get summary; String? get description; String? get address; String? get phone; String? get whatsapp; String? get website; String? get instagram; List<WorkingDay> get workingHours; List<ServiceItem> get services; List<GalleryImage> get images; List<Campaign> get campaigns; RatingSummary get ratingSummary; bool get isMember;/// Doluysa kayıt çevrimdışı önbellekten gelmiştir.
 DateTime? get cachedAt;
/// Create a copy of BusinessDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessDetailCopyWith<BusinessDetail> get copyWith => _$BusinessDetailCopyWithImpl<BusinessDetail>(this as BusinessDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BusinessDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessDetail&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.whatsapp, _this.whatsapp) || other.whatsapp == _this.whatsapp)&&(identical(other.website, _this.website) || other.website == _this.website)&&(identical(other.instagram, _this.instagram) || other.instagram == _this.instagram)&&const DeepCollectionEquality().equals(other.workingHours, _this.workingHours)&&const DeepCollectionEquality().equals(other.services, _this.services)&&const DeepCollectionEquality().equals(other.images, _this.images)&&const DeepCollectionEquality().equals(other.campaigns, _this.campaigns)&&(identical(other.ratingSummary, _this.ratingSummary) || other.ratingSummary == _this.ratingSummary)&&(identical(other.isMember, _this.isMember) || other.isMember == _this.isMember)&&(identical(other.cachedAt, _this.cachedAt) || other.cachedAt == _this.cachedAt));
}


@override
int get hashCode {
  final _this = this as BusinessDetail;
  return Object.hash(runtimeType,_this.summary,_this.description,_this.address,_this.phone,_this.whatsapp,_this.website,_this.instagram,const DeepCollectionEquality().hash(_this.workingHours),const DeepCollectionEquality().hash(_this.services),const DeepCollectionEquality().hash(_this.images),const DeepCollectionEquality().hash(_this.campaigns),_this.ratingSummary,_this.isMember,_this.cachedAt);
}

@override
String toString() {
  final _this = this as BusinessDetail;
  return 'BusinessDetail(summary: ${_this.summary}, description: ${_this.description}, address: ${_this.address}, phone: ${_this.phone}, whatsapp: ${_this.whatsapp}, website: ${_this.website}, instagram: ${_this.instagram}, workingHours: ${_this.workingHours}, services: ${_this.services}, images: ${_this.images}, campaigns: ${_this.campaigns}, ratingSummary: ${_this.ratingSummary}, isMember: ${_this.isMember}, cachedAt: ${_this.cachedAt})';
}


}

/// @nodoc
abstract mixin class $BusinessDetailCopyWith<$Res>  {
  factory $BusinessDetailCopyWith(BusinessDetail value, $Res Function(BusinessDetail) _then) = _$BusinessDetailCopyWithImpl;
@useResult
$Res call({
 BusinessSummary summary, String? description, String? address, String? phone, String? whatsapp, String? website, String? instagram, List<WorkingDay> workingHours, List<ServiceItem> services, List<GalleryImage> images, List<Campaign> campaigns, RatingSummary ratingSummary, bool isMember, DateTime? cachedAt
});


$BusinessSummaryCopyWith<$Res> get summary;$RatingSummaryCopyWith<$Res> get ratingSummary;

}
/// @nodoc
class _$BusinessDetailCopyWithImpl<$Res>
    implements $BusinessDetailCopyWith<$Res> {
  _$BusinessDetailCopyWithImpl(this._self, this._then);

  final BusinessDetail _self;
  final $Res Function(BusinessDetail) _then;

/// Create a copy of BusinessDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? description = freezed,Object? address = freezed,Object? phone = freezed,Object? whatsapp = freezed,Object? website = freezed,Object? instagram = freezed,Object? workingHours = null,Object? services = null,Object? images = null,Object? campaigns = null,Object? ratingSummary = null,Object? isMember = null,Object? cachedAt = freezed,}) {
  return _then(BusinessDetail(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as BusinessSummary,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,instagram: freezed == instagram ? _self.instagram : instagram // ignore: cast_nullable_to_non_nullable
as String?,workingHours: null == workingHours ? _self.workingHours : workingHours // ignore: cast_nullable_to_non_nullable
as List<WorkingDay>,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<ServiceItem>,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<GalleryImage>,campaigns: null == campaigns ? _self.campaigns : campaigns // ignore: cast_nullable_to_non_nullable
as List<Campaign>,ratingSummary: null == ratingSummary ? _self.ratingSummary : ratingSummary // ignore: cast_nullable_to_non_nullable
as RatingSummary,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,cachedAt: freezed == cachedAt ? _self.cachedAt : cachedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of BusinessDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BusinessSummaryCopyWith<$Res> get summary {
  
  return $BusinessSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of BusinessDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<$Res> get ratingSummary {
  
  return $RatingSummaryCopyWith<$Res>(_self.ratingSummary, (value) {
    return _then(_self.copyWith(ratingSummary: value));
  });
}
}


/// Adds pattern-matching-related methods to [BusinessDetail].
extension BusinessDetailPatterns on BusinessDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BusinessDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BusinessDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BusinessDetail value)  $default,){
final _that = this;
switch (_that) {
case _BusinessDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BusinessDetail value)?  $default,){
final _that = this;
switch (_that) {
case _BusinessDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BusinessSummary summary,  String? description,  String? address,  String? phone,  String? whatsapp,  String? website,  String? instagram,  List<WorkingDay> workingHours,  List<ServiceItem> services,  List<GalleryImage> images,  List<Campaign> campaigns,  RatingSummary ratingSummary,  bool isMember,  DateTime? cachedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BusinessDetail() when $default != null:
return $default(_that.summary,_that.description,_that.address,_that.phone,_that.whatsapp,_that.website,_that.instagram,_that.workingHours,_that.services,_that.images,_that.campaigns,_that.ratingSummary,_that.isMember,_that.cachedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BusinessSummary summary,  String? description,  String? address,  String? phone,  String? whatsapp,  String? website,  String? instagram,  List<WorkingDay> workingHours,  List<ServiceItem> services,  List<GalleryImage> images,  List<Campaign> campaigns,  RatingSummary ratingSummary,  bool isMember,  DateTime? cachedAt)  $default,) {final _that = this;
switch (_that) {
case _BusinessDetail():
return $default(_that.summary,_that.description,_that.address,_that.phone,_that.whatsapp,_that.website,_that.instagram,_that.workingHours,_that.services,_that.images,_that.campaigns,_that.ratingSummary,_that.isMember,_that.cachedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BusinessSummary summary,  String? description,  String? address,  String? phone,  String? whatsapp,  String? website,  String? instagram,  List<WorkingDay> workingHours,  List<ServiceItem> services,  List<GalleryImage> images,  List<Campaign> campaigns,  RatingSummary ratingSummary,  bool isMember,  DateTime? cachedAt)?  $default,) {final _that = this;
switch (_that) {
case _BusinessDetail() when $default != null:
return $default(_that.summary,_that.description,_that.address,_that.phone,_that.whatsapp,_that.website,_that.instagram,_that.workingHours,_that.services,_that.images,_that.campaigns,_that.ratingSummary,_that.isMember,_that.cachedAt);case _:
  return null;

}
}

}

/// @nodoc


class _BusinessDetail implements BusinessDetail {
  const _BusinessDetail({required this.summary, this.description, this.address, this.phone, this.whatsapp, this.website, this.instagram,  List<WorkingDay> workingHours = const [],  List<ServiceItem> services = const [],  List<GalleryImage> images = const [],  List<Campaign> campaigns = const [], this.ratingSummary = const RatingSummary(), this.isMember = false, this.cachedAt}): _workingHours = workingHours,_services = services,_images = images,_campaigns = campaigns;
  

@override final  BusinessSummary summary;
@override final  String? description;
@override final  String? address;
@override final  String? phone;
@override final  String? whatsapp;
@override final  String? website;
@override final  String? instagram;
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

 final  List<GalleryImage> _images;
@override@JsonKey() List<GalleryImage> get images {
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

@override@JsonKey() final  RatingSummary ratingSummary;
@override@JsonKey() final  bool isMember;
/// Doluysa kayıt çevrimdışı önbellekten gelmiştir.
@override final  DateTime? cachedAt;

/// Create a copy of BusinessDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BusinessDetailCopyWith<_BusinessDetail> get copyWith => __$BusinessDetailCopyWithImpl<_BusinessDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BusinessDetail&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.description, description) || other.description == description)&&(identical(other.address, address) || other.address == address)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.whatsapp, whatsapp) || other.whatsapp == whatsapp)&&(identical(other.website, website) || other.website == website)&&(identical(other.instagram, instagram) || other.instagram == instagram)&&const DeepCollectionEquality().equals(other.workingHours, _workingHours)&&const DeepCollectionEquality().equals(other.services, _services)&&const DeepCollectionEquality().equals(other.images, _images)&&const DeepCollectionEquality().equals(other.campaigns, _campaigns)&&(identical(other.ratingSummary, ratingSummary) || other.ratingSummary == ratingSummary)&&(identical(other.isMember, isMember) || other.isMember == isMember)&&(identical(other.cachedAt, cachedAt) || other.cachedAt == cachedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,summary,description,address,phone,whatsapp,website,instagram,const DeepCollectionEquality().hash(_workingHours),const DeepCollectionEquality().hash(_services),const DeepCollectionEquality().hash(_images),const DeepCollectionEquality().hash(_campaigns),ratingSummary,isMember,cachedAt);
}

@override
String toString() {
    return 'BusinessDetail(summary: $summary, description: $description, address: $address, phone: $phone, whatsapp: $whatsapp, website: $website, instagram: $instagram, workingHours: $workingHours, services: $services, images: $images, campaigns: $campaigns, ratingSummary: $ratingSummary, isMember: $isMember, cachedAt: $cachedAt)';
}


}

/// @nodoc
abstract mixin class _$BusinessDetailCopyWith<$Res> implements $BusinessDetailCopyWith<$Res> {
  factory _$BusinessDetailCopyWith(_BusinessDetail value, $Res Function(_BusinessDetail) _then) = __$BusinessDetailCopyWithImpl;
@override @useResult
$Res call({
 BusinessSummary summary, String? description, String? address, String? phone, String? whatsapp, String? website, String? instagram, List<WorkingDay> workingHours, List<ServiceItem> services, List<GalleryImage> images, List<Campaign> campaigns, RatingSummary ratingSummary, bool isMember, DateTime? cachedAt
});


@override $BusinessSummaryCopyWith<$Res> get summary;@override $RatingSummaryCopyWith<$Res> get ratingSummary;

}
/// @nodoc
class __$BusinessDetailCopyWithImpl<$Res>
    implements _$BusinessDetailCopyWith<$Res> {
  __$BusinessDetailCopyWithImpl(this._self, this._then);

  final _BusinessDetail _self;
  final $Res Function(_BusinessDetail) _then;

/// Create a copy of BusinessDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? description = freezed,Object? address = freezed,Object? phone = freezed,Object? whatsapp = freezed,Object? website = freezed,Object? instagram = freezed,Object? workingHours = null,Object? services = null,Object? images = null,Object? campaigns = null,Object? ratingSummary = null,Object? isMember = null,Object? cachedAt = freezed,}) {
  return _then(_BusinessDetail(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as BusinessSummary,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,instagram: freezed == instagram ? _self.instagram : instagram // ignore: cast_nullable_to_non_nullable
as String?,workingHours: null == workingHours ? _self._workingHours : workingHours // ignore: cast_nullable_to_non_nullable
as List<WorkingDay>,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<ServiceItem>,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<GalleryImage>,campaigns: null == campaigns ? _self._campaigns : campaigns // ignore: cast_nullable_to_non_nullable
as List<Campaign>,ratingSummary: null == ratingSummary ? _self.ratingSummary : ratingSummary // ignore: cast_nullable_to_non_nullable
as RatingSummary,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,cachedAt: freezed == cachedAt ? _self.cachedAt : cachedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of BusinessDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BusinessSummaryCopyWith<$Res> get summary {
  
  return $BusinessSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of BusinessDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<$Res> get ratingSummary {
  
  return $RatingSummaryCopyWith<$Res>(_self.ratingSummary, (value) {
    return _then(_self.copyWith(ratingSummary: value));
  });
}
}

/// @nodoc
mixin _$BusinessQuery {

 String get text; String? get categoryId; int? get hometownCityId; int? get hometownDistrictId; int? get cityId; int? get districtId; double? get minimumRating; double? get radiusMeters; bool get openNow; bool get verifiedOnly; bool get hasCampaign; BusinessSort get sort; GeoPoint? get origin; int? get preferredHometownCityId;
/// Create a copy of BusinessQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessQueryCopyWith<BusinessQuery> get copyWith => _$BusinessQueryCopyWithImpl<BusinessQuery>(this as BusinessQuery, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BusinessQuery;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessQuery&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.hometownCityId, _this.hometownCityId) || other.hometownCityId == _this.hometownCityId)&&(identical(other.hometownDistrictId, _this.hometownDistrictId) || other.hometownDistrictId == _this.hometownDistrictId)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.districtId, _this.districtId) || other.districtId == _this.districtId)&&(identical(other.minimumRating, _this.minimumRating) || other.minimumRating == _this.minimumRating)&&(identical(other.radiusMeters, _this.radiusMeters) || other.radiusMeters == _this.radiusMeters)&&(identical(other.openNow, _this.openNow) || other.openNow == _this.openNow)&&(identical(other.verifiedOnly, _this.verifiedOnly) || other.verifiedOnly == _this.verifiedOnly)&&(identical(other.hasCampaign, _this.hasCampaign) || other.hasCampaign == _this.hasCampaign)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.preferredHometownCityId, _this.preferredHometownCityId) || other.preferredHometownCityId == _this.preferredHometownCityId));
}


@override
int get hashCode {
  final _this = this as BusinessQuery;
  return Object.hash(runtimeType,_this.text,_this.categoryId,_this.hometownCityId,_this.hometownDistrictId,_this.cityId,_this.districtId,_this.minimumRating,_this.radiusMeters,_this.openNow,_this.verifiedOnly,_this.hasCampaign,_this.sort,_this.origin,_this.preferredHometownCityId);
}

@override
String toString() {
  final _this = this as BusinessQuery;
  return 'BusinessQuery(text: ${_this.text}, categoryId: ${_this.categoryId}, hometownCityId: ${_this.hometownCityId}, hometownDistrictId: ${_this.hometownDistrictId}, cityId: ${_this.cityId}, districtId: ${_this.districtId}, minimumRating: ${_this.minimumRating}, radiusMeters: ${_this.radiusMeters}, openNow: ${_this.openNow}, verifiedOnly: ${_this.verifiedOnly}, hasCampaign: ${_this.hasCampaign}, sort: ${_this.sort}, origin: ${_this.origin}, preferredHometownCityId: ${_this.preferredHometownCityId})';
}


}

/// @nodoc
abstract mixin class $BusinessQueryCopyWith<$Res>  {
  factory $BusinessQueryCopyWith(BusinessQuery value, $Res Function(BusinessQuery) _then) = _$BusinessQueryCopyWithImpl;
@useResult
$Res call({
 String text, String? categoryId, int? hometownCityId, int? hometownDistrictId, int? cityId, int? districtId, double? minimumRating, double? radiusMeters, bool openNow, bool verifiedOnly, bool hasCampaign, BusinessSort sort, GeoPoint? origin, int? preferredHometownCityId
});




}
/// @nodoc
class _$BusinessQueryCopyWithImpl<$Res>
    implements $BusinessQueryCopyWith<$Res> {
  _$BusinessQueryCopyWithImpl(this._self, this._then);

  final BusinessQuery _self;
  final $Res Function(BusinessQuery) _then;

/// Create a copy of BusinessQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? categoryId = freezed,Object? hometownCityId = freezed,Object? hometownDistrictId = freezed,Object? cityId = freezed,Object? districtId = freezed,Object? minimumRating = freezed,Object? radiusMeters = freezed,Object? openNow = null,Object? verifiedOnly = null,Object? hasCampaign = null,Object? sort = null,Object? origin = freezed,Object? preferredHometownCityId = freezed,}) {
  return _then(BusinessQuery(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,hometownCityId: freezed == hometownCityId ? _self.hometownCityId : hometownCityId // ignore: cast_nullable_to_non_nullable
as int?,hometownDistrictId: freezed == hometownDistrictId ? _self.hometownDistrictId : hometownDistrictId // ignore: cast_nullable_to_non_nullable
as int?,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as int?,districtId: freezed == districtId ? _self.districtId : districtId // ignore: cast_nullable_to_non_nullable
as int?,minimumRating: freezed == minimumRating ? _self.minimumRating : minimumRating // ignore: cast_nullable_to_non_nullable
as double?,radiusMeters: freezed == radiusMeters ? _self.radiusMeters : radiusMeters // ignore: cast_nullable_to_non_nullable
as double?,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as bool,verifiedOnly: null == verifiedOnly ? _self.verifiedOnly : verifiedOnly // ignore: cast_nullable_to_non_nullable
as bool,hasCampaign: null == hasCampaign ? _self.hasCampaign : hasCampaign // ignore: cast_nullable_to_non_nullable
as bool,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as BusinessSort,origin: freezed == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as GeoPoint?,preferredHometownCityId: freezed == preferredHometownCityId ? _self.preferredHometownCityId : preferredHometownCityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [BusinessQuery].
extension BusinessQueryPatterns on BusinessQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BusinessQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BusinessQuery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BusinessQuery value)  $default,){
final _that = this;
switch (_that) {
case _BusinessQuery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BusinessQuery value)?  $default,){
final _that = this;
switch (_that) {
case _BusinessQuery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  String? categoryId,  int? hometownCityId,  int? hometownDistrictId,  int? cityId,  int? districtId,  double? minimumRating,  double? radiusMeters,  bool openNow,  bool verifiedOnly,  bool hasCampaign,  BusinessSort sort,  GeoPoint? origin,  int? preferredHometownCityId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BusinessQuery() when $default != null:
return $default(_that.text,_that.categoryId,_that.hometownCityId,_that.hometownDistrictId,_that.cityId,_that.districtId,_that.minimumRating,_that.radiusMeters,_that.openNow,_that.verifiedOnly,_that.hasCampaign,_that.sort,_that.origin,_that.preferredHometownCityId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  String? categoryId,  int? hometownCityId,  int? hometownDistrictId,  int? cityId,  int? districtId,  double? minimumRating,  double? radiusMeters,  bool openNow,  bool verifiedOnly,  bool hasCampaign,  BusinessSort sort,  GeoPoint? origin,  int? preferredHometownCityId)  $default,) {final _that = this;
switch (_that) {
case _BusinessQuery():
return $default(_that.text,_that.categoryId,_that.hometownCityId,_that.hometownDistrictId,_that.cityId,_that.districtId,_that.minimumRating,_that.radiusMeters,_that.openNow,_that.verifiedOnly,_that.hasCampaign,_that.sort,_that.origin,_that.preferredHometownCityId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  String? categoryId,  int? hometownCityId,  int? hometownDistrictId,  int? cityId,  int? districtId,  double? minimumRating,  double? radiusMeters,  bool openNow,  bool verifiedOnly,  bool hasCampaign,  BusinessSort sort,  GeoPoint? origin,  int? preferredHometownCityId)?  $default,) {final _that = this;
switch (_that) {
case _BusinessQuery() when $default != null:
return $default(_that.text,_that.categoryId,_that.hometownCityId,_that.hometownDistrictId,_that.cityId,_that.districtId,_that.minimumRating,_that.radiusMeters,_that.openNow,_that.verifiedOnly,_that.hasCampaign,_that.sort,_that.origin,_that.preferredHometownCityId);case _:
  return null;

}
}

}

/// @nodoc


class _BusinessQuery extends BusinessQuery {
  const _BusinessQuery({this.text = '', this.categoryId, this.hometownCityId, this.hometownDistrictId, this.cityId, this.districtId, this.minimumRating, this.radiusMeters, this.openNow = false, this.verifiedOnly = false, this.hasCampaign = false, this.sort = BusinessSort.recommended, this.origin, this.preferredHometownCityId}): super._();
  

@override@JsonKey() final  String text;
@override final  String? categoryId;
@override final  int? hometownCityId;
@override final  int? hometownDistrictId;
@override final  int? cityId;
@override final  int? districtId;
@override final  double? minimumRating;
@override final  double? radiusMeters;
@override@JsonKey() final  bool openNow;
@override@JsonKey() final  bool verifiedOnly;
@override@JsonKey() final  bool hasCampaign;
@override@JsonKey() final  BusinessSort sort;
@override final  GeoPoint? origin;
@override final  int? preferredHometownCityId;

/// Create a copy of BusinessQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BusinessQueryCopyWith<_BusinessQuery> get copyWith => __$BusinessQueryCopyWithImpl<_BusinessQuery>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BusinessQuery&&(identical(other.text, text) || other.text == text)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.hometownCityId, hometownCityId) || other.hometownCityId == hometownCityId)&&(identical(other.hometownDistrictId, hometownDistrictId) || other.hometownDistrictId == hometownDistrictId)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.districtId, districtId) || other.districtId == districtId)&&(identical(other.minimumRating, minimumRating) || other.minimumRating == minimumRating)&&(identical(other.radiusMeters, radiusMeters) || other.radiusMeters == radiusMeters)&&(identical(other.openNow, openNow) || other.openNow == openNow)&&(identical(other.verifiedOnly, verifiedOnly) || other.verifiedOnly == verifiedOnly)&&(identical(other.hasCampaign, hasCampaign) || other.hasCampaign == hasCampaign)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.preferredHometownCityId, preferredHometownCityId) || other.preferredHometownCityId == preferredHometownCityId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,categoryId,hometownCityId,hometownDistrictId,cityId,districtId,minimumRating,radiusMeters,openNow,verifiedOnly,hasCampaign,sort,origin,preferredHometownCityId);
}

@override
String toString() {
    return 'BusinessQuery(text: $text, categoryId: $categoryId, hometownCityId: $hometownCityId, hometownDistrictId: $hometownDistrictId, cityId: $cityId, districtId: $districtId, minimumRating: $minimumRating, radiusMeters: $radiusMeters, openNow: $openNow, verifiedOnly: $verifiedOnly, hasCampaign: $hasCampaign, sort: $sort, origin: $origin, preferredHometownCityId: $preferredHometownCityId)';
}


}

/// @nodoc
abstract mixin class _$BusinessQueryCopyWith<$Res> implements $BusinessQueryCopyWith<$Res> {
  factory _$BusinessQueryCopyWith(_BusinessQuery value, $Res Function(_BusinessQuery) _then) = __$BusinessQueryCopyWithImpl;
@override @useResult
$Res call({
 String text, String? categoryId, int? hometownCityId, int? hometownDistrictId, int? cityId, int? districtId, double? minimumRating, double? radiusMeters, bool openNow, bool verifiedOnly, bool hasCampaign, BusinessSort sort, GeoPoint? origin, int? preferredHometownCityId
});




}
/// @nodoc
class __$BusinessQueryCopyWithImpl<$Res>
    implements _$BusinessQueryCopyWith<$Res> {
  __$BusinessQueryCopyWithImpl(this._self, this._then);

  final _BusinessQuery _self;
  final $Res Function(_BusinessQuery) _then;

/// Create a copy of BusinessQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? categoryId = freezed,Object? hometownCityId = freezed,Object? hometownDistrictId = freezed,Object? cityId = freezed,Object? districtId = freezed,Object? minimumRating = freezed,Object? radiusMeters = freezed,Object? openNow = null,Object? verifiedOnly = null,Object? hasCampaign = null,Object? sort = null,Object? origin = freezed,Object? preferredHometownCityId = freezed,}) {
  return _then(_BusinessQuery(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,hometownCityId: freezed == hometownCityId ? _self.hometownCityId : hometownCityId // ignore: cast_nullable_to_non_nullable
as int?,hometownDistrictId: freezed == hometownDistrictId ? _self.hometownDistrictId : hometownDistrictId // ignore: cast_nullable_to_non_nullable
as int?,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as int?,districtId: freezed == districtId ? _self.districtId : districtId // ignore: cast_nullable_to_non_nullable
as int?,minimumRating: freezed == minimumRating ? _self.minimumRating : minimumRating // ignore: cast_nullable_to_non_nullable
as double?,radiusMeters: freezed == radiusMeters ? _self.radiusMeters : radiusMeters // ignore: cast_nullable_to_non_nullable
as double?,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as bool,verifiedOnly: null == verifiedOnly ? _self.verifiedOnly : verifiedOnly // ignore: cast_nullable_to_non_nullable
as bool,hasCampaign: null == hasCampaign ? _self.hasCampaign : hasCampaign // ignore: cast_nullable_to_non_nullable
as bool,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as BusinessSort,origin: freezed == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as GeoPoint?,preferredHometownCityId: freezed == preferredHometownCityId ? _self.preferredHometownCityId : preferredHometownCityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$BusinessPage {

 List<BusinessSummary> get items; String? get nextCursor;
/// Create a copy of BusinessPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessPageCopyWith<BusinessPage> get copyWith => _$BusinessPageCopyWithImpl<BusinessPage>(this as BusinessPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BusinessPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessPage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor));
}


@override
int get hashCode {
  final _this = this as BusinessPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextCursor);
}

@override
String toString() {
  final _this = this as BusinessPage;
  return 'BusinessPage(items: ${_this.items}, nextCursor: ${_this.nextCursor})';
}


}

/// @nodoc
abstract mixin class $BusinessPageCopyWith<$Res>  {
  factory $BusinessPageCopyWith(BusinessPage value, $Res Function(BusinessPage) _then) = _$BusinessPageCopyWithImpl;
@useResult
$Res call({
 List<BusinessSummary> items, String? nextCursor
});




}
/// @nodoc
class _$BusinessPageCopyWithImpl<$Res>
    implements $BusinessPageCopyWith<$Res> {
  _$BusinessPageCopyWithImpl(this._self, this._then);

  final BusinessPage _self;
  final $Res Function(BusinessPage) _then;

/// Create a copy of BusinessPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(BusinessPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<BusinessSummary>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BusinessPage].
extension BusinessPagePatterns on BusinessPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BusinessPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BusinessPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BusinessPage value)  $default,){
final _that = this;
switch (_that) {
case _BusinessPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BusinessPage value)?  $default,){
final _that = this;
switch (_that) {
case _BusinessPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<BusinessSummary> items,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BusinessPage() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<BusinessSummary> items,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _BusinessPage():
return $default(_that.items,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<BusinessSummary> items,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _BusinessPage() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _BusinessPage implements BusinessPage {
  const _BusinessPage({ List<BusinessSummary> items = const [], this.nextCursor}): _items = items;
  

 final  List<BusinessSummary> _items;
@override@JsonKey() List<BusinessSummary> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? nextCursor;

/// Create a copy of BusinessPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BusinessPageCopyWith<_BusinessPage> get copyWith => __$BusinessPageCopyWithImpl<_BusinessPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BusinessPage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextCursor);
}

@override
String toString() {
    return 'BusinessPage(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$BusinessPageCopyWith<$Res> implements $BusinessPageCopyWith<$Res> {
  factory _$BusinessPageCopyWith(_BusinessPage value, $Res Function(_BusinessPage) _then) = __$BusinessPageCopyWithImpl;
@override @useResult
$Res call({
 List<BusinessSummary> items, String? nextCursor
});




}
/// @nodoc
class __$BusinessPageCopyWithImpl<$Res>
    implements _$BusinessPageCopyWith<$Res> {
  __$BusinessPageCopyWithImpl(this._self, this._then);

  final _BusinessPage _self;
  final $Res Function(_BusinessPage) _then;

/// Create a copy of BusinessPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_BusinessPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<BusinessSummary>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
