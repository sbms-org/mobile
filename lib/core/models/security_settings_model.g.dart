// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'security_settings_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SecuritySettings _$SecuritySettingsFromJson(
  Map<String, dynamic> json,
) => _SecuritySettings(
  twoFactorEnabled: json['two_factor_enabled'] as bool? ?? false,
  smsVerificationEnabled: json['sms_verification_enabled'] as bool? ?? true,
  emailVerificationEnabled: json['email_verification_enabled'] as bool? ?? true,
  hideOrderHistory: json['hide_order_history'] as bool? ?? false,
  dataSharingEnabled: json['data_sharing_enabled'] as bool? ?? true,
  locationServicesEnabled: json['location_services_enabled'] as bool? ?? true,
  appLockPin: json['app_lock_pin'] as String?,
  appLockEnabled: json['app_lock_enabled'] as bool? ?? false,
  appLockSetAt: json['app_lock_set_at'] == null
      ? null
      : DateTime.parse(json['app_lock_set_at'] as String),
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$SecuritySettingsToJson(_SecuritySettings instance) =>
    <String, dynamic>{
      'two_factor_enabled': instance.twoFactorEnabled,
      'sms_verification_enabled': instance.smsVerificationEnabled,
      'email_verification_enabled': instance.emailVerificationEnabled,
      'hide_order_history': instance.hideOrderHistory,
      'data_sharing_enabled': instance.dataSharingEnabled,
      'location_services_enabled': instance.locationServicesEnabled,
      'app_lock_pin': instance.appLockPin,
      'app_lock_enabled': instance.appLockEnabled,
      'app_lock_set_at': instance.appLockSetAt?.toIso8601String(),
      'is_active': instance.isActive,
    };
