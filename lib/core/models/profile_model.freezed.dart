// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Profile {

 String get id; String get email;@JsonKey(name: 'first_name') String? get firstName;@JsonKey(name: 'last_name') String? get lastName; String? get phone; String get role;@JsonKey(name: 'profile_picture_url') String? get profilePictureUrl;@JsonKey(name: 'fcm_token') String? get fcmToken;@JsonKey(name: 'is_active') bool get isActive;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'latitude') double? get latitude;@JsonKey(name: 'longitude') double? get longitude;// Security & Privacy fields
// @JsonKey(name: 'biometric_enabled') @Default(false) bool biometricEnabled,
@JsonKey(name: 'two_factor_enabled') bool get twoFactorEnabled;@JsonKey(name: 'sms_verification_enabled') bool get smsVerificationEnabled;@JsonKey(name: 'email_verification_enabled') bool get emailVerificationEnabled;@JsonKey(name: 'hide_order_history') bool get hideOrderHistory;@JsonKey(name: 'data_sharing_enabled') bool get dataSharingEnabled;@JsonKey(name: 'location_services_enabled') bool get locationServicesEnabled;@JsonKey(name: 'app_lock_pin') String? get appLockPin;@JsonKey(name: 'app_lock_enabled') bool get appLockEnabled;@JsonKey(name: 'app_lock_set_at') DateTime? get appLockSetAt; Seller? get pharmacy;
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCopyWith<Profile> get copyWith => _$ProfileCopyWithImpl<Profile>(this as Profile, _$identity);

  /// Serializes this Profile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.role, role) || other.role == role)&&(identical(other.profilePictureUrl, profilePictureUrl) || other.profilePictureUrl == profilePictureUrl)&&(identical(other.fcmToken, fcmToken) || other.fcmToken == fcmToken)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.twoFactorEnabled, twoFactorEnabled) || other.twoFactorEnabled == twoFactorEnabled)&&(identical(other.smsVerificationEnabled, smsVerificationEnabled) || other.smsVerificationEnabled == smsVerificationEnabled)&&(identical(other.emailVerificationEnabled, emailVerificationEnabled) || other.emailVerificationEnabled == emailVerificationEnabled)&&(identical(other.hideOrderHistory, hideOrderHistory) || other.hideOrderHistory == hideOrderHistory)&&(identical(other.dataSharingEnabled, dataSharingEnabled) || other.dataSharingEnabled == dataSharingEnabled)&&(identical(other.locationServicesEnabled, locationServicesEnabled) || other.locationServicesEnabled == locationServicesEnabled)&&(identical(other.appLockPin, appLockPin) || other.appLockPin == appLockPin)&&(identical(other.appLockEnabled, appLockEnabled) || other.appLockEnabled == appLockEnabled)&&(identical(other.appLockSetAt, appLockSetAt) || other.appLockSetAt == appLockSetAt)&&(identical(other.pharmacy, pharmacy) || other.pharmacy == pharmacy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,email,firstName,lastName,phone,role,profilePictureUrl,fcmToken,isActive,createdAt,latitude,longitude,twoFactorEnabled,smsVerificationEnabled,emailVerificationEnabled,hideOrderHistory,dataSharingEnabled,locationServicesEnabled,appLockPin,appLockEnabled,appLockSetAt,pharmacy]);

@override
String toString() {
  return 'Profile(id: $id, email: $email, firstName: $firstName, lastName: $lastName, phone: $phone, role: $role, profilePictureUrl: $profilePictureUrl, fcmToken: $fcmToken, isActive: $isActive, createdAt: $createdAt, latitude: $latitude, longitude: $longitude, twoFactorEnabled: $twoFactorEnabled, smsVerificationEnabled: $smsVerificationEnabled, emailVerificationEnabled: $emailVerificationEnabled, hideOrderHistory: $hideOrderHistory, dataSharingEnabled: $dataSharingEnabled, locationServicesEnabled: $locationServicesEnabled, appLockPin: $appLockPin, appLockEnabled: $appLockEnabled, appLockSetAt: $appLockSetAt, pharmacy: $pharmacy)';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 String id, String email,@JsonKey(name: 'first_name') String? firstName,@JsonKey(name: 'last_name') String? lastName, String? phone, String role,@JsonKey(name: 'profile_picture_url') String? profilePictureUrl,@JsonKey(name: 'fcm_token') String? fcmToken,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'latitude') double? latitude,@JsonKey(name: 'longitude') double? longitude,@JsonKey(name: 'two_factor_enabled') bool twoFactorEnabled,@JsonKey(name: 'sms_verification_enabled') bool smsVerificationEnabled,@JsonKey(name: 'email_verification_enabled') bool emailVerificationEnabled,@JsonKey(name: 'hide_order_history') bool hideOrderHistory,@JsonKey(name: 'data_sharing_enabled') bool dataSharingEnabled,@JsonKey(name: 'location_services_enabled') bool locationServicesEnabled,@JsonKey(name: 'app_lock_pin') String? appLockPin,@JsonKey(name: 'app_lock_enabled') bool appLockEnabled,@JsonKey(name: 'app_lock_set_at') DateTime? appLockSetAt, Seller? pharmacy
});


