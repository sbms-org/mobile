import 'package:freezed_annotation/freezed_annotation.dart';

part 'promotion_model.freezed.dart';
part 'promotion_model.g.dart';

@freezed
abstract class Promotion with _$Promotion {
  const factory Promotion({
    required String id,
    required String title,
    String? description,
    @JsonKey(name: 'banner_id') String? bannerId,
    @Default('draft') String status,
    @JsonKey(name: 'start_date') required DateTime startDate,
    @JsonKey(name: 'end_date') required DateTime endDate,
    @JsonKey(name: 'created_by') String? createdBy,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _Promotion;

  factory Promotion.fromJson(Map<String, dynamic> json) =>
      _$PromotionFromJson(json);
}

@freezed
abstract class OfferProduct with _$OfferProduct {
  const factory OfferProduct({
    required String id,
    @JsonKey(name: 'product_id') required String productId,
    @JsonKey(name: 'promotion_id') required String promotionId,
    @JsonKey(name: 'pharmacy_id') required String pharmacyId,
    @JsonKey(name: 'discount_type') @Default('percentage') String discountType,
    @JsonKey(name: 'discount_value') required double discountValue,
    @JsonKey(name: 'original_price') required double originalPrice,
    @JsonKey(name: 'offer_price') required double offerPrice,
    @JsonKey(name: 'max_quantity') int? maxQuantity,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _OfferProduct;

  factory OfferProduct.fromJson(Map<String, dynamic> json) =>
      _$OfferProductFromJson(json);
}
