// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Review {

 String get id; int get rating; String? get comment; DateTime get createdAt; String get authorName; String? get authorAvatarPath;/// Yalnızca kullanıcı paylaşmayı seçtiyse dolu gelir.
 String? get authorHometown; List<ReviewImage> get images; ReviewReply? get reply; bool get isMine;
/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewCopyWith<Review> get copyWith => _$ReviewCopyWithImpl<Review>(this as Review, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Review;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Review&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.authorAvatarPath, _this.authorAvatarPath) || other.authorAvatarPath == _this.authorAvatarPath)&&(identical(other.authorHometown, _this.authorHometown) || other.authorHometown == _this.authorHometown)&&const DeepCollectionEquality().equals(other.images, _this.images)&&(identical(other.reply, _this.reply) || other.reply == _this.reply)&&(identical(other.isMine, _this.isMine) || other.isMine == _this.isMine));
}


@override
int get hashCode {
  final _this = this as Review;
  return Object.hash(runtimeType,_this.id,_this.rating,_this.comment,_this.createdAt,_this.authorName,_this.authorAvatarPath,_this.authorHometown,const DeepCollectionEquality().hash(_this.images),_this.reply,_this.isMine);
}

@override
String toString() {
  final _this = this as Review;
  return 'Review(id: ${_this.id}, rating: ${_this.rating}, comment: ${_this.comment}, createdAt: ${_this.createdAt}, authorName: ${_this.authorName}, authorAvatarPath: ${_this.authorAvatarPath}, authorHometown: ${_this.authorHometown}, images: ${_this.images}, reply: ${_this.reply}, isMine: ${_this.isMine})';
}


}

/// @nodoc
abstract mixin class $ReviewCopyWith<$Res>  {
  factory $ReviewCopyWith(Review value, $Res Function(Review) _then) = _$ReviewCopyWithImpl;
@useResult
$Res call({
 String id, int rating, String? comment, DateTime createdAt, String authorName, String? authorAvatarPath, String? authorHometown, List<ReviewImage> images, ReviewReply? reply, bool isMine
});


$ReviewReplyCopyWith<$Res>? get reply;

}
/// @nodoc
class _$ReviewCopyWithImpl<$Res>
    implements $ReviewCopyWith<$Res> {
  _$ReviewCopyWithImpl(this._self, this._then);

  final Review _self;
  final $Res Function(Review) _then;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? rating = null,Object? comment = freezed,Object? createdAt = null,Object? authorName = null,Object? authorAvatarPath = freezed,Object? authorHometown = freezed,Object? images = null,Object? reply = freezed,Object? isMine = null,}) {
  return _then(Review(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,authorAvatarPath: freezed == authorAvatarPath ? _self.authorAvatarPath : authorAvatarPath // ignore: cast_nullable_to_non_nullable
as String?,authorHometown: freezed == authorHometown ? _self.authorHometown : authorHometown // ignore: cast_nullable_to_non_nullable
as String?,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<ReviewImage>,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReply?,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReplyCopyWith<$Res>? get reply {
    if (_self.reply == null) {
    return null;
  }

  return $ReviewReplyCopyWith<$Res>(_self.reply!, (value) {
    return _then(_self.copyWith(reply: value));
  });
}
}


/// Adds pattern-matching-related methods to [Review].
extension ReviewPatterns on Review {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Review value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Review() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Review value)  $default,){
final _that = this;
switch (_that) {
case _Review():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Review value)?  $default,){
final _that = this;
switch (_that) {
case _Review() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int rating,  String? comment,  DateTime createdAt,  String authorName,  String? authorAvatarPath,  String? authorHometown,  List<ReviewImage> images,  ReviewReply? reply,  bool isMine)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Review() when $default != null:
return $default(_that.id,_that.rating,_that.comment,_that.createdAt,_that.authorName,_that.authorAvatarPath,_that.authorHometown,_that.images,_that.reply,_that.isMine);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int rating,  String? comment,  DateTime createdAt,  String authorName,  String? authorAvatarPath,  String? authorHometown,  List<ReviewImage> images,  ReviewReply? reply,  bool isMine)  $default,) {final _that = this;
switch (_that) {
case _Review():
return $default(_that.id,_that.rating,_that.comment,_that.createdAt,_that.authorName,_that.authorAvatarPath,_that.authorHometown,_that.images,_that.reply,_that.isMine);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int rating,  String? comment,  DateTime createdAt,  String authorName,  String? authorAvatarPath,  String? authorHometown,  List<ReviewImage> images,  ReviewReply? reply,  bool isMine)?  $default,) {final _that = this;
switch (_that) {
case _Review() when $default != null:
return $default(_that.id,_that.rating,_that.comment,_that.createdAt,_that.authorName,_that.authorAvatarPath,_that.authorHometown,_that.images,_that.reply,_that.isMine);case _:
  return null;

}
}

}

