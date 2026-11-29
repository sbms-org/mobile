import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_model.freezed.dart';
part 'profile_model.g.dart';

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String id,
    required String email,
    @JsonKey(name: 'first_name') String? firstName,
    @JsonKey(name: 'last_name') String? lastName,
    String? phone,
    @Default('customer') String role,
    @JsonKey(name: 'profile_picture_url') String? profilePictureUrl,
    @JsonKey(name: 'fcm_token') String? fcmToken,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
  @JsonKey(name: 'created_at') DateTime? createdAt,
  @JsonKey(name: 'latitude') double? latitude,
  @JsonKey(name: 'longitude') double? longitude,

  // Security & Privacy fields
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

  Seller? pharmacy,
}) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);
}

// Pharmacy is an alias for Seller for backward compatibility
typedef Pharmacy = Seller;

@freezed
abstract class Seller with _$Seller {
  const factory Seller({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'store_name') required String storeName,
    @JsonKey(name: 'store_slug') required String storeSlug,
    @JsonKey(name: 'store_logo') String? storeLogo,
    @JsonKey(name: 'store_banner') String? storeBanner,
    @JsonKey(name: 'store_description') String? storeDescription,
    @JsonKey(name: 'business_registration') String? businessRegistration,
    @JsonKey(name: 'business_license_url') String? businessLicenseUrl,
    @JsonKey(name: 'verification_doc_url') String? verificationDocUrl,
    @JsonKey(name: 'pharmacist_name') String? pharmacistName,
    @JsonKey(name: 'pharmacist_license_number') String? pharmacistLicenseNumber,
    @JsonKey(name: 'pharmacy_license_number') String? pharmacyLicenseNumber,
    @JsonKey(name: 'operating_hours') Map<String, dynamic>? operatingHours,
    @JsonKey(name: 'tax_id') String? taxId,
    @JsonKey(name: 'business_address') String? businessAddress,
    @JsonKey(name: 'business_phone') String? businessPhone,
    @JsonKey(name: 'business_email') String? businessEmail,
    @JsonKey(name: 'bank_name') String? bankName,
    @JsonKey(name: 'bank_account_name') String? bankAccountName,
    @JsonKey(name: 'bank_account_number') String? bankAccountNumber,
    @JsonKey(name: 'bank_branch_code') String? bankBranchCode,
    @JsonKey(name: 'commission_rate') @Default(10.00) double commissionRate,
    @JsonKey(name: 'approval_status') @Default('pending') String approvalStatus,
    @JsonKey(name: 'approved_by') String? approvedBy,
    @JsonKey(name: 'approved_at') DateTime? approvedAt,
    @JsonKey(name: 'rejection_reason') String? rejectionReason,
    @JsonKey(name: 'is_featured') @Default(false) bool isFeatured,
    @Default(0.0) double rating,
    @JsonKey(name: 'total_reviews') @Default(0) int totalReviews,
    @JsonKey(name: 'total_revenue') @Default(0.0) double totalRevenue,
    @JsonKey(name: 'total_orders') @Default(0) int totalOrders,
    @JsonKey(name: 'latitude') double? latitude,
    @JsonKey(name: 'longitude') double? longitude,
    @JsonKey(name: 'hide_prices') @Default(false) bool hidePrices,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _Seller;

  factory Seller.fromJson(Map<String, dynamic> json) => _$SellerFromJson(json);
}
