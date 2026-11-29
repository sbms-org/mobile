import 'package:freezed_annotation/freezed_annotation.dart';
import 'profile_model.dart';

part 'seller_review_model.freezed.dart';
part 'seller_review_model.g.dart';

@freezed
abstract class SellerReview with _$SellerReview {
  const factory SellerReview({
    required String id,
    @JsonKey(name: 'seller_id') required String sellerId,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'order_id') required String orderId,
    required int rating,
    String? comment,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'user') SellerReviewUser? user,
    Seller? seller,
  }) = _SellerReview;

  factory SellerReview.fromJson(Map<String, dynamic> json) =>
      _$SellerReviewFromJson(json);
}

@freezed
abstract class SellerReviewUser with _$SellerReviewUser {
  const factory SellerReviewUser({
    @JsonKey(name: 'first_name') String? firstName,
    @JsonKey(name: 'last_name') String? lastName,
    @JsonKey(name: 'profile_picture_url') String? profilePictureUrl,
  }) = _SellerReviewUser;

  factory SellerReviewUser.fromJson(Map<String, dynamic> json) =>
      _$SellerReviewUserFromJson(json);
}
