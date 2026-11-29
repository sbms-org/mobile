import 'package:freezed_annotation/freezed_annotation.dart';

part 'security_settings_model.freezed.dart';
part 'security_settings_model.g.dart';

@freezed
abstract class SecuritySettings with _$SecuritySettings {
  const factory SecuritySettings({
    // @JsonKey(name: 'biometric_enabled') @Default(false) bool biometricEnabled,
    @JsonKey(name: 'two_factor_enabled') @Default(false) bool twoFactorEnabled,
    @JsonKey(name: 'sms_verification_enabled') @Default(true) bool smsVerificationEnabled,
    @JsonKey(name: 'email_verification_enabled') @Default(true) bool emailVerificationEnabled,
    @JsonKey(name: 'hide_order_history') @Default(false) bool hideOrderHistory,
    @JsonKey(name: 'data_sharing_enabled') @Default(true) bool dataSharingEnabled,
    @JsonKey(name: 'location_services_enabled') @Default(true) bool locationServicesEnabled,
    @JsonKey(name: 'app_lock_pin') String? appLockPin,
    @JsonKey(name: 'app_lock_enabled') @Default(false) bool appLockEnabled,
    @JsonKey(name: 'app_lock_set_at') DateTime? appLockSetAt,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
  }) = _SecuritySettings;

  factory SecuritySettings.fromJson(Map<String, dynamic> json) =>
      _$SecuritySettingsFromJson(json);
}