$SellerCopyWith<$Res>? get pharmacy;

}
/// @nodoc
class _$ProfileCopyWithImpl<$Res>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._self, this._then);

  final Profile _self;
  final $Res Function(Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? email = null,Object? firstName = freezed,Object? lastName = freezed,Object? phone = freezed,Object? role = null,Object? profilePictureUrl = freezed,Object? fcmToken = freezed,Object? isActive = null,Object? createdAt = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? twoFactorEnabled = null,Object? smsVerificationEnabled = null,Object? emailVerificationEnabled = null,Object? hideOrderHistory = null,Object? dataSharingEnabled = null,Object? locationServicesEnabled = null,Object? appLockPin = freezed,Object? appLockEnabled = null,Object? appLockSetAt = freezed,Object? pharmacy = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,profilePictureUrl: freezed == profilePictureUrl ? _self.profilePictureUrl : profilePictureUrl // ignore: cast_nullable_to_non_nullable
as String?,fcmToken: freezed == fcmToken ? _self.fcmToken : fcmToken // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,twoFactorEnabled: null == twoFactorEnabled ? _self.twoFactorEnabled : twoFactorEnabled // ignore: cast_nullable_to_non_nullable
as bool,smsVerificationEnabled: null == smsVerificationEnabled ? _self.smsVerificationEnabled : smsVerificationEnabled // ignore: cast_nullable_to_non_nullable
as bool,emailVerificationEnabled: null == emailVerificationEnabled ? _self.emailVerificationEnabled : emailVerificationEnabled // ignore: cast_nullable_to_non_nullable
as bool,hideOrderHistory: null == hideOrderHistory ? _self.hideOrderHistory : hideOrderHistory // ignore: cast_nullable_to_non_nullable
as bool,dataSharingEnabled: null == dataSharingEnabled ? _self.dataSharingEnabled : dataSharingEnabled // ignore: cast_nullable_to_non_nullable
as bool,locationServicesEnabled: null == locationServicesEnabled ? _self.locationServicesEnabled : locationServicesEnabled // ignore: cast_nullable_to_non_nullable
as bool,appLockPin: freezed == appLockPin ? _self.appLockPin : appLockPin // ignore: cast_nullable_to_non_nullable
as String?,appLockEnabled: null == appLockEnabled ? _self.appLockEnabled : appLockEnabled // ignore: cast_nullable_to_non_nullable
as bool,appLockSetAt: freezed == appLockSetAt ? _self.appLockSetAt : appLockSetAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pharmacy: freezed == pharmacy ? _self.pharmacy : pharmacy // ignore: cast_nullable_to_non_nullable
as Seller?,
  ));
}
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SellerCopyWith<$Res>? get pharmacy {
    if (_self.pharmacy == null) {
    return null;
  }

  return $SellerCopyWith<$Res>(_self.pharmacy!, (value) {
    return _then(_self.copyWith(pharmacy: value));
  });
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String email, @JsonKey(name: 'first_name')  String? firstName, @JsonKey(name: 'last_name')  String? lastName,  String? phone,  String role, @JsonKey(name: 'profile_picture_url')  String? profilePictureUrl, @JsonKey(name: 'fcm_token')  String? fcmToken, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'latitude')  double? latitude, @JsonKey(name: 'longitude')  double? longitude, @JsonKey(name: 'two_factor_enabled')  bool twoFactorEnabled, @JsonKey(name: 'sms_verification_enabled')  bool smsVerificationEnabled, @JsonKey(name: 'email_verification_enabled')  bool emailVerificationEnabled, @JsonKey(name: 'hide_order_history')  bool hideOrderHistory, @JsonKey(name: 'data_sharing_enabled')  bool dataSharingEnabled, @JsonKey(name: 'location_services_enabled')  bool locationServicesEnabled, @JsonKey(name: 'app_lock_pin')  String? appLockPin, @JsonKey(name: 'app_lock_enabled')  bool appLockEnabled, @JsonKey(name: 'app_lock_set_at')  DateTime? appLockSetAt,  Seller? pharmacy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.id,_that.email,_that.firstName,_that.lastName,_that.phone,_that.role,_that.profilePictureUrl,_that.fcmToken,_that.isActive,_that.createdAt,_that.latitude,_that.longitude,_that.twoFactorEnabled,_that.smsVerificationEnabled,_that.emailVerificationEnabled,_that.hideOrderHistory,_that.dataSharingEnabled,_that.locationServicesEnabled,_that.appLockPin,_that.appLockEnabled,_that.appLockSetAt,_that.pharmacy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String email, @JsonKey(name: 'first_name')  String? firstName, @JsonKey(name: 'last_name')  String? lastName,  String? phone,  String role, @JsonKey(name: 'profile_picture_url')  String? profilePictureUrl, @JsonKey(name: 'fcm_token')  String? fcmToken, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'latitude')  double? latitude, @JsonKey(name: 'longitude')  double? longitude, @JsonKey(name: 'two_factor_enabled')  bool twoFactorEnabled, @JsonKey(name: 'sms_verification_enabled')  bool smsVerificationEnabled, @JsonKey(name: 'email_verification_enabled')  bool emailVerificationEnabled, @JsonKey(name: 'hide_order_history')  bool hideOrderHistory, @JsonKey(name: 'data_sharing_enabled')  bool dataSharingEnabled, @JsonKey(name: 'location_services_enabled')  bool locationServicesEnabled, @JsonKey(name: 'app_lock_pin')  String? appLockPin, @JsonKey(name: 'app_lock_enabled')  bool appLockEnabled, @JsonKey(name: 'app_lock_set_at')  DateTime? appLockSetAt,  Seller? pharmacy)  $default,) {final _that = this;
switch (_that) {
case _Profile():
return $default(_that.id,_that.email,_that.firstName,_that.lastName,_that.phone,_that.role,_that.profilePictureUrl,_that.fcmToken,_that.isActive,_that.createdAt,_that.latitude,_that.longitude,_that.twoFactorEnabled,_that.smsVerificationEnabled,_that.emailVerificationEnabled,_that.hideOrderHistory,_that.dataSharingEnabled,_that.locationServicesEnabled,_that.appLockPin,_that.appLockEnabled,_that.appLockSetAt,_that.pharmacy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String email, @JsonKey(name: 'first_name')  String? firstName, @JsonKey(name: 'last_name')  String? lastName,  String? phone,  String role, @JsonKey(name: 'profile_picture_url')  String? profilePictureUrl, @JsonKey(name: 'fcm_token')  String? fcmToken, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'latitude')  double? latitude, @JsonKey(name: 'longitude')  double? longitude, @JsonKey(name: 'two_factor_enabled')  bool twoFactorEnabled, @JsonKey(name: 'sms_verification_enabled')  bool smsVerificationEnabled, @JsonKey(name: 'email_verification_enabled')  bool emailVerificationEnabled, @JsonKey(name: 'hide_order_history')  bool hideOrderHistory, @JsonKey(name: 'data_sharing_enabled')  bool dataSharingEnabled, @JsonKey(name: 'location_services_enabled')  bool locationServicesEnabled, @JsonKey(name: 'app_lock_pin')  String? appLockPin, @JsonKey(name: 'app_lock_enabled')  bool appLockEnabled, @JsonKey(name: 'app_lock_set_at')  DateTime? appLockSetAt,  Seller? pharmacy)?  $default,) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.id,_that.email,_that.firstName,_that.lastName,_that.phone,_that.role,_that.profilePictureUrl,_that.fcmToken,_that.isActive,_that.createdAt,_that.latitude,_that.longitude,_that.twoFactorEnabled,_that.smsVerificationEnabled,_that.emailVerificationEnabled,_that.hideOrderHistory,_that.dataSharingEnabled,_that.locationServicesEnabled,_that.appLockPin,_that.appLockEnabled,_that.appLockSetAt,_that.pharmacy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Profile implements Profile {
  const _Profile({required this.id, required this.email, @JsonKey(name: 'first_name') this.firstName, @JsonKey(name: 'last_name') this.lastName, this.phone, this.role = 'customer', @JsonKey(name: 'profile_picture_url') this.profilePictureUrl, @JsonKey(name: 'fcm_token') this.fcmToken, @JsonKey(name: 'is_active') this.isActive = true, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'latitude') this.latitude, @JsonKey(name: 'longitude') this.longitude, @JsonKey(name: 'two_factor_enabled') this.twoFactorEnabled = false, @JsonKey(name: 'sms_verification_enabled') this.smsVerificationEnabled = true, @JsonKey(name: 'email_verification_enabled') this.emailVerificationEnabled = true, @JsonKey(name: 'hide_order_history') this.hideOrderHistory = false, @JsonKey(name: 'data_sharing_enabled') this.dataSharingEnabled = true, @JsonKey(name: 'location_services_enabled') this.locationServicesEnabled = true, @JsonKey(name: 'app_lock_pin') this.appLockPin, @JsonKey(name: 'app_lock_enabled') this.appLockEnabled = false, @JsonKey(name: 'app_lock_set_at') this.appLockSetAt, this.pharmacy});
  factory _Profile.fromJson(Map<String, dynamic> json) => _$ProfileFromJson(json);

