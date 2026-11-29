// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'seller_review_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SellerReview {

 String get id;@JsonKey(name: 'seller_id') String get sellerId;@JsonKey(name: 'user_id') String get userId;@JsonKey(name: 'order_id') String get orderId; int get rating; String? get comment;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'user') SellerReviewUser? get user; Seller? get seller;
/// Create a copy of SellerReview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SellerReviewCopyWith<SellerReview> get copyWith => _$SellerReviewCopyWithImpl<SellerReview>(this as SellerReview, _$identity);

  /// Serializes this SellerReview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SellerReview&&(identical(other.id, id) || other.id == id)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.user, user) || other.user == user)&&(identical(other.seller, seller) || other.seller == seller));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,sellerId,userId,orderId,rating,comment,createdAt,user,seller);

@override
String toString() {
  return 'SellerReview(id: $id, sellerId: $sellerId, userId: $userId, orderId: $orderId, rating: $rating, comment: $comment, createdAt: $createdAt, user: $user, seller: $seller)';
}


}

/// @nodoc
abstract mixin class $SellerReviewCopyWith<$Res>  {
  factory $SellerReviewCopyWith(SellerReview value, $Res Function(SellerReview) _then) = _$SellerReviewCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'seller_id') String sellerId,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'order_id') String orderId, int rating, String? comment,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'user') SellerReviewUser? user, Seller? seller
});


$SellerReviewUserCopyWith<$Res>? get user;$SellerCopyWith<$Res>? get seller;

}
/// @nodoc
class _$SellerReviewCopyWithImpl<$Res>
    implements $SellerReviewCopyWith<$Res> {
  _$SellerReviewCopyWithImpl(this._self, this._then);

  final SellerReview _self;
  final $Res Function(SellerReview) _then;

/// Create a copy of SellerReview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sellerId = null,Object? userId = null,Object? orderId = null,Object? rating = null,Object? comment = freezed,Object? createdAt = null,Object? user = freezed,Object? seller = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as SellerReviewUser?,seller: freezed == seller ? _self.seller : seller // ignore: cast_nullable_to_non_nullable
as Seller?,
  ));
}
/// Create a copy of SellerReview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SellerReviewUserCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $SellerReviewUserCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of SellerReview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SellerCopyWith<$Res>? get seller {
    if (_self.seller == null) {
    return null;
  }

  return $SellerCopyWith<$Res>(_self.seller!, (value) {
    return _then(_self.copyWith(seller: value));
  });
}
}


/// Adds pattern-matching-related methods to [SellerReview].
extension SellerReviewPatterns on SellerReview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SellerReview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SellerReview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SellerReview value)  $default,){
final _that = this;
switch (_that) {
case _SellerReview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SellerReview value)?  $default,){
final _that = this;
switch (_that) {
case _SellerReview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'seller_id')  String sellerId, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'order_id')  String orderId,  int rating,  String? comment, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'user')  SellerReviewUser? user,  Seller? seller)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SellerReview() when $default != null:
return $default(_that.id,_that.sellerId,_that.userId,_that.orderId,_that.rating,_that.comment,_that.createdAt,_that.user,_that.seller);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'seller_id')  String sellerId, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'order_id')  String orderId,  int rating,  String? comment, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'user')  SellerReviewUser? user,  Seller? seller)  $default,) {final _that = this;
switch (_that) {
case _SellerReview():
return $default(_that.id,_that.sellerId,_that.userId,_that.orderId,_that.rating,_that.comment,_that.createdAt,_that.user,_that.seller);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'seller_id')  String sellerId, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'order_id')  String orderId,  int rating,  String? comment, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'user')  SellerReviewUser? user,  Seller? seller)?  $default,) {final _that = this;
switch (_that) {
case _SellerReview() when $default != null:
return $default(_that.id,_that.sellerId,_that.userId,_that.orderId,_that.rating,_that.comment,_that.createdAt,_that.user,_that.seller);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SellerReview implements SellerReview {
  const _SellerReview({required this.id, @JsonKey(name: 'seller_id') required this.sellerId, @JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'order_id') required this.orderId, required this.rating, this.comment, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'user') this.user, this.seller});
  factory _SellerReview.fromJson(Map<String, dynamic> json) => _$SellerReviewFromJson(json);

@override final  String id;
@override@JsonKey(name: 'seller_id') final  String sellerId;
@override@JsonKey(name: 'user_id') final  String userId;
@override@JsonKey(name: 'order_id') final  String orderId;
@override final  int rating;
@override final  String? comment;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'user') final  SellerReviewUser? user;
@override final  Seller? seller;

