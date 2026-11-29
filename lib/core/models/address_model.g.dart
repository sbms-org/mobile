// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Address _$AddressFromJson(Map<String, dynamic> json) => _Address(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  fullName: json['full_name'] as String,
  phoneNumber: json['phone_number'] as String,
  addressLine1: json['address_line1'] as String,
  addressLine2: json['address_line2'] as String?,
  city: json['city'] as String,
  state: json['state'] as String?,
  postal_code: json['postal_code'] as String?,
  country: json['country'] as String? ?? 'Ethiopia',
  isDefault: json['is_default'] as bool? ?? false,
  type: json['type'] as String? ?? 'shipping',
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$AddressToJson(_Address instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'full_name': instance.fullName,
  'phone_number': instance.phoneNumber,
  'address_line1': instance.addressLine1,
  'address_line2': instance.addressLine2,
  'city': instance.city,
  'state': instance.state,
  'postal_code': instance.postal_code,
  'country': instance.country,
  'is_default': instance.isDefault,
  'type': instance.type,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
