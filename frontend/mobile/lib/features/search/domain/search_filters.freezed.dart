// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_filters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SearchFilters {

 String get text; Category? get category; PlaceChoice? get hometown; PlaceChoice? get place; double? get radiusMeters; double? get minimumRating; bool get openNow; bool get verifiedOnly; bool get hasCampaign; BusinessSort get sort;
/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchFiltersCopyWith<SearchFilters> get copyWith => _$SearchFiltersCopyWithImpl<SearchFilters>(this as SearchFilters, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchFilters;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchFilters&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.hometown, _this.hometown) || other.hometown == _this.hometown)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.radiusMeters, _this.radiusMeters) || other.radiusMeters == _this.radiusMeters)&&(identical(other.minimumRating, _this.minimumRating) || other.minimumRating == _this.minimumRating)&&(identical(other.openNow, _this.openNow) || other.openNow == _this.openNow)&&(identical(other.verifiedOnly, _this.verifiedOnly) || other.verifiedOnly == _this.verifiedOnly)&&(identical(other.hasCampaign, _this.hasCampaign) || other.hasCampaign == _this.hasCampaign)&&(identical(other.sort, _this.sort) || other.sort == _this.sort));
}


@override
int get hashCode {
  final _this = this as SearchFilters;
  return Object.hash(runtimeType,_this.text,_this.category,_this.hometown,_this.place,_this.radiusMeters,_this.minimumRating,_this.openNow,_this.verifiedOnly,_this.hasCampaign,_this.sort);
}

@override
String toString() {
  final _this = this as SearchFilters;
  return 'SearchFilters(text: ${_this.text}, category: ${_this.category}, hometown: ${_this.hometown}, place: ${_this.place}, radiusMeters: ${_this.radiusMeters}, minimumRating: ${_this.minimumRating}, openNow: ${_this.openNow}, verifiedOnly: ${_this.verifiedOnly}, hasCampaign: ${_this.hasCampaign}, sort: ${_this.sort})';
}


}

/// @nodoc
abstract mixin class $SearchFiltersCopyWith<$Res>  {
  factory $SearchFiltersCopyWith(SearchFilters value, $Res Function(SearchFilters) _then) = _$SearchFiltersCopyWithImpl;
@useResult
$Res call({
 String text, Category? category, PlaceChoice? hometown, PlaceChoice? place, double? radiusMeters, double? minimumRating, bool openNow, bool verifiedOnly, bool hasCampaign, BusinessSort sort
});


$CategoryCopyWith<$Res>? get category;

}
/// @nodoc
class _$SearchFiltersCopyWithImpl<$Res>
    implements $SearchFiltersCopyWith<$Res> {
  _$SearchFiltersCopyWithImpl(this._self, this._then);

  final SearchFilters _self;
  final $Res Function(SearchFilters) _then;

/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? category = freezed,Object? hometown = freezed,Object? place = freezed,Object? radiusMeters = freezed,Object? minimumRating = freezed,Object? openNow = null,Object? verifiedOnly = null,Object? hasCampaign = null,Object? sort = null,}) {
  return _then(SearchFilters(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,hometown: freezed == hometown ? _self.hometown : hometown // ignore: cast_nullable_to_non_nullable
as PlaceChoice?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceChoice?,radiusMeters: freezed == radiusMeters ? _self.radiusMeters : radiusMeters // ignore: cast_nullable_to_non_nullable
as double?,minimumRating: freezed == minimumRating ? _self.minimumRating : minimumRating // ignore: cast_nullable_to_non_nullable
as double?,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as bool,verifiedOnly: null == verifiedOnly ? _self.verifiedOnly : verifiedOnly // ignore: cast_nullable_to_non_nullable
as bool,hasCampaign: null == hasCampaign ? _self.hasCampaign : hasCampaign // ignore: cast_nullable_to_non_nullable
as bool,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as BusinessSort,
  ));
}
/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}


/// Adds pattern-matching-related methods to [SearchFilters].
extension SearchFiltersPatterns on SearchFilters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchFilters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchFilters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchFilters value)  $default,){
final _that = this;
switch (_that) {
case _SearchFilters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchFilters value)?  $default,){
final _that = this;
switch (_that) {
case _SearchFilters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  Category? category,  PlaceChoice? hometown,  PlaceChoice? place,  double? radiusMeters,  double? minimumRating,  bool openNow,  bool verifiedOnly,  bool hasCampaign,  BusinessSort sort)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchFilters() when $default != null:
return $default(_that.text,_that.category,_that.hometown,_that.place,_that.radiusMeters,_that.minimumRating,_that.openNow,_that.verifiedOnly,_that.hasCampaign,_that.sort);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  Category? category,  PlaceChoice? hometown,  PlaceChoice? place,  double? radiusMeters,  double? minimumRating,  bool openNow,  bool verifiedOnly,  bool hasCampaign,  BusinessSort sort)  $default,) {final _that = this;
switch (_that) {
case _SearchFilters():
return $default(_that.text,_that.category,_that.hometown,_that.place,_that.radiusMeters,_that.minimumRating,_that.openNow,_that.verifiedOnly,_that.hasCampaign,_that.sort);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  Category? category,  PlaceChoice? hometown,  PlaceChoice? place,  double? radiusMeters,  double? minimumRating,  bool openNow,  bool verifiedOnly,  bool hasCampaign,  BusinessSort sort)?  $default,) {final _that = this;
switch (_that) {
case _SearchFilters() when $default != null:
return $default(_that.text,_that.category,_that.hometown,_that.place,_that.radiusMeters,_that.minimumRating,_that.openNow,_that.verifiedOnly,_that.hasCampaign,_that.sort);case _:
  return null;

}
}

}