/// Create a copy of SellerReview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SellerReviewCopyWith<_SellerReview> get copyWith => __$SellerReviewCopyWithImpl<_SellerReview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SellerReviewToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SellerReview&&(identical(other.id, id) || other.id == id)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.user, user) || other.user == user)&&(identical(other.seller, seller) || other.seller == seller));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,sellerId,userId,orderId,rating,comment,createdAt,user,seller);

@override
String toString() {
  return 'SellerReview(id: $id, sellerId: $sellerId, userId: $userId, orderId: $orderId, rating: $rating, comment: $comment, createdAt: $createdAt, user: $user, seller: $seller)';
}


}

/// @nodoc
abstract mixin class _$SellerReviewCopyWith<$Res> implements $SellerReviewCopyWith<$Res> {
  factory _$SellerReviewCopyWith(_SellerReview value, $Res Function(_SellerReview) _then) = __$SellerReviewCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'seller_id') String sellerId,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'order_id') String orderId, int rating, String? comment,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'user') SellerReviewUser? user, Seller? seller
});


@override $SellerReviewUserCopyWith<$Res>? get user;@override $SellerCopyWith<$Res>? get seller;

}
/// @nodoc
class __$SellerReviewCopyWithImpl<$Res>
    implements _$SellerReviewCopyWith<$Res> {
  __$SellerReviewCopyWithImpl(this._self, this._then);

  final _SellerReview _self;
  final $Res Function(_SellerReview) _then;

/// Create a copy of SellerReview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sellerId = null,Object? userId = null,Object? orderId = null,Object? rating = null,Object? comment = freezed,Object? createdAt = null,Object? user = freezed,Object? seller = freezed,}) {
  return _then(_SellerReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as SellerReviewUser?,seller: freezed == seller ? _self.seller : seller // ignore: cast_nullable_to_non_nullable
as Seller?,
  ));
}

/// Create a copy of SellerReview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SellerReviewUserCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $SellerReviewUserCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of SellerReview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SellerCopyWith<$Res>? get seller {
    if (_self.seller == null) {
    return null;
  }

  return $SellerCopyWith<$Res>(_self.seller!, (value) {
    return _then(_self.copyWith(seller: value));
  });
}
}


/// @nodoc
mixin _$SellerReviewUser {

@JsonKey(name: 'first_name') String? get firstName;@JsonKey(name: 'last_name') String? get lastName;@JsonKey(name: 'profile_picture_url') String? get profilePictureUrl;
/// Create a copy of SellerReviewUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SellerReviewUserCopyWith<SellerReviewUser> get copyWith => _$SellerReviewUserCopyWithImpl<SellerReviewUser>(this as SellerReviewUser, _$identity);

  /// Serializes this SellerReviewUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SellerReviewUser&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.profilePictureUrl, profilePictureUrl) || other.profilePictureUrl == profilePictureUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,firstName,lastName,profilePictureUrl);

@override
String toString() {
  return 'SellerReviewUser(firstName: $firstName, lastName: $lastName, profilePictureUrl: $profilePictureUrl)';
}


}

