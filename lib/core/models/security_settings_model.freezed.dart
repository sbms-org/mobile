// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'security_settings_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SecuritySettings {

// @JsonKey(name: 'biometric_enabled') @Default(false) bool biometricEnabled,
@JsonKey(name: 'two_factor_enabled') bool get twoFactorEnabled;@JsonKey(name: 'sms_verification_enabled') bool get smsVerificationEnabled;@JsonKey(name: 'email_verification_enabled') bool get emailVerificationEnabled;@JsonKey(name: 'hide_order_history') bool get hideOrderHistory;@JsonKey(name: 'data_sharing_enabled') bool get dataSharingEnabled;@JsonKey(name: 'location_services_enabled') bool get locationServicesEnabled;@JsonKey(name: 'app_lock_pin') String? get appLockPin;@JsonKey(name: 'app_lock_enabled') bool get appLockEnabled;@JsonKey(name: 'app_lock_set_at') DateTime? get appLockSetAt;@JsonKey(name: 'is_active') bool get isActive;
/// Create a copy of SecuritySettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SecuritySettingsCopyWith<SecuritySettings> get copyWith => _$SecuritySettingsCopyWithImpl<SecuritySettings>(this as SecuritySettings, _$identity);

  /// Serializes this SecuritySettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SecuritySettings&&(identical(other.twoFactorEnabled, twoFactorEnabled) || other.twoFactorEnabled == twoFactorEnabled)&&(identical(other.smsVerificationEnabled, smsVerificationEnabled) || other.smsVerificationEnabled == smsVerificationEnabled)&&(identical(other.emailVerificationEnabled, emailVerificationEnabled) || other.emailVerificationEnabled == emailVerificationEnabled)&&(identical(other.hideOrderHistory, hideOrderHistory) || other.hideOrderHistory == hideOrderHistory)&&(identical(other.dataSharingEnabled, dataSharingEnabled) || other.dataSharingEnabled == dataSharingEnabled)&&(identical(other.locationServicesEnabled, locationServicesEnabled) || other.locationServicesEnabled == locationServicesEnabled)&&(identical(other.appLockPin, appLockPin) || other.appLockPin == appLockPin)&&(identical(other.appLockEnabled, appLockEnabled) || other.appLockEnabled == appLockEnabled)&&(identical(other.appLockSetAt, appLockSetAt) || other.appLockSetAt == appLockSetAt)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,twoFactorEnabled,smsVerificationEnabled,emailVerificationEnabled,hideOrderHistory,dataSharingEnabled,locationServicesEnabled,appLockPin,appLockEnabled,appLockSetAt,isActive);