@override final  String id;
@override final  String email;
@override@JsonKey(name: 'first_name') final  String? firstName;
@override@JsonKey(name: 'last_name') final  String? lastName;
@override final  String? phone;
@override@JsonKey() final  String role;
@override@JsonKey(name: 'profile_picture_url') final  String? profilePictureUrl;
@override@JsonKey(name: 'fcm_token') final  String? fcmToken;
@override@JsonKey(name: 'is_active') final  bool isActive;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'latitude') final  double? latitude;
@override@JsonKey(name: 'longitude') final  double? longitude;
// Security & Privacy fields
// @JsonKey(name: 'biometric_enabled') @Default(false) bool biometricEnabled,
@override@JsonKey(name: 'two_factor_enabled') final  bool twoFactorEnabled;
@override@JsonKey(name: 'sms_verification_enabled') final  bool smsVerificationEnabled;
@override@JsonKey(name: 'email_verification_enabled') final  bool emailVerificationEnabled;
@override@JsonKey(name: 'hide_order_history') final  bool hideOrderHistory;
@override@JsonKey(name: 'data_sharing_enabled') final  bool dataSharingEnabled;
@override@JsonKey(name: 'location_services_enabled') final  bool locationServicesEnabled;
@override@JsonKey(name: 'app_lock_pin') final  String? appLockPin;
@override@JsonKey(name: 'app_lock_enabled') final  bool appLockEnabled;
@override@JsonKey(name: 'app_lock_set_at') final  DateTime? appLockSetAt;
@override final  Seller? pharmacy;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileCopyWith<_Profile> get copyWith => __$ProfileCopyWithImpl<_Profile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.role, role) || other.role == role)&&(identical(other.profilePictureUrl, profilePictureUrl) || other.profilePictureUrl == profilePictureUrl)&&(identical(other.fcmToken, fcmToken) || other.fcmToken == fcmToken)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.twoFactorEnabled, twoFactorEnabled) || other.twoFactorEnabled == twoFactorEnabled)&&(identical(other.smsVerificationEnabled, smsVerificationEnabled) || other.smsVerificationEnabled == smsVerificationEnabled)&&(identical(other.emailVerificationEnabled, emailVerificationEnabled) || other.emailVerificationEnabled == emailVerificationEnabled)&&(identical(other.hideOrderHistory, hideOrderHistory) || other.hideOrderHistory == hideOrderHistory)&&(identical(other.dataSharingEnabled, dataSharingEnabled) || other.dataSharingEnabled == dataSharingEnabled)&&(identical(other.locationServicesEnabled, locationServicesEnabled) || other.locationServicesEnabled == locationServicesEnabled)&&(identical(other.appLockPin, appLockPin) || other.appLockPin == appLockPin)&&(identical(other.appLockEnabled, appLockEnabled) || other.appLockEnabled == appLockEnabled)&&(identical(other.appLockSetAt, appLockSetAt) || other.appLockSetAt == appLockSetAt)&&(identical(other.pharmacy, pharmacy) || other.pharmacy == pharmacy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,email,firstName,lastName,phone,role,profilePictureUrl,fcmToken,isActive,createdAt,latitude,longitude,twoFactorEnabled,smsVerificationEnabled,emailVerificationEnabled,hideOrderHistory,dataSharingEnabled,locationServicesEnabled,appLockPin,appLockEnabled,appLockSetAt,pharmacy]);

@override
String toString() {
  return 'Profile(id: $id, email: $email, firstName: $firstName, lastName: $lastName, phone: $phone, role: $role, profilePictureUrl: $profilePictureUrl, fcmToken: $fcmToken, isActive: $isActive, createdAt: $createdAt, latitude: $latitude, longitude: $longitude, twoFactorEnabled: $twoFactorEnabled, smsVerificationEnabled: $smsVerificationEnabled, emailVerificationEnabled: $emailVerificationEnabled, hideOrderHistory: $hideOrderHistory, dataSharingEnabled: $dataSharingEnabled, locationServicesEnabled: $locationServicesEnabled, appLockPin: $appLockPin, appLockEnabled: $appLockEnabled, appLockSetAt: $appLockSetAt, pharmacy: $pharmacy)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String email,@JsonKey(name: 'first_name') String? firstName,@JsonKey(name: 'last_name') String? lastName, String? phone, String role,@JsonKey(name: 'profile_picture_url') String? profilePictureUrl,@JsonKey(name: 'fcm_token') String? fcmToken,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'latitude') double? latitude,@JsonKey(name: 'longitude') double? longitude,@JsonKey(name: 'two_factor_enabled') bool twoFactorEnabled,@JsonKey(name: 'sms_verification_enabled') bool smsVerificationEnabled,@JsonKey(name: 'email_verification_enabled') bool emailVerificationEnabled,@JsonKey(name: 'hide_order_history') bool hideOrderHistory,@JsonKey(name: 'data_sharing_enabled') bool dataSharingEnabled,@JsonKey(name: 'location_services_enabled') bool locationServicesEnabled,@JsonKey(name: 'app_lock_pin') String? appLockPin,@JsonKey(name: 'app_lock_enabled') bool appLockEnabled,@JsonKey(name: 'app_lock_set_at') DateTime? appLockSetAt, Seller? pharmacy
});


@override $SellerCopyWith<$Res>? get pharmacy;

}
/// @nodoc
class __$ProfileCopyWithImpl<$Res>
    implements _$ProfileCopyWith<$Res> {
  __$ProfileCopyWithImpl(this._self, this._then);

  final _Profile _self;
  final $Res Function(_Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? email = null,Object? firstName = freezed,Object? lastName = freezed,Object? phone = freezed,Object? role = null,Object? profilePictureUrl = freezed,Object? fcmToken = freezed,Object? isActive = null,Object? createdAt = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? twoFactorEnabled = null,Object? smsVerificationEnabled = null,Object? emailVerificationEnabled = null,Object? hideOrderHistory = null,Object? dataSharingEnabled = null,Object? locationServicesEnabled = null,Object? appLockPin = freezed,Object? appLockEnabled = null,Object? appLockSetAt = freezed,Object? pharmacy = freezed,}) {
  return _then(_Profile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,profilePictureUrl: freezed == profilePictureUrl ? _self.profilePictureUrl : profilePictureUrl // ignore: cast_nullable_to_non_nullable
as String?,fcmToken: freezed == fcmToken ? _self.fcmToken : fcmToken // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,twoFactorEnabled: null == twoFactorEnabled ? _self.twoFactorEnabled : twoFactorEnabled // ignore: cast_nullable_to_non_nullable
as bool,smsVerificationEnabled: null == smsVerificationEnabled ? _self.smsVerificationEnabled : smsVerificationEnabled // ignore: cast_nullable_to_non_nullable
as bool,emailVerificationEnabled: null == emailVerificationEnabled ? _self.emailVerificationEnabled : emailVerificationEnabled // ignore: cast_nullable_to_non_nullable
as bool,hideOrderHistory: null == hideOrderHistory ? _self.hideOrderHistory : hideOrderHistory // ignore: cast_nullable_to_non_nullable
as bool,dataSharingEnabled: null == dataSharingEnabled ? _self.dataSharingEnabled : dataSharingEnabled // ignore: cast_nullable_to_non_nullable
as bool,locationServicesEnabled: null == locationServicesEnabled ? _self.locationServicesEnabled : locationServicesEnabled // ignore: cast_nullable_to_non_nullable
as bool,appLockPin: freezed == appLockPin ? _self.appLockPin : appLockPin // ignore: cast_nullable_to_non_nullable
as String?,appLockEnabled: null == appLockEnabled ? _self.appLockEnabled : appLockEnabled // ignore: cast_nullable_to_non_nullable
as bool,appLockSetAt: freezed == appLockSetAt ? _self.appLockSetAt : appLockSetAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pharmacy: freezed == pharmacy ? _self.pharmacy : pharmacy // ignore: cast_nullable_to_non_nullable
as Seller?,
  ));
}

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SellerCopyWith<$Res>? get pharmacy {
    if (_self.pharmacy == null) {
    return null;
  }

  return $SellerCopyWith<$Res>(_self.pharmacy!, (value) {
    return _then(_self.copyWith(pharmacy: value));
  });
}
}