/// @nodoc
abstract mixin class $SellerReviewUserCopyWith<$Res>  {
  factory $SellerReviewUserCopyWith(SellerReviewUser value, $Res Function(SellerReviewUser) _then) = _$SellerReviewUserCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'first_name') String? firstName,@JsonKey(name: 'last_name') String? lastName,@JsonKey(name: 'profile_picture_url') String? profilePictureUrl
});




}
/// @nodoc
class _$SellerReviewUserCopyWithImpl<$Res>
    implements $SellerReviewUserCopyWith<$Res> {
  _$SellerReviewUserCopyWithImpl(this._self, this._then);

  final SellerReviewUser _self;
  final $Res Function(SellerReviewUser) _then;

/// Create a copy of SellerReviewUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = freezed,Object? lastName = freezed,Object? profilePictureUrl = freezed,}) {
  return _then(_self.copyWith(
firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,profilePictureUrl: freezed == profilePictureUrl ? _self.profilePictureUrl : profilePictureUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SellerReviewUser].
extension SellerReviewUserPatterns on SellerReviewUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SellerReviewUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SellerReviewUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SellerReviewUser value)  $default,){
final _that = this;
switch (_that) {
case _SellerReviewUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SellerReviewUser value)?  $default,){
final _that = this;
switch (_that) {
case _SellerReviewUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'first_name')  String? firstName, @JsonKey(name: 'last_name')  String? lastName, @JsonKey(name: 'profile_picture_url')  String? profilePictureUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SellerReviewUser() when $default != null:
return $default(_that.firstName,_that.lastName,_that.profilePictureUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'first_name')  String? firstName, @JsonKey(name: 'last_name')  String? lastName, @JsonKey(name: 'profile_picture_url')  String? profilePictureUrl)  $default,) {final _that = this;
switch (_that) {
case _SellerReviewUser():
return $default(_that.firstName,_that.lastName,_that.profilePictureUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'first_name')  String? firstName, @JsonKey(name: 'last_name')  String? lastName, @JsonKey(name: 'profile_picture_url')  String? profilePictureUrl)?  $default,) {final _that = this;
switch (_that) {
case _SellerReviewUser() when $default != null:
return $default(_that.firstName,_that.lastName,_that.profilePictureUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SellerReviewUser implements SellerReviewUser {
  const _SellerReviewUser({@JsonKey(name: 'first_name') this.firstName, @JsonKey(name: 'last_name') this.lastName, @JsonKey(name: 'profile_picture_url') this.profilePictureUrl});
  factory _SellerReviewUser.fromJson(Map<String, dynamic> json) => _$SellerReviewUserFromJson(json);

@override@JsonKey(name: 'first_name') final  String? firstName;
@override@JsonKey(name: 'last_name') final  String? lastName;
@override@JsonKey(name: 'profile_picture_url') final  String? profilePictureUrl;

/// Create a copy of SellerReviewUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SellerReviewUserCopyWith<_SellerReviewUser> get copyWith => __$SellerReviewUserCopyWithImpl<_SellerReviewUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SellerReviewUserToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SellerReviewUser&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.profilePictureUrl, profilePictureUrl) || other.profilePictureUrl == profilePictureUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,firstName,lastName,profilePictureUrl);

@override
String toString() {
  return 'SellerReviewUser(firstName: $firstName, lastName: $lastName, profilePictureUrl: $profilePictureUrl)';
}


}

/// @nodoc
abstract mixin class _$SellerReviewUserCopyWith<$Res> implements $SellerReviewUserCopyWith<$Res> {
  factory _$SellerReviewUserCopyWith(_SellerReviewUser value, $Res Function(_SellerReviewUser) _then) = __$SellerReviewUserCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'first_name') String? firstName,@JsonKey(name: 'last_name') String? lastName,@JsonKey(name: 'profile_picture_url') String? profilePictureUrl
});




}
/// @nodoc
class __$SellerReviewUserCopyWithImpl<$Res>
    implements _$SellerReviewUserCopyWith<$Res> {
  __$SellerReviewUserCopyWithImpl(this._self, this._then);

  final _SellerReviewUser _self;
  final $Res Function(_SellerReviewUser) _then;

/// Create a copy of SellerReviewUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = freezed,Object? lastName = freezed,Object? profilePictureUrl = freezed,}) {
  return _then(_SellerReviewUser(
firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,profilePictureUrl: freezed == profilePictureUrl ? _self.profilePictureUrl : profilePictureUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
