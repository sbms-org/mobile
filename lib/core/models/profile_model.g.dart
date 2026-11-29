// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  id: json['id'] as String,
  email: json['email'] as String,
  firstName: json['first_name'] as String?,
  lastName: json['last_name'] as String?,
  phone: json['phone'] as String?,
  role: json['role'] as String? ?? 'customer',
  profilePictureUrl: json['profile_picture_url'] as String?,
  fcmToken: json['fcm_token'] as String?,
  isActive: json['is_active'] as bool? ?? true,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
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
  pharmacy: json['pharmacy'] == null
      ? null
      : Seller.fromJson(json['pharmacy'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'first_name': instance.firstName,
  'last_name': instance.lastName,
  'phone': instance.phone,
  'role': instance.role,
  'profile_picture_url': instance.profilePictureUrl,
  'fcm_token': instance.fcmToken,
  'is_active': instance.isActive,
  'created_at': instance.createdAt?.toIso8601String(),
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'two_factor_enabled': instance.twoFactorEnabled,
  'sms_verification_enabled': instance.smsVerificationEnabled,
  'email_verification_enabled': instance.emailVerificationEnabled,
  'hide_order_history': instance.hideOrderHistory,
  'data_sharing_enabled': instance.dataSharingEnabled,
  'location_services_enabled': instance.locationServicesEnabled,
  'app_lock_pin': instance.appLockPin,
  'app_lock_enabled': instance.appLockEnabled,
  'app_lock_set_at': instance.appLockSetAt?.toIso8601String(),
  'pharmacy': instance.pharmacy,
};

_Seller _$SellerFromJson(Map<String, dynamic> json) => _Seller(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  storeName: json['store_name'] as String,
  storeSlug: json['store_slug'] as String,
  storeLogo: json['store_logo'] as String?,
  storeBanner: json['store_banner'] as String?,
  storeDescription: json['store_description'] as String?,
  businessRegistration: json['business_registration'] as String?,
  businessLicenseUrl: json['business_license_url'] as String?,
  verificationDocUrl: json['verification_doc_url'] as String?,
  pharmacistName: json['pharmacist_name'] as String?,
  pharmacistLicenseNumber: json['pharmacist_license_number'] as String?,
  pharmacyLicenseNumber: json['pharmacy_license_number'] as String?,
  operatingHours: json['operating_hours'] as Map<String, dynamic>?,
  taxId: json['tax_id'] as String?,
  businessAddress: json['business_address'] as String?,
  businessPhone: json['business_phone'] as String?,
  businessEmail: json['business_email'] as String?,
  bankName: json['bank_name'] as String?,
  bankAccountName: json['bank_account_name'] as String?,
  bankAccountNumber: json['bank_account_number'] as String?,
  bankBranchCode: json['bank_branch_code'] as String?,
  commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 10.00,
  approvalStatus: json['approval_status'] as String? ?? 'pending',
  approvedBy: json['approved_by'] as String?,
  approvedAt: json['approved_at'] == null
      ? null
      : DateTime.parse(json['approved_at'] as String),
  rejectionReason: json['rejection_reason'] as String?,
  isFeatured: json['is_featured'] as bool? ?? false,
  rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
  totalReviews: (json['total_reviews'] as num?)?.toInt() ?? 0,
  totalRevenue: (json['total_revenue'] as num?)?.toDouble() ?? 0.0,
  totalOrders: (json['total_orders'] as num?)?.toInt() ?? 0,
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  hidePrices: json['hide_prices'] as bool? ?? false,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$SellerToJson(_Seller instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'store_name': instance.storeName,
  'store_slug': instance.storeSlug,
  'store_logo': instance.storeLogo,
  'store_banner': instance.storeBanner,
  'store_description': instance.storeDescription,
  'business_registration': instance.businessRegistration,
  'business_license_url': instance.businessLicenseUrl,
  'verification_doc_url': instance.verificationDocUrl,
  'pharmacist_name': instance.pharmacistName,
  'pharmacist_license_number': instance.pharmacistLicenseNumber,
  'pharmacy_license_number': instance.pharmacyLicenseNumber,
  'operating_hours': instance.operatingHours,
  'tax_id': instance.taxId,
  'business_address': instance.businessAddress,
  'business_phone': instance.businessPhone,
  'business_email': instance.businessEmail,
  'bank_name': instance.bankName,
  'bank_account_name': instance.bankAccountName,
  'bank_account_number': instance.bankAccountNumber,
  'bank_branch_code': instance.bankBranchCode,
  'commission_rate': instance.commissionRate,
  'approval_status': instance.approvalStatus,
  'approved_by': instance.approvedBy,
  'approved_at': instance.approvedAt?.toIso8601String(),
  'rejection_reason': instance.rejectionReason,
  'is_featured': instance.isFeatured,
  'rating': instance.rating,
  'total_reviews': instance.totalReviews,
  'total_revenue': instance.totalRevenue,
  'total_orders': instance.totalOrders,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'hide_prices': instance.hidePrices,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
