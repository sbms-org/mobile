// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_review_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SellerReview _$SellerReviewFromJson(Map<String, dynamic> json) =>
    _SellerReview(
      id: json['id'] as String,
      sellerId: json['seller_id'] as String,
      userId: json['user_id'] as String,
      orderId: json['order_id'] as String,
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      user: json['user'] == null
          ? null
          : SellerReviewUser.fromJson(json['user'] as Map<String, dynamic>),
      seller: json['seller'] == null
          ? null
          : Seller.fromJson(json['seller'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SellerReviewToJson(_SellerReview instance) =>
    <String, dynamic>{
      'id': instance.id,
      'seller_id': instance.sellerId,
      'user_id': instance.userId,
      'order_id': instance.orderId,
      'rating': instance.rating,
      'comment': instance.comment,
      'created_at': instance.createdAt.toIso8601String(),
      'user': instance.user,
      'seller': instance.seller,
    };

_SellerReviewUser _$SellerReviewUserFromJson(Map<String, dynamic> json) =>
    _SellerReviewUser(
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      profilePictureUrl: json['profile_picture_url'] as String?,
    );

Map<String, dynamic> _$SellerReviewUserToJson(_SellerReviewUser instance) =>
    <String, dynamic>{
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'profile_picture_url': instance.profilePictureUrl,
    };