/// @nodoc
mixin _$Seller {

 String get id;@JsonKey(name: 'user_id') String get userId;@JsonKey(name: 'store_name') String get storeName;@JsonKey(name: 'store_slug') String get storeSlug;@JsonKey(name: 'store_logo') String? get storeLogo;@JsonKey(name: 'store_banner') String? get storeBanner;@JsonKey(name: 'store_description') String? get storeDescription;@JsonKey(name: 'business_registration') String? get businessRegistration;@JsonKey(name: 'business_license_url') String? get businessLicenseUrl;@JsonKey(name: 'verification_doc_url') String? get verificationDocUrl;@JsonKey(name: 'pharmacist_name') String? get pharmacistName;@JsonKey(name: 'pharmacist_license_number') String? get pharmacistLicenseNumber;@JsonKey(name: 'pharmacy_license_number') String? get pharmacyLicenseNumber;@JsonKey(name: 'operating_hours') Map<String, dynamic>? get operatingHours;@JsonKey(name: 'tax_id') String? get taxId;@JsonKey(name: 'business_address') String? get businessAddress;@JsonKey(name: 'business_phone') String? get businessPhone;@JsonKey(name: 'business_email') String? get businessEmail;@JsonKey(name: 'bank_name') String? get bankName;@JsonKey(name: 'bank_account_name') String? get bankAccountName;@JsonKey(name: 'bank_account_number') String? get bankAccountNumber;@JsonKey(name: 'bank_branch_code') String? get bankBranchCode;@JsonKey(name: 'commission_rate') double get commissionRate;@JsonKey(name: 'approval_status') String get approvalStatus;@JsonKey(name: 'approved_by') String? get approvedBy;@JsonKey(name: 'approved_at') DateTime? get approvedAt;@JsonKey(name: 'rejection_reason') String? get rejectionReason;@JsonKey(name: 'is_featured') bool get isFeatured; double get rating;@JsonKey(name: 'total_reviews') int get totalReviews;@JsonKey(name: 'total_revenue') double get totalRevenue;@JsonKey(name: 'total_orders') int get totalOrders;@JsonKey(name: 'latitude') double? get latitude;@JsonKey(name: 'longitude') double? get longitude;@JsonKey(name: 'hide_prices') bool get hidePrices;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of Seller
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SellerCopyWith<Seller> get copyWith => _$SellerCopyWithImpl<Seller>(this as Seller, _$identity);

  /// Serializes this Seller to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Seller&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.storeName, storeName) || other.storeName == storeName)&&(identical(other.storeSlug, storeSlug) || other.storeSlug == storeSlug)&&(identical(other.storeLogo, storeLogo) || other.storeLogo == storeLogo)&&(identical(other.storeBanner, storeBanner) || other.storeBanner == storeBanner)&&(identical(other.storeDescription, storeDescription) || other.storeDescription == storeDescription)&&(identical(other.businessRegistration, businessRegistration) || other.businessRegistration == businessRegistration)&&(identical(other.businessLicenseUrl, businessLicenseUrl) || other.businessLicenseUrl == businessLicenseUrl)&&(identical(other.verificationDocUrl, verificationDocUrl) || other.verificationDocUrl == verificationDocUrl)&&(identical(other.pharmacistName, pharmacistName) || other.pharmacistName == pharmacistName)&&(identical(other.pharmacistLicenseNumber, pharmacistLicenseNumber) || other.pharmacistLicenseNumber == pharmacistLicenseNumber)&&(identical(other.pharmacyLicenseNumber, pharmacyLicenseNumber) || other.pharmacyLicenseNumber == pharmacyLicenseNumber)&&const DeepCollectionEquality().equals(other.operatingHours, operatingHours)&&(identical(other.taxId, taxId) || other.taxId == taxId)&&(identical(other.businessAddress, businessAddress) || other.businessAddress == businessAddress)&&(identical(other.businessPhone, businessPhone) || other.businessPhone == businessPhone)&&(identical(other.businessEmail, businessEmail) || other.businessEmail == businessEmail)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.bankAccountName, bankAccountName) || other.bankAccountName == bankAccountName)&&(identical(other.bankAccountNumber, bankAccountNumber) || other.bankAccountNumber == bankAccountNumber)&&(identical(other.bankBranchCode, bankBranchCode) || other.bankBranchCode == bankBranchCode)&&(identical(other.commissionRate, commissionRate) || other.commissionRate == commissionRate)&&(identical(other.approvalStatus, approvalStatus) || other.approvalStatus == approvalStatus)&&(identical(other.approvedBy, approvedBy) || other.approvedBy == approvedBy)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.totalReviews, totalReviews) || other.totalReviews == totalReviews)&&(identical(other.totalRevenue, totalRevenue) || other.totalRevenue == totalRevenue)&&(identical(other.totalOrders, totalOrders) || other.totalOrders == totalOrders)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.hidePrices, hidePrices) || other.hidePrices == hidePrices)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,userId,storeName,storeSlug,storeLogo,storeBanner,storeDescription,businessRegistration,businessLicenseUrl,verificationDocUrl,pharmacistName,pharmacistLicenseNumber,pharmacyLicenseNumber,const DeepCollectionEquality().hash(operatingHours),taxId,businessAddress,businessPhone,businessEmail,bankName,bankAccountName,bankAccountNumber,bankBranchCode,commissionRate,approvalStatus,approvedBy,approvedAt,rejectionReason,isFeatured,rating,totalReviews,totalRevenue,totalOrders,latitude,longitude,hidePrices,createdAt,updatedAt]);

@override
String toString() {
  return 'Seller(id: $id, userId: $userId, storeName: $storeName, storeSlug: $storeSlug, storeLogo: $storeLogo, storeBanner: $storeBanner, storeDescription: $storeDescription, businessRegistration: $businessRegistration, businessLicenseUrl: $businessLicenseUrl, verificationDocUrl: $verificationDocUrl, pharmacistName: $pharmacistName, pharmacistLicenseNumber: $pharmacistLicenseNumber, pharmacyLicenseNumber: $pharmacyLicenseNumber, operatingHours: $operatingHours, taxId: $taxId, businessAddress: $businessAddress, businessPhone: $businessPhone, businessEmail: $businessEmail, bankName: $bankName, bankAccountName: $bankAccountName, bankAccountNumber: $bankAccountNumber, bankBranchCode: $bankBranchCode, commissionRate: $commissionRate, approvalStatus: $approvalStatus, approvedBy: $approvedBy, approvedAt: $approvedAt, rejectionReason: $rejectionReason, isFeatured: $isFeatured, rating: $rating, totalReviews: $totalReviews, totalRevenue: $totalRevenue, totalOrders: $totalOrders, latitude: $latitude, longitude: $longitude, hidePrices: $hidePrices, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $SellerCopyWith<$Res>  {
  factory $SellerCopyWith(Seller value, $Res Function(Seller) _then) = _$SellerCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'store_name') String storeName,@JsonKey(name: 'store_slug') String storeSlug,@JsonKey(name: 'store_logo') String? storeLogo,@JsonKey(name: 'store_banner') String? storeBanner,@JsonKey(name: 'store_description') String? storeDescription,@JsonKey(name: 'business_registration') String? businessRegistration,@JsonKey(name: 'business_license_url') String? businessLicenseUrl,@JsonKey(name: 'verification_doc_url') String? verificationDocUrl,@JsonKey(name: 'pharmacist_name') String? pharmacistName,@JsonKey(name: 'pharmacist_license_number') String? pharmacistLicenseNumber,@JsonKey(name: 'pharmacy_license_number') String? pharmacyLicenseNumber,@JsonKey(name: 'operating_hours') Map<String, dynamic>? operatingHours,@JsonKey(name: 'tax_id') String? taxId,@JsonKey(name: 'business_address') String? businessAddress,@JsonKey(name: 'business_phone') String? businessPhone,@JsonKey(name: 'business_email') String? businessEmail,@JsonKey(name: 'bank_name') String? bankName,@JsonKey(name: 'bank_account_name') String? bankAccountName,@JsonKey(name: 'bank_account_number') String? bankAccountNumber,@JsonKey(name: 'bank_branch_code') String? bankBranchCode,@JsonKey(name: 'commission_rate') double commissionRate,@JsonKey(name: 'approval_status') String approvalStatus,@JsonKey(name: 'approved_by') String? approvedBy,@JsonKey(name: 'approved_at') DateTime? approvedAt,@JsonKey(name: 'rejection_reason') String? rejectionReason,@JsonKey(name: 'is_featured') bool isFeatured, double rating,@JsonKey(name: 'total_reviews') int totalReviews,@JsonKey(name: 'total_revenue') double totalRevenue,@JsonKey(name: 'total_orders') int totalOrders,@JsonKey(name: 'latitude') double? latitude,@JsonKey(name: 'longitude') double? longitude,@JsonKey(name: 'hide_prices') bool hidePrices,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$SellerCopyWithImpl<$Res>
    implements $SellerCopyWith<$Res> {
  _$SellerCopyWithImpl(this._self, this._then);

  final Seller _self;
  final $Res Function(Seller) _then;

/// Create a copy of Seller
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? storeName = null,Object? storeSlug = null,Object? storeLogo = freezed,Object? storeBanner = freezed,Object? storeDescription = freezed,Object? businessRegistration = freezed,Object? businessLicenseUrl = freezed,Object? verificationDocUrl = freezed,Object? pharmacistName = freezed,Object? pharmacistLicenseNumber = freezed,Object? pharmacyLicenseNumber = freezed,Object? operatingHours = freezed,Object? taxId = freezed,Object? businessAddress = freezed,Object? businessPhone = freezed,Object? businessEmail = freezed,Object? bankName = freezed,Object? bankAccountName = freezed,Object? bankAccountNumber = freezed,Object? bankBranchCode = freezed,Object? commissionRate = null,Object? approvalStatus = null,Object? approvedBy = freezed,Object? approvedAt = freezed,Object? rejectionReason = freezed,Object? isFeatured = null,Object? rating = null,Object? totalReviews = null,Object? totalRevenue = null,Object? totalOrders = null,Object? latitude = freezed,Object? longitude = freezed,Object? hidePrices = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,storeName: null == storeName ? _self.storeName : storeName // ignore: cast_nullable_to_non_nullable
as String,storeSlug: null == storeSlug ? _self.storeSlug : storeSlug // ignore: cast_nullable_to_non_nullable
as String,storeLogo: freezed == storeLogo ? _self.storeLogo : storeLogo // ignore: cast_nullable_to_non_nullable
as String?,storeBanner: freezed == storeBanner ? _self.storeBanner : storeBanner // ignore: cast_nullable_to_non_nullable
as String?,storeDescription: freezed == storeDescription ? _self.storeDescription : storeDescription // ignore: cast_nullable_to_non_nullable
as String?,businessRegistration: freezed == businessRegistration ? _self.businessRegistration : businessRegistration // ignore: cast_nullable_to_non_nullable
as String?,businessLicenseUrl: freezed == businessLicenseUrl ? _self.businessLicenseUrl : businessLicenseUrl // ignore: cast_nullable_to_non_nullable
as String?,verificationDocUrl: freezed == verificationDocUrl ? _self.verificationDocUrl : verificationDocUrl // ignore: cast_nullable_to_non_nullable
as String?,pharmacistName: freezed == pharmacistName ? _self.pharmacistName : pharmacistName // ignore: cast_nullable_to_non_nullable
as String?,pharmacistLicenseNumber: freezed == pharmacistLicenseNumber ? _self.pharmacistLicenseNumber : pharmacistLicenseNumber // ignore: cast_nullable_to_non_nullable
as String?,pharmacyLicenseNumber: freezed == pharmacyLicenseNumber ? _self.pharmacyLicenseNumber : pharmacyLicenseNumber // ignore: cast_nullable_to_non_nullable
as String?,operatingHours: freezed == operatingHours ? _self.operatingHours : operatingHours // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,taxId: freezed == taxId ? _self.taxId : taxId // ignore: cast_nullable_to_non_nullable
as String?,businessAddress: freezed == businessAddress ? _self.businessAddress : businessAddress // ignore: cast_nullable_to_non_nullable
as String?,businessPhone: freezed == businessPhone ? _self.businessPhone : businessPhone // ignore: cast_nullable_to_non_nullable
as String?,businessEmail: freezed == businessEmail ? _self.businessEmail : businessEmail // ignore: cast_nullable_to_non_nullable
as String?,bankName: freezed == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String?,bankAccountName: freezed == bankAccountName ? _self.bankAccountName : bankAccountName // ignore: cast_nullable_to_non_nullable
as String?,bankAccountNumber: freezed == bankAccountNumber ? _self.bankAccountNumber : bankAccountNumber // ignore: cast_nullable_to_non_nullable
as String?,bankBranchCode: freezed == bankBranchCode ? _self.bankBranchCode : bankBranchCode // ignore: cast_nullable_to_non_nullable
as String?,commissionRate: null == commissionRate ? _self.commissionRate : commissionRate // ignore: cast_nullable_to_non_nullable
as double,approvalStatus: null == approvalStatus ? _self.approvalStatus : approvalStatus // ignore: cast_nullable_to_non_nullable
as String,approvedBy: freezed == approvedBy ? _self.approvedBy : approvedBy // ignore: cast_nullable_to_non_nullable
as String?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,totalReviews: null == totalReviews ? _self.totalReviews : totalReviews // ignore: cast_nullable_to_non_nullable
as int,totalRevenue: null == totalRevenue ? _self.totalRevenue : totalRevenue // ignore: cast_nullable_to_non_nullable
as double,totalOrders: null == totalOrders ? _self.totalOrders : totalOrders // ignore: cast_nullable_to_non_nullable
as int,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,hidePrices: null == hidePrices ? _self.hidePrices : hidePrices // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Seller].
extension SellerPatterns on Seller {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Seller value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Seller() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Seller value)  $default,){
final _that = this;
switch (_that) {
case _Seller():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Seller value)?  $default,){
final _that = this;
switch (_that) {
case _Seller() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'store_name')  String storeName, @JsonKey(name: 'store_slug')  String storeSlug, @JsonKey(name: 'store_logo')  String? storeLogo, @JsonKey(name: 'store_banner')  String? storeBanner, @JsonKey(name: 'store_description')  String? storeDescription, @JsonKey(name: 'business_registration')  String? businessRegistration, @JsonKey(name: 'business_license_url')  String? businessLicenseUrl, @JsonKey(name: 'verification_doc_url')  String? verificationDocUrl, @JsonKey(name: 'pharmacist_name')  String? pharmacistName, @JsonKey(name: 'pharmacist_license_number')  String? pharmacistLicenseNumber, @JsonKey(name: 'pharmacy_license_number')  String? pharmacyLicenseNumber, @JsonKey(name: 'operating_hours')  Map<String, dynamic>? operatingHours, @JsonKey(name: 'tax_id')  String? taxId, @JsonKey(name: 'business_address')  String? businessAddress, @JsonKey(name: 'business_phone')  String? businessPhone, @JsonKey(name: 'business_email')  String? businessEmail, @JsonKey(name: 'bank_name')  String? bankName, @JsonKey(name: 'bank_account_name')  String? bankAccountName, @JsonKey(name: 'bank_account_number')  String? bankAccountNumber, @JsonKey(name: 'bank_branch_code')  String? bankBranchCode, @JsonKey(name: 'commission_rate')  double commissionRate, @JsonKey(name: 'approval_status')  String approvalStatus, @JsonKey(name: 'approved_by')  String? approvedBy, @JsonKey(name: 'approved_at')  DateTime? approvedAt, @JsonKey(name: 'rejection_reason')  String? rejectionReason, @JsonKey(name: 'is_featured')  bool isFeatured,  double rating, @JsonKey(name: 'total_reviews')  int totalReviews, @JsonKey(name: 'total_revenue')  double totalRevenue, @JsonKey(name: 'total_orders')  int totalOrders, @JsonKey(name: 'latitude')  double? latitude, @JsonKey(name: 'longitude')  double? longitude, @JsonKey(name: 'hide_prices')  bool hidePrices, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Seller() when $default != null:
return $default(_that.id,_that.userId,_that.storeName,_that.storeSlug,_that.storeLogo,_that.storeBanner,_that.storeDescription,_that.businessRegistration,_that.businessLicenseUrl,_that.verificationDocUrl,_that.pharmacistName,_that.pharmacistLicenseNumber,_that.pharmacyLicenseNumber,_that.operatingHours,_that.taxId,_that.businessAddress,_that.businessPhone,_that.businessEmail,_that.bankName,_that.bankAccountName,_that.bankAccountNumber,_that.bankBranchCode,_that.commissionRate,_that.approvalStatus,_that.approvedBy,_that.approvedAt,_that.rejectionReason,_that.isFeatured,_that.rating,_that.totalReviews,_that.totalRevenue,_that.totalOrders,_that.latitude,_that.longitude,_that.hidePrices,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'store_name')  String storeName, @JsonKey(name: 'store_slug')  String storeSlug, @JsonKey(name: 'store_logo')  String? storeLogo, @JsonKey(name: 'store_banner')  String? storeBanner, @JsonKey(name: 'store_description')  String? storeDescription, @JsonKey(name: 'business_registration')  String? businessRegistration, @JsonKey(name: 'business_license_url')  String? businessLicenseUrl, @JsonKey(name: 'verification_doc_url')  String? verificationDocUrl, @JsonKey(name: 'pharmacist_name')  String? pharmacistName, @JsonKey(name: 'pharmacist_license_number')  String? pharmacistLicenseNumber, @JsonKey(name: 'pharmacy_license_number')  String? pharmacyLicenseNumber, @JsonKey(name: 'operating_hours')  Map<String, dynamic>? operatingHours, @JsonKey(name: 'tax_id')  String? taxId, @JsonKey(name: 'business_address')  String? businessAddress, @JsonKey(name: 'business_phone')  String? businessPhone, @JsonKey(name: 'business_email')  String? businessEmail, @JsonKey(name: 'bank_name')  String? bankName, @JsonKey(name: 'bank_account_name')  String? bankAccountName, @JsonKey(name: 'bank_account_number')  String? bankAccountNumber, @JsonKey(name: 'bank_branch_code')  String? bankBranchCode, @JsonKey(name: 'commission_rate')  double commissionRate, @JsonKey(name: 'approval_status')  String approvalStatus, @JsonKey(name: 'approved_by')  String? approvedBy, @JsonKey(name: 'approved_at')  DateTime? approvedAt, @JsonKey(name: 'rejection_reason')  String? rejectionReason, @JsonKey(name: 'is_featured')  bool isFeatured,  double rating, @JsonKey(name: 'total_reviews')  int totalReviews, @JsonKey(name: 'total_revenue')  double totalRevenue, @JsonKey(name: 'total_orders')  int totalOrders, @JsonKey(name: 'latitude')  double? latitude, @JsonKey(name: 'longitude')  double? longitude, @JsonKey(name: 'hide_prices')  bool hidePrices, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Seller():
return $default(_that.id,_that.userId,_that.storeName,_that.storeSlug,_that.storeLogo,_that.storeBanner,_that.storeDescription,_that.businessRegistration,_that.businessLicenseUrl,_that.verificationDocUrl,_that.pharmacistName,_that.pharmacistLicenseNumber,_that.pharmacyLicenseNumber,_that.operatingHours,_that.taxId,_that.businessAddress,_that.businessPhone,_that.businessEmail,_that.bankName,_that.bankAccountName,_that.bankAccountNumber,_that.bankBranchCode,_that.commissionRate,_that.approvalStatus,_that.approvedBy,_that.approvedAt,_that.rejectionReason,_that.isFeatured,_that.rating,_that.totalReviews,_that.totalRevenue,_that.totalOrders,_that.latitude,_that.longitude,_that.hidePrices,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'store_name')  String storeName, @JsonKey(name: 'store_slug')  String storeSlug, @JsonKey(name: 'store_logo')  String? storeLogo, @JsonKey(name: 'store_banner')  String? storeBanner, @JsonKey(name: 'store_description')  String? storeDescription, @JsonKey(name: 'business_registration')  String? businessRegistration, @JsonKey(name: 'business_license_url')  String? businessLicenseUrl, @JsonKey(name: 'verification_doc_url')  String? verificationDocUrl, @JsonKey(name: 'pharmacist_name')  String? pharmacistName, @JsonKey(name: 'pharmacist_license_number')  String? pharmacistLicenseNumber, @JsonKey(name: 'pharmacy_license_number')  String? pharmacyLicenseNumber, @JsonKey(name: 'operating_hours')  Map<String, dynamic>? operatingHours, @JsonKey(name: 'tax_id')  String? taxId, @JsonKey(name: 'business_address')  String? businessAddress, @JsonKey(name: 'business_phone')  String? businessPhone, @JsonKey(name: 'business_email')  String? businessEmail, @JsonKey(name: 'bank_name')  String? bankName, @JsonKey(name: 'bank_account_name')  String? bankAccountName, @JsonKey(name: 'bank_account_number')  String? bankAccountNumber, @JsonKey(name: 'bank_branch_code')  String? bankBranchCode, @JsonKey(name: 'commission_rate')  double commissionRate, @JsonKey(name: 'approval_status')  String approvalStatus, @JsonKey(name: 'approved_by')  String? approvedBy, @JsonKey(name: 'approved_at')  DateTime? approvedAt, @JsonKey(name: 'rejection_reason')  String? rejectionReason, @JsonKey(name: 'is_featured')  bool isFeatured,  double rating, @JsonKey(name: 'total_reviews')  int totalReviews, @JsonKey(name: 'total_revenue')  double totalRevenue, @JsonKey(name: 'total_orders')  int totalOrders, @JsonKey(name: 'latitude')  double? latitude, @JsonKey(name: 'longitude')  double? longitude, @JsonKey(name: 'hide_prices')  bool hidePrices, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Seller() when $default != null:
return $default(_that.id,_that.userId,_that.storeName,_that.storeSlug,_that.storeLogo,_that.storeBanner,_that.storeDescription,_that.businessRegistration,_that.businessLicenseUrl,_that.verificationDocUrl,_that.pharmacistName,_that.pharmacistLicenseNumber,_that.pharmacyLicenseNumber,_that.operatingHours,_that.taxId,_that.businessAddress,_that.businessPhone,_that.businessEmail,_that.bankName,_that.bankAccountName,_that.bankAccountNumber,_that.bankBranchCode,_that.commissionRate,_that.approvalStatus,_that.approvedBy,_that.approvedAt,_that.rejectionReason,_that.isFeatured,_that.rating,_that.totalReviews,_that.totalRevenue,_that.totalOrders,_that.latitude,_that.longitude,_that.hidePrices,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Seller implements Seller {
  const _Seller({required this.id, @JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'store_name') required this.storeName, @JsonKey(name: 'store_slug') required this.storeSlug, @JsonKey(name: 'store_logo') this.storeLogo, @JsonKey(name: 'store_banner') this.storeBanner, @JsonKey(name: 'store_description') this.storeDescription, @JsonKey(name: 'business_registration') this.businessRegistration, @JsonKey(name: 'business_license_url') this.businessLicenseUrl, @JsonKey(name: 'verification_doc_url') this.verificationDocUrl, @JsonKey(name: 'pharmacist_name') this.pharmacistName, @JsonKey(name: 'pharmacist_license_number') this.pharmacistLicenseNumber, @JsonKey(name: 'pharmacy_license_number') this.pharmacyLicenseNumber, @JsonKey(name: 'operating_hours') final  Map<String, dynamic>? operatingHours, @JsonKey(name: 'tax_id') this.taxId, @JsonKey(name: 'business_address') this.businessAddress, @JsonKey(name: 'business_phone') this.businessPhone, @JsonKey(name: 'business_email') this.businessEmail, @JsonKey(name: 'bank_name') this.bankName, @JsonKey(name: 'bank_account_name') this.bankAccountName, @JsonKey(name: 'bank_account_number') this.bankAccountNumber, @JsonKey(name: 'bank_branch_code') this.bankBranchCode, @JsonKey(name: 'commission_rate') this.commissionRate = 10.00, @JsonKey(name: 'approval_status') this.approvalStatus = 'pending', @JsonKey(name: 'approved_by') this.approvedBy, @JsonKey(name: 'approved_at') this.approvedAt, @JsonKey(name: 'rejection_reason') this.rejectionReason, @JsonKey(name: 'is_featured') this.isFeatured = false, this.rating = 0.0, @JsonKey(name: 'total_reviews') this.totalReviews = 0, @JsonKey(name: 'total_revenue') this.totalRevenue = 0.0, @JsonKey(name: 'total_orders') this.totalOrders = 0, @JsonKey(name: 'latitude') this.latitude, @JsonKey(name: 'longitude') this.longitude, @JsonKey(name: 'hide_prices') this.hidePrices = false, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt}): _operatingHours = operatingHours;
  factory _Seller.fromJson(Map<String, dynamic> json) => _$SellerFromJson(json);

@override final  String id;
@override@JsonKey(name: 'user_id') final  String userId;
@override@JsonKey(name: 'store_name') final  String storeName;
@override@JsonKey(name: 'store_slug') final  String storeSlug;
@override@JsonKey(name: 'store_logo') final  String? storeLogo;
@override@JsonKey(name: 'store_banner') final  String? storeBanner;
@override@JsonKey(name: 'store_description') final  String? storeDescription;
@override@JsonKey(name: 'business_registration') final  String? businessRegistration;
@override@JsonKey(name: 'business_license_url') final  String? businessLicenseUrl;
@override@JsonKey(name: 'verification_doc_url') final  String? verificationDocUrl;
@override@JsonKey(name: 'pharmacist_name') final  String? pharmacistName;
@override@JsonKey(name: 'pharmacist_license_number') final  String? pharmacistLicenseNumber;
@override@JsonKey(name: 'pharmacy_license_number') final  String? pharmacyLicenseNumber;
 final  Map<String, dynamic>? _operatingHours;
@override@JsonKey(name: 'operating_hours') Map<String, dynamic>? get operatingHours {
  final value = _operatingHours;
  if (value == null) return null;
  if (_operatingHours is EqualUnmodifiableMapView) return _operatingHours;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey(name: 'tax_id') final  String? taxId;
@override@JsonKey(name: 'business_address') final  String? businessAddress;
@override@JsonKey(name: 'business_phone') final  String? businessPhone;
@override@JsonKey(name: 'business_email') final  String? businessEmail;
@override@JsonKey(name: 'bank_name') final  String? bankName;
@override@JsonKey(name: 'bank_account_name') final  String? bankAccountName;
@override@JsonKey(name: 'bank_account_number') final  String? bankAccountNumber;
@override@JsonKey(name: 'bank_branch_code') final  String? bankBranchCode;
@override@JsonKey(name: 'commission_rate') final  double commissionRate;
@override@JsonKey(name: 'approval_status') final  String approvalStatus;
@override@JsonKey(name: 'approved_by') final  String? approvedBy;
@override@JsonKey(name: 'approved_at') final  DateTime? approvedAt;
@override@JsonKey(name: 'rejection_reason') final  String? rejectionReason;
@override@JsonKey(name: 'is_featured') final  bool isFeatured;
@override@JsonKey() final  double rating;
@override@JsonKey(name: 'total_reviews') final  int totalReviews;
@override@JsonKey(name: 'total_revenue') final  double totalRevenue;
@override@JsonKey(name: 'total_orders') final  int totalOrders;
@override@JsonKey(name: 'latitude') final  double? latitude;
@override@JsonKey(name: 'longitude') final  double? longitude;
@override@JsonKey(name: 'hide_prices') final  bool hidePrices;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of Seller
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SellerCopyWith<_Seller> get copyWith => __$SellerCopyWithImpl<_Seller>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SellerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Seller&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.storeName, storeName) || other.storeName == storeName)&&(identical(other.storeSlug, storeSlug) || other.storeSlug == storeSlug)&&(identical(other.storeLogo, storeLogo) || other.storeLogo == storeLogo)&&(identical(other.storeBanner, storeBanner) || other.storeBanner == storeBanner)&&(identical(other.storeDescription, storeDescription) || other.storeDescription == storeDescription)&&(identical(other.businessRegistration, businessRegistration) || other.businessRegistration == businessRegistration)&&(identical(other.businessLicenseUrl, businessLicenseUrl) || other.businessLicenseUrl == businessLicenseUrl)&&(identical(other.verificationDocUrl, verificationDocUrl) || other.verificationDocUrl == verificationDocUrl)&&(identical(other.pharmacistName, pharmacistName) || other.pharmacistName == pharmacistName)&&(identical(other.pharmacistLicenseNumber, pharmacistLicenseNumber) || other.pharmacistLicenseNumber == pharmacistLicenseNumber)&&(identical(other.pharmacyLicenseNumber, pharmacyLicenseNumber) || other.pharmacyLicenseNumber == pharmacyLicenseNumber)&&const DeepCollectionEquality().equals(other._operatingHours, _operatingHours)&&(identical(other.taxId, taxId) || other.taxId == taxId)&&(identical(other.businessAddress, businessAddress) || other.businessAddress == businessAddress)&&(identical(other.businessPhone, businessPhone) || other.businessPhone == businessPhone)&&(identical(other.businessEmail, businessEmail) || other.businessEmail == businessEmail)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.bankAccountName, bankAccountName) || other.bankAccountName == bankAccountName)&&(identical(other.bankAccountNumber, bankAccountNumber) || other.bankAccountNumber == bankAccountNumber)&&(identical(other.bankBranchCode, bankBranchCode) || other.bankBranchCode == bankBranchCode)&&(identical(other.commissionRate, commissionRate) || other.commissionRate == commissionRate)&&(identical(other.approvalStatus, approvalStatus) || other.approvalStatus == approvalStatus)&&(identical(other.approvedBy, approvedBy) || other.approvedBy == approvedBy)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.totalReviews, totalReviews) || other.totalReviews == totalReviews)&&(identical(other.totalRevenue, totalRevenue) || other.totalRevenue == totalRevenue)&&(identical(other.totalOrders, totalOrders) || other.totalOrders == totalOrders)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.hidePrices, hidePrices) || other.hidePrices == hidePrices)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,userId,storeName,storeSlug,storeLogo,storeBanner,storeDescription,businessRegistration,businessLicenseUrl,verificationDocUrl,pharmacistName,pharmacistLicenseNumber,pharmacyLicenseNumber,const DeepCollectionEquality().hash(_operatingHours),taxId,businessAddress,businessPhone,businessEmail,bankName,bankAccountName,bankAccountNumber,bankBranchCode,commissionRate,approvalStatus,approvedBy,approvedAt,rejectionReason,isFeatured,rating,totalReviews,totalRevenue,totalOrders,latitude,longitude,hidePrices,createdAt,updatedAt]);