/// @nodoc


class _SearchFilters extends SearchFilters {
  const _SearchFilters({this.text = '', this.category, this.hometown, this.place, this.radiusMeters, this.minimumRating, this.openNow = false, this.verifiedOnly = false, this.hasCampaign = false, this.sort = BusinessSort.recommended}): super._();
  

@override@JsonKey() final  String text;
@override final  Category? category;
@override final  PlaceChoice? hometown;
@override final  PlaceChoice? place;
@override final  double? radiusMeters;
@override final  double? minimumRating;
@override@JsonKey() final  bool openNow;
@override@JsonKey() final  bool verifiedOnly;
@override@JsonKey() final  bool hasCampaign;
@override@JsonKey() final  BusinessSort sort;

/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchFiltersCopyWith<_SearchFilters> get copyWith => __$SearchFiltersCopyWithImpl<_SearchFilters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchFilters&&(identical(other.text, text) || other.text == text)&&(identical(other.category, category) || other.category == category)&&(identical(other.hometown, hometown) || other.hometown == hometown)&&(identical(other.place, place) || other.place == place)&&(identical(other.radiusMeters, radiusMeters) || other.radiusMeters == radiusMeters)&&(identical(other.minimumRating, minimumRating) || other.minimumRating == minimumRating)&&(identical(other.openNow, openNow) || other.openNow == openNow)&&(identical(other.verifiedOnly, verifiedOnly) || other.verifiedOnly == verifiedOnly)&&(identical(other.hasCampaign, hasCampaign) || other.hasCampaign == hasCampaign)&&(identical(other.sort, sort) || other.sort == sort));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,category,hometown,place,radiusMeters,minimumRating,openNow,verifiedOnly,hasCampaign,sort);
}

@override
String toString() {
    return 'SearchFilters(text: $text, category: $category, hometown: $hometown, place: $place, radiusMeters: $radiusMeters, minimumRating: $minimumRating, openNow: $openNow, verifiedOnly: $verifiedOnly, hasCampaign: $hasCampaign, sort: $sort)';
}


}

/// @nodoc
abstract mixin class _$SearchFiltersCopyWith<$Res> implements $SearchFiltersCopyWith<$Res> {
  factory _$SearchFiltersCopyWith(_SearchFilters value, $Res Function(_SearchFilters) _then) = __$SearchFiltersCopyWithImpl;
@override @useResult
$Res call({
 String text, Category? category, PlaceChoice? hometown, PlaceChoice? place, double? radiusMeters, double? minimumRating, bool openNow, bool verifiedOnly, bool hasCampaign, BusinessSort sort
});


@override $CategoryCopyWith<$Res>? get category;

}
/// @nodoc
class __$SearchFiltersCopyWithImpl<$Res>
    implements _$SearchFiltersCopyWith<$Res> {
  __$SearchFiltersCopyWithImpl(this._self, this._then);

  final _SearchFilters _self;
  final $Res Function(_SearchFilters) _then;

/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? category = freezed,Object? hometown = freezed,Object? place = freezed,Object? radiusMeters = freezed,Object? minimumRating = freezed,Object? openNow = null,Object? verifiedOnly = null,Object? hasCampaign = null,Object? sort = null,}) {
  return _then(_SearchFilters(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,hometown: freezed == hometown ? _self.hometown : hometown // ignore: cast_nullable_to_non_nullable
as PlaceChoice?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceChoice?,radiusMeters: freezed == radiusMeters ? _self.radiusMeters : radiusMeters // ignore: cast_nullable_to_non_nullable
as double?,minimumRating: freezed == minimumRating ? _self.minimumRating : minimumRating // ignore: cast_nullable_to_non_nullable
as double?,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as bool,verifiedOnly: null == verifiedOnly ? _self.verifiedOnly : verifiedOnly // ignore: cast_nullable_to_non_nullable
as bool,hasCampaign: null == hasCampaign ? _self.hasCampaign : hasCampaign // ignore: cast_nullable_to_non_nullable
as bool,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as BusinessSort,
  ));
}

/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}

// dart format on