/// @nodoc


class _Review implements Review {
  const _Review({required this.id, required this.rating, this.comment, required this.createdAt, required this.authorName, this.authorAvatarPath, this.authorHometown,  List<ReviewImage> images = const [], this.reply, this.isMine = false}): _images = images;
  

@override final  String id;
@override final  int rating;
@override final  String? comment;
@override final  DateTime createdAt;
@override final  String authorName;
@override final  String? authorAvatarPath;
/// Yalnızca kullanıcı paylaşmayı seçtiyse dolu gelir.
@override final  String? authorHometown;
 final  List<ReviewImage> _images;
@override@JsonKey() List<ReviewImage> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

@override final  ReviewReply? reply;
@override@JsonKey() final  bool isMine;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewCopyWith<_Review> get copyWith => __$ReviewCopyWithImpl<_Review>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Review&&(identical(other.id, id) || other.id == id)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.authorAvatarPath, authorAvatarPath) || other.authorAvatarPath == authorAvatarPath)&&(identical(other.authorHometown, authorHometown) || other.authorHometown == authorHometown)&&const DeepCollectionEquality().equals(other.images, _images)&&(identical(other.reply, reply) || other.reply == reply)&&(identical(other.isMine, isMine) || other.isMine == isMine));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,rating,comment,createdAt,authorName,authorAvatarPath,authorHometown,const DeepCollectionEquality().hash(_images),reply,isMine);
}

@override
String toString() {
    return 'Review(id: $id, rating: $rating, comment: $comment, createdAt: $createdAt, authorName: $authorName, authorAvatarPath: $authorAvatarPath, authorHometown: $authorHometown, images: $images, reply: $reply, isMine: $isMine)';
}


}

/// @nodoc
abstract mixin class _$ReviewCopyWith<$Res> implements $ReviewCopyWith<$Res> {
  factory _$ReviewCopyWith(_Review value, $Res Function(_Review) _then) = __$ReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, int rating, String? comment, DateTime createdAt, String authorName, String? authorAvatarPath, String? authorHometown, List<ReviewImage> images, ReviewReply? reply, bool isMine
});


