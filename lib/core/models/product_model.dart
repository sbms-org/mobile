import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:servicebook/core/models/profile_model.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

class ProductJsonConverter
    implements JsonConverter<Product, Map<String, dynamic>> {
  const ProductJsonConverter();

  @override
  Product fromJson(Map<String, dynamic> json) => Product.fromJson(json);

  @override
  Map<String, dynamic> toJson(Product object) => object.toJson();
}

class ProductNullableJsonConverter
    implements JsonConverter<Product?, Map<String, dynamic>?> {
  const ProductNullableJsonConverter();

  @override
  Product? fromJson(Map<String, dynamic>? json) =>
      json == null ? null : Product.fromJson(json);

  @override
  Map<String, dynamic>? toJson(Product? object) => object?.toJson();
}

@freezed
abstract class Category with _$Category {
  const factory Category({
    required String id,
    required String name,
    String? description,
    String? image,
    @JsonKey(name: 'parent_id') String? parentId,
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
    @Default('active') String status,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _Category;

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);
}

@freezed
abstract class Brand with _$Brand {
  const factory Brand({
    required String id,
    required String name,
    required String slug,
    String? logo,
    String? description,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _Brand;

  factory Brand.fromJson(Map<String, dynamic> json) => _$BrandFromJson(json);
}

@freezed
abstract class Product with _$Product {
  @JsonSerializable(explicitToJson: true)
  const factory Product({
    required String id,
    @JsonKey(name: 'seller_id') required String sellerId,
    @JsonKey(name: 'category_id') String? categoryId,
    @JsonKey(name: 'brand_id') String? brandId,
    required String name,
    String? slug,
    String? sku,
    String? description,
    @JsonKey(name: 'short_description') String? shortDescription,
    required double price,
    @JsonKey(name: 'discount_price') double? discountPrice,
    @JsonKey(name: 'discount_start') DateTime? discountStart,
    @JsonKey(name: 'discount_end') DateTime? discountEnd,
    @JsonKey(name: 'cost_price') double? costPrice,
    @Default(0) int quantity,
    @JsonKey(name: 'low_stock_threshold') int? lowStockThreshold,
    double? weight,
    double? length,
    double? width,
    double? height,

    // Pharmacy specific fields
    String? dosage,
    @JsonKey(name: 'expiry_date') DateTime? expiryDate,
    String? manufacturer,
    @JsonKey(name: 'prescription_required')
    @Default(false)
    bool prescriptionRequired,

    @JsonKey(name: 'is_featured') @Default(false) bool isFeatured,
    @JsonKey(name: 'is_published') @Default(true) bool isPublished,
    @JsonKey(name: 'is_boosted') @Default(false) bool isBoosted,
    @JsonKey(name: 'boost_start') DateTime? boostStart,
    @JsonKey(name: 'boost_end') DateTime? boostEnd,
    @JsonKey(name: 'approval_status') @Default('pending') String approvalStatus,
    @JsonKey(name: 'approved_by') String? approvedBy,
    @JsonKey(name: 'approved_at') DateTime? approvedAt,
    @JsonKey(name: 'rejection_reason') String? rejectionReason,
    @Default(0) int views,
    @Default(0.0) double rating,
    @JsonKey(name: 'review_count') @Default(0) int reviewCount,
    @Default([]) List<String> images,
    @JsonKey(name: 'sold_count') @Default(0) int soldCount,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    Category? categories,
    Seller? sellers,
    @JsonKey(name: 'variant_options') List<VariantOption>? variantOptions,
    @JsonKey(name: 'variant_combinations')
    List<VariantCombination>? variantCombinations,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(_normalizeProductJson(json));
}

Map<String, dynamic> _normalizeProductJson(Map<String, dynamic> json) {
  if (json['images'] != null && json['images'] is List) {
    final list = json['images'] as List;
    json['images'] = list.whereType<String>().toList();
  }
  return json;
}

@freezed
abstract class VariantOption with _$VariantOption {
  const factory VariantOption({
    required String id,
    @JsonKey(name: 'product_id') required String productId,
    @JsonKey(name: 'option_name') required String optionName,
    @JsonKey(name: 'option_position') required int optionPosition,
  }) = _VariantOption;

  factory VariantOption.fromJson(Map<String, dynamic> json) =>
      _$VariantOptionFromJson(json);
}

@freezed
abstract class VariantValue with _$VariantValue {
  const factory VariantValue({
    required String id,
    @JsonKey(name: 'variant_option_id') required String variantOptionId,
    @JsonKey(name: 'value_name') required String valueName,
    @JsonKey(name: 'value_position') required int valuePosition,
  }) = _VariantValue;

  factory VariantValue.fromJson(Map<String, dynamic> json) =>
      _$VariantValueFromJson(json);
}

@freezed
abstract class VariantCombination with _$VariantCombination {
  const factory VariantCombination({
    required String id,
    @JsonKey(name: 'product_id') required String productId,
    required String sku,
    required double price,
    @JsonKey(name: 'stock_quantity') @Default(0) int stockQuantity,
    @JsonKey(name: 'image_url') String? imageUrl,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
  }) = _VariantCombination;

  factory VariantCombination.fromJson(Map<String, dynamic> json) =>
      _$VariantCombinationFromJson(json);
}

@freezed
abstract class Attribute with _$Attribute {
  const factory Attribute({
    required String id,
    required String name,
    @Default('text') String type,
    @JsonKey(name: 'is_filterable') @Default(true) bool isFilterable,
  }) = _Attribute;

  factory Attribute.fromJson(Map<String, dynamic> json) =>
      _$AttributeFromJson(json);
}

@freezed
abstract class AttributeValue with _$AttributeValue {
  const factory AttributeValue({
    required String id,
    @JsonKey(name: 'attribute_id') required String attributeId,
    required String value,
    @JsonKey(name: 'color_code') String? colorCode,
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
  }) = _AttributeValue;

  factory AttributeValue.fromJson(Map<String, dynamic> json) =>
      _$AttributeValueFromJson(json);
}

@freezed
abstract class ProductParams with _$ProductParams {
  const factory ProductParams({
    String? sellerId,
    String? categoryId,
    String? search,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    bool? prescriptionRequired,
    bool? inStock,
    @Default(1) int page,
    @Default(20) int limit,
    @Default(true) bool isPublished,
  }) = _ProductParams;

  factory ProductParams.fromJson(Map<String, dynamic> json) =>
      _$ProductParamsFromJson(json);
}