@override
String toString() {
  return 'SecuritySettings(twoFactorEnabled: $twoFactorEnabled, smsVerificationEnabled: $smsVerificationEnabled, emailVerificationEnabled: $emailVerificationEnabled, hideOrderHistory: $hideOrderHistory, dataSharingEnabled: $dataSharingEnabled, locationServicesEnabled: $locationServicesEnabled, appLockPin: $appLockPin, appLockEnabled: $appLockEnabled, appLockSetAt: $appLockSetAt, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $SecuritySettingsCopyWith<$Res>  {
  factory $SecuritySettingsCopyWith(SecuritySettings value, $Res Function(SecuritySettings) _then) = _$SecuritySettingsCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'two_factor_enabled') bool twoFactorEnabled,@JsonKey(name: 'sms_verification_enabled') bool smsVerificationEnabled,@JsonKey(name: 'email_verification_enabled') bool emailVerificationEnabled,@JsonKey(name: 'hide_order_history') bool hideOrderHistory,@JsonKey(name: 'data_sharing_enabled') bool dataSharingEnabled,@JsonKey(name: 'location_services_enabled') bool locationServicesEnabled,@JsonKey(name: 'app_lock_pin') String? appLockPin,@JsonKey(name: 'app_lock_enabled') bool appLockEnabled,@JsonKey(name: 'app_lock_set_at') DateTime? appLockSetAt,@JsonKey(name: 'is_active') bool isActive
});




}
/// @nodoc
class _$SecuritySettingsCopyWithImpl<$Res>
    implements $SecuritySettingsCopyWith<$Res> {
  _$SecuritySettingsCopyWithImpl(this._self, this._then);

  final SecuritySettings _self;
  final $Res Function(SecuritySettings) _then;

/// Create a copy of SecuritySettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? twoFactorEnabled = null,Object? smsVerificationEnabled = null,Object? emailVerificationEnabled = null,Object? hideOrderHistory = null,Object? dataSharingEnabled = null,Object? locationServicesEnabled = null,Object? appLockPin = freezed,Object? appLockEnabled = null,Object? appLockSetAt = freezed,Object? isActive = null,}) {
  return _then(_self.copyWith(
twoFactorEnabled: null == twoFactorEnabled ? _self.twoFactorEnabled : twoFactorEnabled // ignore: cast_nullable_to_non_nullable
as bool,smsVerificationEnabled: null == smsVerificationEnabled ? _self.smsVerificationEnabled : smsVerificationEnabled // ignore: cast_nullable_to_non_nullable
as bool,emailVerificationEnabled: null == emailVerificationEnabled ? _self.emailVerificationEnabled : emailVerificationEnabled // ignore: cast_nullable_to_non_nullable
as bool,hideOrderHistory: null == hideOrderHistory ? _self.hideOrderHistory : hideOrderHistory // ignore: cast_nullable_to_non_nullable
as bool,dataSharingEnabled: null == dataSharingEnabled ? _self.dataSharingEnabled : dataSharingEnabled // ignore: cast_nullable_to_non_nullable
as bool,locationServicesEnabled: null == locationServicesEnabled ? _self.locationServicesEnabled : locationServicesEnabled // ignore: cast_nullable_to_non_nullable
as bool,appLockPin: freezed == appLockPin ? _self.appLockPin : appLockPin // ignore: cast_nullable_to_non_nullable
as String?,appLockEnabled: null == appLockEnabled ? _self.appLockEnabled : appLockEnabled // ignore: cast_nullable_to_non_nullable
as bool,appLockSetAt: freezed == appLockSetAt ? _self.appLockSetAt : appLockSetAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SecuritySettings].
extension SecuritySettingsPatterns on SecuritySettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SecuritySettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SecuritySettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SecuritySettings value)  $default,){
final _that = this;
switch (_that) {
case _SecuritySettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SecuritySettings value)?  $default,){
final _that = this;
switch (_that) {
case _SecuritySettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'two_factor_enabled')  bool twoFactorEnabled, @JsonKey(name: 'sms_verification_enabled')  bool smsVerificationEnabled, @JsonKey(name: 'email_verification_enabled')  bool emailVerificationEnabled, @JsonKey(name: 'hide_order_history')  bool hideOrderHistory, @JsonKey(name: 'data_sharing_enabled')  bool dataSharingEnabled, @JsonKey(name: 'location_services_enabled')  bool locationServicesEnabled, @JsonKey(name: 'app_lock_pin')  String? appLockPin, @JsonKey(name: 'app_lock_enabled')  bool appLockEnabled, @JsonKey(name: 'app_lock_set_at')  DateTime? appLockSetAt, @JsonKey(name: 'is_active')  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SecuritySettings() when $default != null:
return $default(_that.twoFactorEnabled,_that.smsVerificationEnabled,_that.emailVerificationEnabled,_that.hideOrderHistory,_that.dataSharingEnabled,_that.locationServicesEnabled,_that.appLockPin,_that.appLockEnabled,_that.appLockSetAt,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'two_factor_enabled')  bool twoFactorEnabled, @JsonKey(name: 'sms_verification_enabled')  bool smsVerificationEnabled, @JsonKey(name: 'email_verification_enabled')  bool emailVerificationEnabled, @JsonKey(name: 'hide_order_history')  bool hideOrderHistory, @JsonKey(name: 'data_sharing_enabled')  bool dataSharingEnabled, @JsonKey(name: 'location_services_enabled')  bool locationServicesEnabled, @JsonKey(name: 'app_lock_pin')  String? appLockPin, @JsonKey(name: 'app_lock_enabled')  bool appLockEnabled, @JsonKey(name: 'app_lock_set_at')  DateTime? appLockSetAt, @JsonKey(name: 'is_active')  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _SecuritySettings():
return $default(_that.twoFactorEnabled,_that.smsVerificationEnabled,_that.emailVerificationEnabled,_that.hideOrderHistory,_that.dataSharingEnabled,_that.locationServicesEnabled,_that.appLockPin,_that.appLockEnabled,_that.appLockSetAt,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'two_factor_enabled')  bool twoFactorEnabled, @JsonKey(name: 'sms_verification_enabled')  bool smsVerificationEnabled, @JsonKey(name: 'email_verification_enabled')  bool emailVerificationEnabled, @JsonKey(name: 'hide_order_history')  bool hideOrderHistory, @JsonKey(name: 'data_sharing_enabled')  bool dataSharingEnabled, @JsonKey(name: 'location_services_enabled')  bool locationServicesEnabled, @JsonKey(name: 'app_lock_pin')  String? appLockPin, @JsonKey(name: 'app_lock_enabled')  bool appLockEnabled, @JsonKey(name: 'app_lock_set_at')  DateTime? appLockSetAt, @JsonKey(name: 'is_active')  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _SecuritySettings() when $default != null:
return $default(_that.twoFactorEnabled,_that.smsVerificationEnabled,_that.emailVerificationEnabled,_that.hideOrderHistory,_that.dataSharingEnabled,_that.locationServicesEnabled,_that.appLockPin,_that.appLockEnabled,_that.appLockSetAt,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SecuritySettings implements SecuritySettings {
  const _SecuritySettings({@JsonKey(name: 'two_factor_enabled') this.twoFactorEnabled = false, @JsonKey(name: 'sms_verification_enabled') this.smsVerificationEnabled = true, @JsonKey(name: 'email_verification_enabled') this.emailVerificationEnabled = true, @JsonKey(name: 'hide_order_history') this.hideOrderHistory = false, @JsonKey(name: 'data_sharing_enabled') this.dataSharingEnabled = true, @JsonKey(name: 'location_services_enabled') this.locationServicesEnabled = true, @JsonKey(name: 'app_lock_pin') this.appLockPin, @JsonKey(name: 'app_lock_enabled') this.appLockEnabled = false, @JsonKey(name: 'app_lock_set_at') this.appLockSetAt, @JsonKey(name: 'is_active') this.isActive = true});
  factory _SecuritySettings.fromJson(Map<String, dynamic> json) => _$SecuritySettingsFromJson(json);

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
@override@JsonKey(name: 'is_active') final  bool isActive;

/// Create a copy of SecuritySettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SecuritySettingsCopyWith<_SecuritySettings> get copyWith => __$SecuritySettingsCopyWithImpl<_SecuritySettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SecuritySettingsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SecuritySettings&&(identical(other.twoFactorEnabled, twoFactorEnabled) || other.twoFactorEnabled == twoFactorEnabled)&&(identical(other.smsVerificationEnabled, smsVerificationEnabled) || other.smsVerificationEnabled == smsVerificationEnabled)&&(identical(other.emailVerificationEnabled, emailVerificationEnabled) || other.emailVerificationEnabled == emailVerificationEnabled)&&(identical(other.hideOrderHistory, hideOrderHistory) || other.hideOrderHistory == hideOrderHistory)&&(identical(other.dataSharingEnabled, dataSharingEnabled) || other.dataSharingEnabled == dataSharingEnabled)&&(identical(other.locationServicesEnabled, locationServicesEnabled) || other.locationServicesEnabled == locationServicesEnabled)&&(identical(other.appLockPin, appLockPin) || other.appLockPin == appLockPin)&&(identical(other.appLockEnabled, appLockEnabled) || other.appLockEnabled == appLockEnabled)&&(identical(other.appLockSetAt, appLockSetAt) || other.appLockSetAt == appLockSetAt)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,twoFactorEnabled,smsVerificationEnabled,emailVerificationEnabled,hideOrderHistory,dataSharingEnabled,locationServicesEnabled,appLockPin,appLockEnabled,appLockSetAt,isActive);

@override
String toString() {
  return 'SecuritySettings(twoFactorEnabled: $twoFactorEnabled, smsVerificationEnabled: $smsVerificationEnabled, emailVerificationEnabled: $emailVerificationEnabled, hideOrderHistory: $hideOrderHistory, dataSharingEnabled: $dataSharingEnabled, locationServicesEnabled: $locationServicesEnabled, appLockPin: $appLockPin, appLockEnabled: $appLockEnabled, appLockSetAt: $appLockSetAt, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$SecuritySettingsCopyWith<$Res> implements $SecuritySettingsCopyWith<$Res> {
  factory _$SecuritySettingsCopyWith(_SecuritySettings value, $Res Function(_SecuritySettings) _then) = __$SecuritySettingsCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'two_factor_enabled') bool twoFactorEnabled,@JsonKey(name: 'sms_verification_enabled') bool smsVerificationEnabled,@JsonKey(name: 'email_verification_enabled') bool emailVerificationEnabled,@JsonKey(name: 'hide_order_history') bool hideOrderHistory,@JsonKey(name: 'data_sharing_enabled') bool dataSharingEnabled,@JsonKey(name: 'location_services_enabled') bool locationServicesEnabled,@JsonKey(name: 'app_lock_pin') String? appLockPin,@JsonKey(name: 'app_lock_enabled') bool appLockEnabled,@JsonKey(name: 'app_lock_set_at') DateTime? appLockSetAt,@JsonKey(name: 'is_active') bool isActive
});




}
/// @nodoc
class __$SecuritySettingsCopyWithImpl<$Res>
    implements _$SecuritySettingsCopyWith<$Res> {
  __$SecuritySettingsCopyWithImpl(this._self, this._then);

  final _SecuritySettings _self;
  final $Res Function(_SecuritySettings) _then;

/// Create a copy of SecuritySettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? twoFactorEnabled = null,Object? smsVerificationEnabled = null,Object? emailVerificationEnabled = null,Object? hideOrderHistory = null,Object? dataSharingEnabled = null,Object? locationServicesEnabled = null,Object? appLockPin = freezed,Object? appLockEnabled = null,Object? appLockSetAt = freezed,Object? isActive = null,}) {
  return _then(_SecuritySettings(
twoFactorEnabled: null == twoFactorEnabled ? _self.twoFactorEnabled : twoFactorEnabled // ignore: cast_nullable_to_non_nullable
as bool,smsVerificationEnabled: null == smsVerificationEnabled ? _self.smsVerificationEnabled : smsVerificationEnabled // ignore: cast_nullable_to_non_nullable
as bool,emailVerificationEnabled: null == emailVerificationEnabled ? _self.emailVerificationEnabled : emailVerificationEnabled // ignore: cast_nullable_to_non_nullable
as bool,hideOrderHistory: null == hideOrderHistory ? _self.hideOrderHistory : hideOrderHistory // ignore: cast_nullable_to_non_nullable
as bool,dataSharingEnabled: null == dataSharingEnabled ? _self.dataSharingEnabled : dataSharingEnabled // ignore: cast_nullable_to_non_nullable
as bool,locationServicesEnabled: null == locationServicesEnabled ? _self.locationServicesEnabled : locationServicesEnabled // ignore: cast_nullable_to_non_nullable
as bool,appLockPin: freezed == appLockPin ? _self.appLockPin : appLockPin // ignore: cast_nullable_to_non_nullable
as String?,appLockEnabled: null == appLockEnabled ? _self.appLockEnabled : appLockEnabled // ignore: cast_nullable_to_non_nullable
as bool,appLockSetAt: freezed == appLockSetAt ? _self.appLockSetAt : appLockSetAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