@override $ReviewReplyCopyWith<$Res>? get reply;

}
/// @nodoc
class __$ReviewCopyWithImpl<$Res>
    implements _$ReviewCopyWith<$Res> {
  __$ReviewCopyWithImpl(this._self, this._then);

  final _Review _self;
  final $Res Function(_Review) _then;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? rating = null,Object? comment = freezed,Object? createdAt = null,Object? authorName = null,Object? authorAvatarPath = freezed,Object? authorHometown = freezed,Object? images = null,Object? reply = freezed,Object? isMine = null,}) {
  return _then(_Review(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,authorAvatarPath: freezed == authorAvatarPath ? _self.authorAvatarPath : authorAvatarPath // ignore: cast_nullable_to_non_nullable
as String?,authorHometown: freezed == authorHometown ? _self.authorHometown : authorHometown // ignore: cast_nullable_to_non_nullable
as String?,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<ReviewImage>,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReply?,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReplyCopyWith<$Res>? get reply {
    if (_self.reply == null) {
    return null;
  }

  return $ReviewReplyCopyWith<$Res>(_self.reply!, (value) {
    return _then(_self.copyWith(reply: value));
  });
}
}

/// @nodoc
mixin _$ReviewImage {

 String get id; String get storagePath; bool get isPending;
/// Create a copy of ReviewImage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewImageCopyWith<ReviewImage> get copyWith => _$ReviewImageCopyWithImpl<ReviewImage>(this as ReviewImage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewImage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewImage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.storagePath, _this.storagePath) || other.storagePath == _this.storagePath)&&(identical(other.isPending, _this.isPending) || other.isPending == _this.isPending));
}


@override
int get hashCode {
  final _this = this as ReviewImage;
  return Object.hash(runtimeType,_this.id,_this.storagePath,_this.isPending);
}

@override
String toString() {
  final _this = this as ReviewImage;
  return 'ReviewImage(id: ${_this.id}, storagePath: ${_this.storagePath}, isPending: ${_this.isPending})';
}


}

/// @nodoc
abstract mixin class $ReviewImageCopyWith<$Res>  {
  factory $ReviewImageCopyWith(ReviewImage value, $Res Function(ReviewImage) _then) = _$ReviewImageCopyWithImpl;
@useResult
$Res call({
 String id, String storagePath, bool isPending
});




}
/// @nodoc
class _$ReviewImageCopyWithImpl<$Res>
    implements $ReviewImageCopyWith<$Res> {
  _$ReviewImageCopyWithImpl(this._self, this._then);

  final ReviewImage _self;
  final $Res Function(ReviewImage) _then;

/// Create a copy of ReviewImage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? storagePath = null,Object? isPending = null,}) {
  return _then(ReviewImage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,isPending: null == isPending ? _self.isPending : isPending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewImage].
extension ReviewImagePatterns on ReviewImage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewImage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewImage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewImage value)  $default,){
final _that = this;
switch (_that) {
case _ReviewImage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewImage value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewImage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String storagePath,  bool isPending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewImage() when $default != null:
return $default(_that.id,_that.storagePath,_that.isPending);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String storagePath,  bool isPending)  $default,) {final _that = this;
switch (_that) {
case _ReviewImage():
return $default(_that.id,_that.storagePath,_that.isPending);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String storagePath,  bool isPending)?  $default,) {final _that = this;
switch (_that) {
case _ReviewImage() when $default != null:
return $default(_that.id,_that.storagePath,_that.isPending);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewImage implements ReviewImage {
  const _ReviewImage({required this.id, required this.storagePath, this.isPending = false});
  

@override final  String id;
@override final  String storagePath;
@override@JsonKey() final  bool isPending;

/// Create a copy of ReviewImage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewImageCopyWith<_ReviewImage> get copyWith => __$ReviewImageCopyWithImpl<_ReviewImage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewImage&&(identical(other.id, id) || other.id == id)&&(identical(other.storagePath, storagePath) || other.storagePath == storagePath)&&(identical(other.isPending, isPending) || other.isPending == isPending));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,storagePath,isPending);
}

@override
String toString() {
    return 'ReviewImage(id: $id, storagePath: $storagePath, isPending: $isPending)';
}


}

/// @nodoc
abstract mixin class _$ReviewImageCopyWith<$Res> implements $ReviewImageCopyWith<$Res> {
  factory _$ReviewImageCopyWith(_ReviewImage value, $Res Function(_ReviewImage) _then) = __$ReviewImageCopyWithImpl;
@override @useResult
$Res call({
 String id, String storagePath, bool isPending
});




}
/// @nodoc
class __$ReviewImageCopyWithImpl<$Res>
    implements _$ReviewImageCopyWith<$Res> {
  __$ReviewImageCopyWithImpl(this._self, this._then);

  final _ReviewImage _self;
  final $Res Function(_ReviewImage) _then;

/// Create a copy of ReviewImage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? storagePath = null,Object? isPending = null,}) {
  return _then(_ReviewImage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,isPending: null == isPending ? _self.isPending : isPending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ReviewReply {

 String get id; String get content; DateTime get createdAt;
/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewReplyCopyWith<ReviewReply> get copyWith => _$ReviewReplyCopyWithImpl<ReviewReply>(this as ReviewReply, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewReply;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewReply&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as ReviewReply;
  return Object.hash(runtimeType,_this.id,_this.content,_this.createdAt);
}

@override
String toString() {
  final _this = this as ReviewReply;
  return 'ReviewReply(id: ${_this.id}, content: ${_this.content}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ReviewReplyCopyWith<$Res>  {
  factory $ReviewReplyCopyWith(ReviewReply value, $Res Function(ReviewReply) _then) = _$ReviewReplyCopyWithImpl;
@useResult
$Res call({
 String id, String content, DateTime createdAt
});




}
/// @nodoc
class _$ReviewReplyCopyWithImpl<$Res>
    implements $ReviewReplyCopyWith<$Res> {
  _$ReviewReplyCopyWithImpl(this._self, this._then);

  final ReviewReply _self;
  final $Res Function(ReviewReply) _then;

/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? content = null,Object? createdAt = null,}) {
  return _then(ReviewReply(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewReply].
extension ReviewReplyPatterns on ReviewReply {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewReply value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewReply value)  $default,){
final _that = this;
switch (_that) {
case _ReviewReply():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewReply value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String content,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
return $default(_that.id,_that.content,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String content,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _ReviewReply():
return $default(_that.id,_that.content,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String content,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
return $default(_that.id,_that.content,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewReply implements ReviewReply {
  const _ReviewReply({required this.id, required this.content, required this.createdAt});
  

@override final  String id;
@override final  String content;
@override final  DateTime createdAt;

/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewReplyCopyWith<_ReviewReply> get copyWith => __$ReviewReplyCopyWithImpl<_ReviewReply>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewReply&&(identical(other.id, id) || other.id == id)&&(identical(other.content, content) || other.content == content)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,content,createdAt);
}

@override
String toString() {
    return 'ReviewReply(id: $id, content: $content, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ReviewReplyCopyWith<$Res> implements $ReviewReplyCopyWith<$Res> {
  factory _$ReviewReplyCopyWith(_ReviewReply value, $Res Function(_ReviewReply) _then) = __$ReviewReplyCopyWithImpl;
@override @useResult
$Res call({
 String id, String content, DateTime createdAt
});




}
/// @nodoc
class __$ReviewReplyCopyWithImpl<$Res>
    implements _$ReviewReplyCopyWith<$Res> {
  __$ReviewReplyCopyWithImpl(this._self, this._then);

  final _ReviewReply _self;
  final $Res Function(_ReviewReply) _then;

/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? content = null,Object? createdAt = null,}) {
  return _then(_ReviewReply(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$MyReview {

 String get id; String get businessId; String get businessName; int get rating; String? get comment; bool get isPublished; DateTime get createdAt;
/// Create a copy of MyReview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyReviewCopyWith<MyReview> get copyWith => _$MyReviewCopyWithImpl<MyReview>(this as MyReview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyReview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyReview&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.businessId, _this.businessId) || other.businessId == _this.businessId)&&(identical(other.businessName, _this.businessName) || other.businessName == _this.businessName)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.isPublished, _this.isPublished) || other.isPublished == _this.isPublished)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as MyReview;
  return Object.hash(runtimeType,_this.id,_this.businessId,_this.businessName,_this.rating,_this.comment,_this.isPublished,_this.createdAt);
}

@override
String toString() {
  final _this = this as MyReview;
  return 'MyReview(id: ${_this.id}, businessId: ${_this.businessId}, businessName: ${_this.businessName}, rating: ${_this.rating}, comment: ${_this.comment}, isPublished: ${_this.isPublished}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $MyReviewCopyWith<$Res>  {
  factory $MyReviewCopyWith(MyReview value, $Res Function(MyReview) _then) = _$MyReviewCopyWithImpl;
@useResult
$Res call({
 String id, String businessId, String businessName, int rating, String? comment, bool isPublished, DateTime createdAt
});




}
/// @nodoc
class _$MyReviewCopyWithImpl<$Res>
    implements $MyReviewCopyWith<$Res> {
  _$MyReviewCopyWithImpl(this._self, this._then);

  final MyReview _self;
  final $Res Function(MyReview) _then;

/// Create a copy of MyReview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? businessId = null,Object? businessName = null,Object? rating = null,Object? comment = freezed,Object? isPublished = null,Object? createdAt = null,}) {
  return _then(MyReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,businessId: null == businessId ? _self.businessId : businessId // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [MyReview].
extension MyReviewPatterns on MyReview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyReview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyReview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyReview value)  $default,){
final _that = this;
switch (_that) {
case _MyReview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyReview value)?  $default,){
final _that = this;
switch (_that) {
case _MyReview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String businessId,  String businessName,  int rating,  String? comment,  bool isPublished,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyReview() when $default != null:
return $default(_that.id,_that.businessId,_that.businessName,_that.rating,_that.comment,_that.isPublished,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String businessId,  String businessName,  int rating,  String? comment,  bool isPublished,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _MyReview():
return $default(_that.id,_that.businessId,_that.businessName,_that.rating,_that.comment,_that.isPublished,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String businessId,  String businessName,  int rating,  String? comment,  bool isPublished,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _MyReview() when $default != null:
return $default(_that.id,_that.businessId,_that.businessName,_that.rating,_that.comment,_that.isPublished,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _MyReview implements MyReview {
  const _MyReview({required this.id, required this.businessId, required this.businessName, required this.rating, this.comment, required this.isPublished, required this.createdAt});
  

@override final  String id;
@override final  String businessId;
@override final  String businessName;
@override final  int rating;
@override final  String? comment;
@override final  bool isPublished;
@override final  DateTime createdAt;

/// Create a copy of MyReview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyReviewCopyWith<_MyReview> get copyWith => __$MyReviewCopyWithImpl<_MyReview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyReview&&(identical(other.id, id) || other.id == id)&&(identical(other.businessId, businessId) || other.businessId == businessId)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,businessId,businessName,rating,comment,isPublished,createdAt);
}

@override
String toString() {
    return 'MyReview(id: $id, businessId: $businessId, businessName: $businessName, rating: $rating, comment: $comment, isPublished: $isPublished, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$MyReviewCopyWith<$Res> implements $MyReviewCopyWith<$Res> {
  factory _$MyReviewCopyWith(_MyReview value, $Res Function(_MyReview) _then) = __$MyReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, String businessId, String businessName, int rating, String? comment, bool isPublished, DateTime createdAt
});




}
/// @nodoc
class __$MyReviewCopyWithImpl<$Res>
    implements _$MyReviewCopyWith<$Res> {
  __$MyReviewCopyWithImpl(this._self, this._then);

  final _MyReview _self;
  final $Res Function(_MyReview) _then;

/// Create a copy of MyReview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? businessId = null,Object? businessName = null,Object? rating = null,Object? comment = freezed,Object? isPublished = null,Object? createdAt = null,}) {
  return _then(_MyReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,businessId: null == businessId ? _self.businessId : businessId // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
