// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Category _$CategoryFromJson(Map<String, dynamic> json) => _Category(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  image: json['image'] as String?,
  parentId: json['parent_id'] as String?,
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
  status: json['status'] as String? ?? 'active',
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$CategoryToJson(_Category instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'image': instance.image,
  'parent_id': instance.parentId,
  'sort_order': instance.sortOrder,
  'status': instance.status,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

_Brand _$BrandFromJson(Map<String, dynamic> json) => _Brand(
  id: json['id'] as String,
  name: json['name'] as String,
  slug: json['slug'] as String,
  logo: json['logo'] as String?,
  description: json['description'] as String?,
  isActive: json['is_active'] as bool? ?? true,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$BrandToJson(_Brand instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'slug': instance.slug,
  'logo': instance.logo,
  'description': instance.description,
  'is_active': instance.isActive,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

_Product _$ProductFromJson(Map<String, dynamic> json) => _Product(
  id: json['id'] as String,
  sellerId: json['seller_id'] as String,
  categoryId: json['category_id'] as String?,
  brandId: json['brand_id'] as String?,
  name: json['name'] as String,
  slug: json['slug'] as String?,
  sku: json['sku'] as String?,
  description: json['description'] as String?,
  shortDescription: json['short_description'] as String?,
  price: (json['price'] as num).toDouble(),
  discountPrice: (json['discount_price'] as num?)?.toDouble(),
  discountStart: json['discount_start'] == null
      ? null
      : DateTime.parse(json['discount_start'] as String),
  discountEnd: json['discount_end'] == null
      ? null
      : DateTime.parse(json['discount_end'] as String),
  costPrice: (json['cost_price'] as num?)?.toDouble(),
  quantity: (json['quantity'] as num?)?.toInt() ?? 0,
  lowStockThreshold: (json['low_stock_threshold'] as num?)?.toInt(),
  weight: (json['weight'] as num?)?.toDouble(),
  length: (json['length'] as num?)?.toDouble(),
  width: (json['width'] as num?)?.toDouble(),
  height: (json['height'] as num?)?.toDouble(),
  dosage: json['dosage'] as String?,
  expiryDate: json['expiry_date'] == null
      ? null
      : DateTime.parse(json['expiry_date'] as String),
  manufacturer: json['manufacturer'] as String?,
  prescriptionRequired: json['prescription_required'] as bool? ?? false,
  isFeatured: json['is_featured'] as bool? ?? false,
  isPublished: json['is_published'] as bool? ?? true,
  isBoosted: json['is_boosted'] as bool? ?? false,
  boostStart: json['boost_start'] == null
      ? null
      : DateTime.parse(json['boost_start'] as String),
  boostEnd: json['boost_end'] == null
      ? null
      : DateTime.parse(json['boost_end'] as String),
  approvalStatus: json['approval_status'] as String? ?? 'pending',
  approvedBy: json['approved_by'] as String?,
  approvedAt: json['approved_at'] == null
      ? null
      : DateTime.parse(json['approved_at'] as String),
  rejectionReason: json['rejection_reason'] as String?,
  views: (json['views'] as num?)?.toInt() ?? 0,
  rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
  reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
  images:
      (json['images'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  soldCount: (json['sold_count'] as num?)?.toInt() ?? 0,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  categories: json['categories'] == null
      ? null
      : Category.fromJson(json['categories'] as Map<String, dynamic>),
  sellers: json['sellers'] == null
      ? null
      : Seller.fromJson(json['sellers'] as Map<String, dynamic>),
  variantOptions: (json['variant_options'] as List<dynamic>?)
      ?.map((e) => VariantOption.fromJson(e as Map<String, dynamic>))
      .toList(),
  variantCombinations: (json['variant_combinations'] as List<dynamic>?)
      ?.map((e) => VariantCombination.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ProductToJson(_Product instance) => <String, dynamic>{
  'id': instance.id,
  'seller_id': instance.sellerId,
  'category_id': instance.categoryId,
  'brand_id': instance.brandId,
  'name': instance.name,
  'slug': instance.slug,
  'sku': instance.sku,
  'description': instance.description,
  'short_description': instance.shortDescription,
  'price': instance.price,
  'discount_price': instance.discountPrice,
  'discount_start': instance.discountStart?.toIso8601String(),
  'discount_end': instance.discountEnd?.toIso8601String(),
  'cost_price': instance.costPrice,
  'quantity': instance.quantity,
  'low_stock_threshold': instance.lowStockThreshold,
  'weight': instance.weight,
  'length': instance.length,
  'width': instance.width,
  'height': instance.height,
  'dosage': instance.dosage,
  'expiry_date': instance.expiryDate?.toIso8601String(),
  'manufacturer': instance.manufacturer,
  'prescription_required': instance.prescriptionRequired,
  'is_featured': instance.isFeatured,
  'is_published': instance.isPublished,
  'is_boosted': instance.isBoosted,
  'boost_start': instance.boostStart?.toIso8601String(),
  'boost_end': instance.boostEnd?.toIso8601String(),
  'approval_status': instance.approvalStatus,
  'approved_by': instance.approvedBy,
  'approved_at': instance.approvedAt?.toIso8601String(),
  'rejection_reason': instance.rejectionReason,
  'views': instance.views,
  'rating': instance.rating,
  'review_count': instance.reviewCount,
  'images': instance.images,
  'sold_count': instance.soldCount,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
  'categories': instance.categories?.toJson(),
  'sellers': instance.sellers?.toJson(),
  'variant_options': instance.variantOptions?.map((e) => e.toJson()).toList(),
  'variant_combinations': instance.variantCombinations
      ?.map((e) => e.toJson())
      .toList(),
};

_VariantOption _$VariantOptionFromJson(Map<String, dynamic> json) =>
    _VariantOption(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      optionName: json['option_name'] as String,
      optionPosition: (json['option_position'] as num).toInt(),
    );

Map<String, dynamic> _$VariantOptionToJson(_VariantOption instance) =>
    <String, dynamic>{
      'id': instance.id,
      'product_id': instance.productId,
      'option_name': instance.optionName,
      'option_position': instance.optionPosition,
    };

_VariantValue _$VariantValueFromJson(Map<String, dynamic> json) =>
    _VariantValue(
      id: json['id'] as String,
      variantOptionId: json['variant_option_id'] as String,
      valueName: json['value_name'] as String,
      valuePosition: (json['value_position'] as num).toInt(),
    );

Map<String, dynamic> _$VariantValueToJson(_VariantValue instance) =>
    <String, dynamic>{
      'id': instance.id,
      'variant_option_id': instance.variantOptionId,
      'value_name': instance.valueName,
      'value_position': instance.valuePosition,
    };

_VariantCombination _$VariantCombinationFromJson(Map<String, dynamic> json) =>
    _VariantCombination(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      sku: json['sku'] as String,
      price: (json['price'] as num).toDouble(),
      stockQuantity: (json['stock_quantity'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$VariantCombinationToJson(_VariantCombination instance) =>
    <String, dynamic>{
      'id': instance.id,
      'product_id': instance.productId,
      'sku': instance.sku,
      'price': instance.price,
      'stock_quantity': instance.stockQuantity,
      'image_url': instance.imageUrl,
      'is_active': instance.isActive,
    };

_Attribute _$AttributeFromJson(Map<String, dynamic> json) => _Attribute(
  id: json['id'] as String,
  name: json['name'] as String,
  type: json['type'] as String? ?? 'text',
  isFilterable: json['is_filterable'] as bool? ?? true,
);

Map<String, dynamic> _$AttributeToJson(_Attribute instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': instance.type,
      'is_filterable': instance.isFilterable,
    };

_AttributeValue _$AttributeValueFromJson(Map<String, dynamic> json) =>
    _AttributeValue(
      id: json['id'] as String,
      attributeId: json['attribute_id'] as String,
      value: json['value'] as String,
      colorCode: json['color_code'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$AttributeValueToJson(_AttributeValue instance) =>
    <String, dynamic>{
      'id': instance.id,
      'attribute_id': instance.attributeId,
      'value': instance.value,
      'color_code': instance.colorCode,
      'sort_order': instance.sortOrder,
    };

_ProductParams _$ProductParamsFromJson(Map<String, dynamic> json) =>
    _ProductParams(
      sellerId: json['sellerId'] as String?,
      categoryId: json['categoryId'] as String?,
      search: json['search'] as String?,
      minPrice: (json['minPrice'] as num?)?.toDouble(),
      maxPrice: (json['maxPrice'] as num?)?.toDouble(),
      minRating: (json['minRating'] as num?)?.toDouble(),
      prescriptionRequired: json['prescriptionRequired'] as bool?,
      inStock: json['inStock'] as bool?,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      isPublished: json['isPublished'] as bool? ?? true,
    );

Map<String, dynamic> _$ProductParamsToJson(_ProductParams instance) =>
    <String, dynamic>{
      'sellerId': instance.sellerId,
      'categoryId': instance.categoryId,
      'search': instance.search,
      'minPrice': instance.minPrice,
      'maxPrice': instance.maxPrice,
      'minRating': instance.minRating,
      'prescriptionRequired': instance.prescriptionRequired,
      'inStock': instance.inStock,
      'page': instance.page,
      'limit': instance.limit,
      'isPublished': instance.isPublished,
    };