@override
String toString() {
  return 'Seller(id: $id, userId: $userId, storeName: $storeName, storeSlug: $storeSlug, storeLogo: $storeLogo, storeBanner: $storeBanner, storeDescription: $storeDescription, businessRegistration: $businessRegistration, businessLicenseUrl: $businessLicenseUrl, verificationDocUrl: $verificationDocUrl, pharmacistName: $pharmacistName, pharmacistLicenseNumber: $pharmacistLicenseNumber, pharmacyLicenseNumber: $pharmacyLicenseNumber, operatingHours: $operatingHours, taxId: $taxId, businessAddress: $businessAddress, businessPhone: $businessPhone, businessEmail: $businessEmail, bankName: $bankName, bankAccountName: $bankAccountName, bankAccountNumber: $bankAccountNumber, bankBranchCode: $bankBranchCode, commissionRate: $commissionRate, approvalStatus: $approvalStatus, approvedBy: $approvedBy, approvedAt: $approvedAt, rejectionReason: $rejectionReason, isFeatured: $isFeatured, rating: $rating, totalReviews: $totalReviews, totalRevenue: $totalRevenue, totalOrders: $totalOrders, latitude: $latitude, longitude: $longitude, hidePrices: $hidePrices, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$SellerCopyWith<$Res> implements $SellerCopyWith<$Res> {
  factory _$SellerCopyWith(_Seller value, $Res Function(_Seller) _then) = __$SellerCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'store_name') String storeName,@JsonKey(name: 'store_slug') String storeSlug,@JsonKey(name: 'store_logo') String? storeLogo,@JsonKey(name: 'store_banner') String? storeBanner,@JsonKey(name: 'store_description') String? storeDescription,@JsonKey(name: 'business_registration') String? businessRegistration,@JsonKey(name: 'business_license_url') String? businessLicenseUrl,@JsonKey(name: 'verification_doc_url') String? verificationDocUrl,@JsonKey(name: 'pharmacist_name') String? pharmacistName,@JsonKey(name: 'pharmacist_license_number') String? pharmacistLicenseNumber,@JsonKey(name: 'pharmacy_license_number') String? pharmacyLicenseNumber,@JsonKey(name: 'operating_hours') Map<String, dynamic>? operatingHours,@JsonKey(name: 'tax_id') String? taxId,@JsonKey(name: 'business_address') String? businessAddress,@JsonKey(name: 'business_phone') String? businessPhone,@JsonKey(name: 'business_email') String? businessEmail,@JsonKey(name: 'bank_name') String? bankName,@JsonKey(name: 'bank_account_name') String? bankAccountName,@JsonKey(name: 'bank_account_number') String? bankAccountNumber,@JsonKey(name: 'bank_branch_code') String? bankBranchCode,@JsonKey(name: 'commission_rate') double commissionRate,@JsonKey(name: 'approval_status') String approvalStatus,@JsonKey(name: 'approved_by') String? approvedBy,@JsonKey(name: 'approved_at') DateTime? approvedAt,@JsonKey(name: 'rejection_reason') String? rejectionReason,@JsonKey(name: 'is_featured') bool isFeatured, double rating,@JsonKey(name: 'total_reviews') int totalReviews,@JsonKey(name: 'total_revenue') double totalRevenue,@JsonKey(name: 'total_orders') int totalOrders,@JsonKey(name: 'latitude') double? latitude,@JsonKey(name: 'longitude') double? longitude,@JsonKey(name: 'hide_prices') bool hidePrices,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$SellerCopyWithImpl<$Res>
    implements _$SellerCopyWith<$Res> {
  __$SellerCopyWithImpl(this._self, this._then);

  final _Seller _self;
  final $Res Function(_Seller) _then;

/// Create a copy of Seller
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? storeName = null,Object? storeSlug = null,Object? storeLogo = freezed,Object? storeBanner = freezed,Object? storeDescription = freezed,Object? businessRegistration = freezed,Object? businessLicenseUrl = freezed,Object? verificationDocUrl = freezed,Object? pharmacistName = freezed,Object? pharmacistLicenseNumber = freezed,Object? pharmacyLicenseNumber = freezed,Object? operatingHours = freezed,Object? taxId = freezed,Object? businessAddress = freezed,Object? businessPhone = freezed,Object? businessEmail = freezed,Object? bankName = freezed,Object? bankAccountName = freezed,Object? bankAccountNumber = freezed,Object? bankBranchCode = freezed,Object? commissionRate = null,Object? approvalStatus = null,Object? approvedBy = freezed,Object? approvedAt = freezed,Object? rejectionReason = freezed,Object? isFeatured = null,Object? rating = null,Object? totalReviews = null,Object? totalRevenue = null,Object? totalOrders = null,Object? latitude = freezed,Object? longitude = freezed,Object? hidePrices = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_Seller(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,storeName: null == storeName ? _self.storeName : storeName // ignore: cast_nullable_to_non_nullable
as String,storeSlug: null == storeSlug ? _self.storeSlug : storeSlug // ignore: cast_nullable_to_non_nullable
as String,storeLogo: freezed == storeLogo ? _self.storeLogo : storeLogo // ignore: cast_nullable_to_non_nullable
as String?,storeBanner: freezed == storeBanner ? _self.storeBanner : storeBanner // ignore: cast_nullable_to_non_nullable
as String?,storeDescription: freezed == storeDescription ? _self.storeDescription : storeDescription // ignore: cast_nullable_to_non_nullable
as String?,businessRegistration: freezed == businessRegistration ? _self.businessRegistration : businessRegistration // ignore: cast_nullable_to_non_nullable
as String?,businessLicenseUrl: freezed == businessLicenseUrl ? _self.businessLicenseUrl : businessLicenseUrl // ignore: cast_nullable_to_non_nullable
as String?,verificationDocUrl: freezed == verificationDocUrl ? _self.verificationDocUrl : verificationDocUrl // ignore: cast_nullable_to_non_nullable
as String?,pharmacistName: freezed == pharmacistName ? _self.pharmacistName : pharmacistName // ignore: cast_nullable_to_non_nullable
as String?,pharmacistLicenseNumber: freezed == pharmacistLicenseNumber ? _self.pharmacistLicenseNumber : pharmacistLicenseNumber // ignore: cast_nullable_to_non_nullable
as String?,pharmacyLicenseNumber: freezed == pharmacyLicenseNumber ? _self.pharmacyLicenseNumber : pharmacyLicenseNumber // ignore: cast_nullable_to_non_nullable
as String?,operatingHours: freezed == operatingHours ? _self._operatingHours : operatingHours // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,taxId: freezed == taxId ? _self.taxId : taxId // ignore: cast_nullable_to_non_nullable
as String?,businessAddress: freezed == businessAddress ? _self.businessAddress : businessAddress // ignore: cast_nullable_to_non_nullable
as String?,businessPhone: freezed == businessPhone ? _self.businessPhone : businessPhone // ignore: cast_nullable_to_non_nullable
as String?,businessEmail: freezed == businessEmail ? _self.businessEmail : businessEmail // ignore: cast_nullable_to_non_nullable
as String?,bankName: freezed == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String?,bankAccountName: freezed == bankAccountName ? _self.bankAccountName : bankAccountName // ignore: cast_nullable_to_non_nullable
as String?,bankAccountNumber: freezed == bankAccountNumber ? _self.bankAccountNumber : bankAccountNumber // ignore: cast_nullable_to_non_nullable
as String?,bankBranchCode: freezed == bankBranchCode ? _self.bankBranchCode : bankBranchCode // ignore: cast_nullable_to_non_nullable
as String?,commissionRate: null == commissionRate ? _self.commissionRate : commissionRate // ignore: cast_nullable_to_non_nullable
as double,approvalStatus: null == approvalStatus ? _self.approvalStatus : approvalStatus // ignore: cast_nullable_to_non_nullable
as String,approvedBy: freezed == approvedBy ? _self.approvedBy : approvedBy // ignore: cast_nullable_to_non_nullable
as String?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,totalReviews: null == totalReviews ? _self.totalReviews : totalReviews // ignore: cast_nullable_to_non_nullable
as int,totalRevenue: null == totalRevenue ? _self.totalRevenue : totalRevenue // ignore: cast_nullable_to_non_nullable
as double,totalOrders: null == totalOrders ? _self.totalOrders : totalOrders // ignore: cast_nullable_to_non_nullable
as int,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,hidePrices: null == hidePrices ? _self.hidePrices : hidePrices // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
