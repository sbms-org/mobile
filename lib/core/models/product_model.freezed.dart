// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Category {

 String get id; String get name; String? get description; String? get image;@JsonKey(name: 'parent_id') String? get parentId;@JsonKey(name: 'sort_order') int get sortOrder; String get status;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryCopyWith<Category> get copyWith => _$CategoryCopyWithImpl<Category>(this as Category, _$identity);

  /// Serializes this Category to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Category&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.image, image) || other.image == image)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,description,image,parentId,sortOrder,status,createdAt,updatedAt);

@override
String toString() {
  return 'Category(id: $id, name: $name, description: $description, image: $image, parentId: $parentId, sortOrder: $sortOrder, status: $status, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $CategoryCopyWith<$Res>  {
  factory $CategoryCopyWith(Category value, $Res Function(Category) _then) = _$CategoryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, String? image,@JsonKey(name: 'parent_id') String? parentId,@JsonKey(name: 'sort_order') int sortOrder, String status,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$CategoryCopyWithImpl<$Res>
    implements $CategoryCopyWith<$Res> {
  _$CategoryCopyWithImpl(this._self, this._then);

  final Category _self;
  final $Res Function(Category) _then;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? image = freezed,Object? parentId = freezed,Object? sortOrder = null,Object? status = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Category].
extension CategoryPatterns on Category {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Category value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Category() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Category value)  $default,){
final _that = this;
switch (_that) {
case _Category():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Category value)?  $default,){
final _that = this;
switch (_that) {
case _Category() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? image, @JsonKey(name: 'parent_id')  String? parentId, @JsonKey(name: 'sort_order')  int sortOrder,  String status, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Category() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.image,_that.parentId,_that.sortOrder,_that.status,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? image, @JsonKey(name: 'parent_id')  String? parentId, @JsonKey(name: 'sort_order')  int sortOrder,  String status, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Category():
return $default(_that.id,_that.name,_that.description,_that.image,_that.parentId,_that.sortOrder,_that.status,_that.createdAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  String? image, @JsonKey(name: 'parent_id')  String? parentId, @JsonKey(name: 'sort_order')  int sortOrder,  String status, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Category() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.image,_that.parentId,_that.sortOrder,_that.status,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Category implements Category {
  const _Category({required this.id, required this.name, this.description, this.image, @JsonKey(name: 'parent_id') this.parentId, @JsonKey(name: 'sort_order') this.sortOrder = 0, this.status = 'active', @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _Category.fromJson(Map<String, dynamic> json) => _$CategoryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  String? image;
@override@JsonKey(name: 'parent_id') final  String? parentId;
@override@JsonKey(name: 'sort_order') final  int sortOrder;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryCopyWith<_Category> get copyWith => __$CategoryCopyWithImpl<_Category>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CategoryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Category&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.image, image) || other.image == image)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,description,image,parentId,sortOrder,status,createdAt,updatedAt);

@override
String toString() {
  return 'Category(id: $id, name: $name, description: $description, image: $image, parentId: $parentId, sortOrder: $sortOrder, status: $status, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CategoryCopyWith<$Res> implements $CategoryCopyWith<$Res> {
  factory _$CategoryCopyWith(_Category value, $Res Function(_Category) _then) = __$CategoryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, String? image,@JsonKey(name: 'parent_id') String? parentId,@JsonKey(name: 'sort_order') int sortOrder, String status,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$CategoryCopyWithImpl<$Res>
    implements _$CategoryCopyWith<$Res> {
  __$CategoryCopyWithImpl(this._self, this._then);

  final _Category _self;
  final $Res Function(_Category) _then;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? image = freezed,Object? parentId = freezed,Object? sortOrder = null,Object? status = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_Category(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$Brand {

 String get id; String get name; String get slug; String? get logo; String? get description;@JsonKey(name: 'is_active') bool get isActive;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of Brand
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandCopyWith<Brand> get copyWith => _$BrandCopyWithImpl<Brand>(this as Brand, _$identity);

  /// Serializes this Brand to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Brand&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.logo, logo) || other.logo == logo)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,logo,description,isActive,createdAt,updatedAt);

@override
String toString() {
  return 'Brand(id: $id, name: $name, slug: $slug, logo: $logo, description: $description, isActive: $isActive, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $BrandCopyWith<$Res>  {
  factory $BrandCopyWith(Brand value, $Res Function(Brand) _then) = _$BrandCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug, String? logo, String? description,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$BrandCopyWithImpl<$Res>
    implements $BrandCopyWith<$Res> {
  _$BrandCopyWithImpl(this._self, this._then);

  final Brand _self;
  final $Res Function(Brand) _then;

/// Create a copy of Brand
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? logo = freezed,Object? description = freezed,Object? isActive = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Brand].
extension BrandPatterns on Brand {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Brand value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Brand() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Brand value)  $default,){
final _that = this;
switch (_that) {
case _Brand():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Brand value)?  $default,){
final _that = this;
switch (_that) {
case _Brand() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String? logo,  String? description, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Brand() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.logo,_that.description,_that.isActive,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String? logo,  String? description, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Brand():
return $default(_that.id,_that.name,_that.slug,_that.logo,_that.description,_that.isActive,_that.createdAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String slug,  String? logo,  String? description, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Brand() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.logo,_that.description,_that.isActive,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Brand implements Brand {
  const _Brand({required this.id, required this.name, required this.slug, this.logo, this.description, @JsonKey(name: 'is_active') this.isActive = true, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _Brand.fromJson(Map<String, dynamic> json) => _$BrandFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;
@override final  String? logo;
@override final  String? description;
@override@JsonKey(name: 'is_active') final  bool isActive;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of Brand
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BrandCopyWith<_Brand> get copyWith => __$BrandCopyWithImpl<_Brand>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BrandToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Brand&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.logo, logo) || other.logo == logo)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,logo,description,isActive,createdAt,updatedAt);

@override
String toString() {
  return 'Brand(id: $id, name: $name, slug: $slug, logo: $logo, description: $description, isActive: $isActive, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$BrandCopyWith<$Res> implements $BrandCopyWith<$Res> {
  factory _$BrandCopyWith(_Brand value, $Res Function(_Brand) _then) = __$BrandCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug, String? logo, String? description,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$BrandCopyWithImpl<$Res>
    implements _$BrandCopyWith<$Res> {
  __$BrandCopyWithImpl(this._self, this._then);

  final _Brand _self;
  final $Res Function(_Brand) _then;

/// Create a copy of Brand
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? logo = freezed,Object? description = freezed,Object? isActive = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_Brand(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$Product {

 String get id;@JsonKey(name: 'seller_id') String get sellerId;@JsonKey(name: 'category_id') String? get categoryId;@JsonKey(name: 'brand_id') String? get brandId; String get name; String? get slug; String? get sku; String? get description;@JsonKey(name: 'short_description') String? get shortDescription; double get price;@JsonKey(name: 'discount_price') double? get discountPrice;@JsonKey(name: 'discount_start') DateTime? get discountStart;@JsonKey(name: 'discount_end') DateTime? get discountEnd;@JsonKey(name: 'cost_price') double? get costPrice; int get quantity;@JsonKey(name: 'low_stock_threshold') int? get lowStockThreshold; double? get weight; double? get length; double? get width; double? get height;// Pharmacy specific fields
 String? get dosage;@JsonKey(name: 'expiry_date') DateTime? get expiryDate; String? get manufacturer;@JsonKey(name: 'prescription_required') bool get prescriptionRequired;@JsonKey(name: 'is_featured') bool get isFeatured;@JsonKey(name: 'is_published') bool get isPublished;@JsonKey(name: 'is_boosted') bool get isBoosted;@JsonKey(name: 'boost_start') DateTime? get boostStart;@JsonKey(name: 'boost_end') DateTime? get boostEnd;@JsonKey(name: 'approval_status') String get approvalStatus;@JsonKey(name: 'approved_by') String? get approvedBy;@JsonKey(name: 'approved_at') DateTime? get approvedAt;@JsonKey(name: 'rejection_reason') String? get rejectionReason; int get views; double get rating;@JsonKey(name: 'review_count') int get reviewCount; List<String> get images;@JsonKey(name: 'sold_count') int get soldCount;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt; Category? get categories; Seller? get sellers;@JsonKey(name: 'variant_options') List<VariantOption>? get variantOptions;@JsonKey(name: 'variant_combinations') List<VariantCombination>? get variantCombinations;
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCopyWith<Product> get copyWith => _$ProductCopyWithImpl<Product>(this as Product, _$identity);

  /// Serializes this Product to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Product&&(identical(other.id, id) || other.id == id)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.brandId, brandId) || other.brandId == brandId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.description, description) || other.description == description)&&(identical(other.shortDescription, shortDescription) || other.shortDescription == shortDescription)&&(identical(other.price, price) || other.price == price)&&(identical(other.discountPrice, discountPrice) || other.discountPrice == discountPrice)&&(identical(other.discountStart, discountStart) || other.discountStart == discountStart)&&(identical(other.discountEnd, discountEnd) || other.discountEnd == discountEnd)&&(identical(other.costPrice, costPrice) || other.costPrice == costPrice)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.lowStockThreshold, lowStockThreshold) || other.lowStockThreshold == lowStockThreshold)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.length, length) || other.length == length)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.expiryDate, expiryDate) || other.expiryDate == expiryDate)&&(identical(other.manufacturer, manufacturer) || other.manufacturer == manufacturer)&&(identical(other.prescriptionRequired, prescriptionRequired) || other.prescriptionRequired == prescriptionRequired)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.isBoosted, isBoosted) || other.isBoosted == isBoosted)&&(identical(other.boostStart, boostStart) || other.boostStart == boostStart)&&(identical(other.boostEnd, boostEnd) || other.boostEnd == boostEnd)&&(identical(other.approvalStatus, approvalStatus) || other.approvalStatus == approvalStatus)&&(identical(other.approvedBy, approvedBy) || other.approvedBy == approvedBy)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.views, views) || other.views == views)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.reviewCount, reviewCount) || other.reviewCount == reviewCount)&&const DeepCollectionEquality().equals(other.images, images)&&(identical(other.soldCount, soldCount) || other.soldCount == soldCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.categories, categories) || other.categories == categories)&&(identical(other.sellers, sellers) || other.sellers == sellers)&&const DeepCollectionEquality().equals(other.variantOptions, variantOptions)&&const DeepCollectionEquality().equals(other.variantCombinations, variantCombinations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,sellerId,categoryId,brandId,name,slug,sku,description,shortDescription,price,discountPrice,discountStart,discountEnd,costPrice,quantity,lowStockThreshold,weight,length,width,height,dosage,expiryDate,manufacturer,prescriptionRequired,isFeatured,isPublished,isBoosted,boostStart,boostEnd,approvalStatus,approvedBy,approvedAt,rejectionReason,views,rating,reviewCount,const DeepCollectionEquality().hash(images),soldCount,createdAt,updatedAt,categories,sellers,const DeepCollectionEquality().hash(variantOptions),const DeepCollectionEquality().hash(variantCombinations)]);

@override
String toString() {
  return 'Product(id: $id, sellerId: $sellerId, categoryId: $categoryId, brandId: $brandId, name: $name, slug: $slug, sku: $sku, description: $description, shortDescription: $shortDescription, price: $price, discountPrice: $discountPrice, discountStart: $discountStart, discountEnd: $discountEnd, costPrice: $costPrice, quantity: $quantity, lowStockThreshold: $lowStockThreshold, weight: $weight, length: $length, width: $width, height: $height, dosage: $dosage, expiryDate: $expiryDate, manufacturer: $manufacturer, prescriptionRequired: $prescriptionRequired, isFeatured: $isFeatured, isPublished: $isPublished, isBoosted: $isBoosted, boostStart: $boostStart, boostEnd: $boostEnd, approvalStatus: $approvalStatus, approvedBy: $approvedBy, approvedAt: $approvedAt, rejectionReason: $rejectionReason, views: $views, rating: $rating, reviewCount: $reviewCount, images: $images, soldCount: $soldCount, createdAt: $createdAt, updatedAt: $updatedAt, categories: $categories, sellers: $sellers, variantOptions: $variantOptions, variantCombinations: $variantCombinations)';
}


}

/// @nodoc
abstract mixin class $ProductCopyWith<$Res>  {
  factory $ProductCopyWith(Product value, $Res Function(Product) _then) = _$ProductCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'seller_id') String sellerId,@JsonKey(name: 'category_id') String? categoryId,@JsonKey(name: 'brand_id') String? brandId, String name, String? slug, String? sku, String? description,@JsonKey(name: 'short_description') String? shortDescription, double price,@JsonKey(name: 'discount_price') double? discountPrice,@JsonKey(name: 'discount_start') DateTime? discountStart,@JsonKey(name: 'discount_end') DateTime? discountEnd,@JsonKey(name: 'cost_price') double? costPrice, int quantity,@JsonKey(name: 'low_stock_threshold') int? lowStockThreshold, double? weight, double? length, double? width, double? height, String? dosage,@JsonKey(name: 'expiry_date') DateTime? expiryDate, String? manufacturer,@JsonKey(name: 'prescription_required') bool prescriptionRequired,@JsonKey(name: 'is_featured') bool isFeatured,@JsonKey(name: 'is_published') bool isPublished,@JsonKey(name: 'is_boosted') bool isBoosted,@JsonKey(name: 'boost_start') DateTime? boostStart,@JsonKey(name: 'boost_end') DateTime? boostEnd,@JsonKey(name: 'approval_status') String approvalStatus,@JsonKey(name: 'approved_by') String? approvedBy,@JsonKey(name: 'approved_at') DateTime? approvedAt,@JsonKey(name: 'rejection_reason') String? rejectionReason, int views, double rating,@JsonKey(name: 'review_count') int reviewCount, List<String> images,@JsonKey(name: 'sold_count') int soldCount,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt, Category? categories, Seller? sellers,@JsonKey(name: 'variant_options') List<VariantOption>? variantOptions,@JsonKey(name: 'variant_combinations') List<VariantCombination>? variantCombinations
});


$CategoryCopyWith<$Res>? get categories;$SellerCopyWith<$Res>? get sellers;

}
/// @nodoc
class _$ProductCopyWithImpl<$Res>
    implements $ProductCopyWith<$Res> {
  _$ProductCopyWithImpl(this._self, this._then);

  final Product _self;
  final $Res Function(Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sellerId = null,Object? categoryId = freezed,Object? brandId = freezed,Object? name = null,Object? slug = freezed,Object? sku = freezed,Object? description = freezed,Object? shortDescription = freezed,Object? price = null,Object? discountPrice = freezed,Object? discountStart = freezed,Object? discountEnd = freezed,Object? costPrice = freezed,Object? quantity = null,Object? lowStockThreshold = freezed,Object? weight = freezed,Object? length = freezed,Object? width = freezed,Object? height = freezed,Object? dosage = freezed,Object? expiryDate = freezed,Object? manufacturer = freezed,Object? prescriptionRequired = null,Object? isFeatured = null,Object? isPublished = null,Object? isBoosted = null,Object? boostStart = freezed,Object? boostEnd = freezed,Object? approvalStatus = null,Object? approvedBy = freezed,Object? approvedAt = freezed,Object? rejectionReason = freezed,Object? views = null,Object? rating = null,Object? reviewCount = null,Object? images = null,Object? soldCount = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? categories = freezed,Object? sellers = freezed,Object? variantOptions = freezed,Object? variantCombinations = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,brandId: freezed == brandId ? _self.brandId : brandId // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,sku: freezed == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,shortDescription: freezed == shortDescription ? _self.shortDescription : shortDescription // ignore: cast_nullable_to_non_nullable
as String?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,discountPrice: freezed == discountPrice ? _self.discountPrice : discountPrice // ignore: cast_nullable_to_non_nullable
as double?,discountStart: freezed == discountStart ? _self.discountStart : discountStart // ignore: cast_nullable_to_non_nullable
as DateTime?,discountEnd: freezed == discountEnd ? _self.discountEnd : discountEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,costPrice: freezed == costPrice ? _self.costPrice : costPrice // ignore: cast_nullable_to_non_nullable
as double?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,lowStockThreshold: freezed == lowStockThreshold ? _self.lowStockThreshold : lowStockThreshold // ignore: cast_nullable_to_non_nullable
as int?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double?,length: freezed == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as double?,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,dosage: freezed == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String?,expiryDate: freezed == expiryDate ? _self.expiryDate : expiryDate // ignore: cast_nullable_to_non_nullable
as DateTime?,manufacturer: freezed == manufacturer ? _self.manufacturer : manufacturer // ignore: cast_nullable_to_non_nullable
as String?,prescriptionRequired: null == prescriptionRequired ? _self.prescriptionRequired : prescriptionRequired // ignore: cast_nullable_to_non_nullable
as bool,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,isBoosted: null == isBoosted ? _self.isBoosted : isBoosted // ignore: cast_nullable_to_non_nullable
as bool,boostStart: freezed == boostStart ? _self.boostStart : boostStart // ignore: cast_nullable_to_non_nullable
as DateTime?,boostEnd: freezed == boostEnd ? _self.boostEnd : boostEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,approvalStatus: null == approvalStatus ? _self.approvalStatus : approvalStatus // ignore: cast_nullable_to_non_nullable
as String,approvedBy: freezed == approvedBy ? _self.approvedBy : approvedBy // ignore: cast_nullable_to_non_nullable
as String?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as int,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<String>,soldCount: null == soldCount ? _self.soldCount : soldCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,categories: freezed == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as Category?,sellers: freezed == sellers ? _self.sellers : sellers // ignore: cast_nullable_to_non_nullable
as Seller?,variantOptions: freezed == variantOptions ? _self.variantOptions : variantOptions // ignore: cast_nullable_to_non_nullable
as List<VariantOption>?,variantCombinations: freezed == variantCombinations ? _self.variantCombinations : variantCombinations // ignore: cast_nullable_to_non_nullable
as List<VariantCombination>?,
  ));
}
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryCopyWith<$Res>? get categories {
    if (_self.categories == null) {
    return null;
  }

  return $CategoryCopyWith<$Res>(_self.categories!, (value) {
    return _then(_self.copyWith(categories: value));
  });
}/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SellerCopyWith<$Res>? get sellers {
    if (_self.sellers == null) {
    return null;
  }

  return $SellerCopyWith<$Res>(_self.sellers!, (value) {
    return _then(_self.copyWith(sellers: value));
  });
}
}


/// Adds pattern-matching-related methods to [Product].
extension ProductPatterns on Product {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Product value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Product value)  $default,){
final _that = this;
switch (_that) {
case _Product():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Product value)?  $default,){
final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'seller_id')  String sellerId, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'brand_id')  String? brandId,  String name,  String? slug,  String? sku,  String? description, @JsonKey(name: 'short_description')  String? shortDescription,  double price, @JsonKey(name: 'discount_price')  double? discountPrice, @JsonKey(name: 'discount_start')  DateTime? discountStart, @JsonKey(name: 'discount_end')  DateTime? discountEnd, @JsonKey(name: 'cost_price')  double? costPrice,  int quantity, @JsonKey(name: 'low_stock_threshold')  int? lowStockThreshold,  double? weight,  double? length,  double? width,  double? height,  String? dosage, @JsonKey(name: 'expiry_date')  DateTime? expiryDate,  String? manufacturer, @JsonKey(name: 'prescription_required')  bool prescriptionRequired, @JsonKey(name: 'is_featured')  bool isFeatured, @JsonKey(name: 'is_published')  bool isPublished, @JsonKey(name: 'is_boosted')  bool isBoosted, @JsonKey(name: 'boost_start')  DateTime? boostStart, @JsonKey(name: 'boost_end')  DateTime? boostEnd, @JsonKey(name: 'approval_status')  String approvalStatus, @JsonKey(name: 'approved_by')  String? approvedBy, @JsonKey(name: 'approved_at')  DateTime? approvedAt, @JsonKey(name: 'rejection_reason')  String? rejectionReason,  int views,  double rating, @JsonKey(name: 'review_count')  int reviewCount,  List<String> images, @JsonKey(name: 'sold_count')  int soldCount, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt,  Category? categories,  Seller? sellers, @JsonKey(name: 'variant_options')  List<VariantOption>? variantOptions, @JsonKey(name: 'variant_combinations')  List<VariantCombination>? variantCombinations)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.sellerId,_that.categoryId,_that.brandId,_that.name,_that.slug,_that.sku,_that.description,_that.shortDescription,_that.price,_that.discountPrice,_that.discountStart,_that.discountEnd,_that.costPrice,_that.quantity,_that.lowStockThreshold,_that.weight,_that.length,_that.width,_that.height,_that.dosage,_that.expiryDate,_that.manufacturer,_that.prescriptionRequired,_that.isFeatured,_that.isPublished,_that.isBoosted,_that.boostStart,_that.boostEnd,_that.approvalStatus,_that.approvedBy,_that.approvedAt,_that.rejectionReason,_that.views,_that.rating,_that.reviewCount,_that.images,_that.soldCount,_that.createdAt,_that.updatedAt,_that.categories,_that.sellers,_that.variantOptions,_that.variantCombinations);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'seller_id')  String sellerId, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'brand_id')  String? brandId,  String name,  String? slug,  String? sku,  String? description, @JsonKey(name: 'short_description')  String? shortDescription,  double price, @JsonKey(name: 'discount_price')  double? discountPrice, @JsonKey(name: 'discount_start')  DateTime? discountStart, @JsonKey(name: 'discount_end')  DateTime? discountEnd, @JsonKey(name: 'cost_price')  double? costPrice,  int quantity, @JsonKey(name: 'low_stock_threshold')  int? lowStockThreshold,  double? weight,  double? length,  double? width,  double? height,  String? dosage, @JsonKey(name: 'expiry_date')  DateTime? expiryDate,  String? manufacturer, @JsonKey(name: 'prescription_required')  bool prescriptionRequired, @JsonKey(name: 'is_featured')  bool isFeatured, @JsonKey(name: 'is_published')  bool isPublished, @JsonKey(name: 'is_boosted')  bool isBoosted, @JsonKey(name: 'boost_start')  DateTime? boostStart, @JsonKey(name: 'boost_end')  DateTime? boostEnd, @JsonKey(name: 'approval_status')  String approvalStatus, @JsonKey(name: 'approved_by')  String? approvedBy, @JsonKey(name: 'approved_at')  DateTime? approvedAt, @JsonKey(name: 'rejection_reason')  String? rejectionReason,  int views,  double rating, @JsonKey(name: 'review_count')  int reviewCount,  List<String> images, @JsonKey(name: 'sold_count')  int soldCount, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt,  Category? categories,  Seller? sellers, @JsonKey(name: 'variant_options')  List<VariantOption>? variantOptions, @JsonKey(name: 'variant_combinations')  List<VariantCombination>? variantCombinations)  $default,) {final _that = this;
switch (_that) {
case _Product():
return $default(_that.id,_that.sellerId,_that.categoryId,_that.brandId,_that.name,_that.slug,_that.sku,_that.description,_that.shortDescription,_that.price,_that.discountPrice,_that.discountStart,_that.discountEnd,_that.costPrice,_that.quantity,_that.lowStockThreshold,_that.weight,_that.length,_that.width,_that.height,_that.dosage,_that.expiryDate,_that.manufacturer,_that.prescriptionRequired,_that.isFeatured,_that.isPublished,_that.isBoosted,_that.boostStart,_that.boostEnd,_that.approvalStatus,_that.approvedBy,_that.approvedAt,_that.rejectionReason,_that.views,_that.rating,_that.reviewCount,_that.images,_that.soldCount,_that.createdAt,_that.updatedAt,_that.categories,_that.sellers,_that.variantOptions,_that.variantCombinations);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'seller_id')  String sellerId, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'brand_id')  String? brandId,  String name,  String? slug,  String? sku,  String? description, @JsonKey(name: 'short_description')  String? shortDescription,  double price, @JsonKey(name: 'discount_price')  double? discountPrice, @JsonKey(name: 'discount_start')  DateTime? discountStart, @JsonKey(name: 'discount_end')  DateTime? discountEnd, @JsonKey(name: 'cost_price')  double? costPrice,  int quantity, @JsonKey(name: 'low_stock_threshold')  int? lowStockThreshold,  double? weight,  double? length,  double? width,  double? height,  String? dosage, @JsonKey(name: 'expiry_date')  DateTime? expiryDate,  String? manufacturer, @JsonKey(name: 'prescription_required')  bool prescriptionRequired, @JsonKey(name: 'is_featured')  bool isFeatured, @JsonKey(name: 'is_published')  bool isPublished, @JsonKey(name: 'is_boosted')  bool isBoosted, @JsonKey(name: 'boost_start')  DateTime? boostStart, @JsonKey(name: 'boost_end')  DateTime? boostEnd, @JsonKey(name: 'approval_status')  String approvalStatus, @JsonKey(name: 'approved_by')  String? approvedBy, @JsonKey(name: 'approved_at')  DateTime? approvedAt, @JsonKey(name: 'rejection_reason')  String? rejectionReason,  int views,  double rating, @JsonKey(name: 'review_count')  int reviewCount,  List<String> images, @JsonKey(name: 'sold_count')  int soldCount, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt,  Category? categories,  Seller? sellers, @JsonKey(name: 'variant_options')  List<VariantOption>? variantOptions, @JsonKey(name: 'variant_combinations')  List<VariantCombination>? variantCombinations)?  $default,) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.sellerId,_that.categoryId,_that.brandId,_that.name,_that.slug,_that.sku,_that.description,_that.shortDescription,_that.price,_that.discountPrice,_that.discountStart,_that.discountEnd,_that.costPrice,_that.quantity,_that.lowStockThreshold,_that.weight,_that.length,_that.width,_that.height,_that.dosage,_that.expiryDate,_that.manufacturer,_that.prescriptionRequired,_that.isFeatured,_that.isPublished,_that.isBoosted,_that.boostStart,_that.boostEnd,_that.approvalStatus,_that.approvedBy,_that.approvedAt,_that.rejectionReason,_that.views,_that.rating,_that.reviewCount,_that.images,_that.soldCount,_that.createdAt,_that.updatedAt,_that.categories,_that.sellers,_that.variantOptions,_that.variantCombinations);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _Product implements Product {
  const _Product({required this.id, @JsonKey(name: 'seller_id') required this.sellerId, @JsonKey(name: 'category_id') this.categoryId, @JsonKey(name: 'brand_id') this.brandId, required this.name, this.slug, this.sku, this.description, @JsonKey(name: 'short_description') this.shortDescription, required this.price, @JsonKey(name: 'discount_price') this.discountPrice, @JsonKey(name: 'discount_start') this.discountStart, @JsonKey(name: 'discount_end') this.discountEnd, @JsonKey(name: 'cost_price') this.costPrice, this.quantity = 0, @JsonKey(name: 'low_stock_threshold') this.lowStockThreshold, this.weight, this.length, this.width, this.height, this.dosage, @JsonKey(name: 'expiry_date') this.expiryDate, this.manufacturer, @JsonKey(name: 'prescription_required') this.prescriptionRequired = false, @JsonKey(name: 'is_featured') this.isFeatured = false, @JsonKey(name: 'is_published') this.isPublished = true, @JsonKey(name: 'is_boosted') this.isBoosted = false, @JsonKey(name: 'boost_start') this.boostStart, @JsonKey(name: 'boost_end') this.boostEnd, @JsonKey(name: 'approval_status') this.approvalStatus = 'pending', @JsonKey(name: 'approved_by') this.approvedBy, @JsonKey(name: 'approved_at') this.approvedAt, @JsonKey(name: 'rejection_reason') this.rejectionReason, this.views = 0, this.rating = 0.0, @JsonKey(name: 'review_count') this.reviewCount = 0, final  List<String> images = const [], @JsonKey(name: 'sold_count') this.soldCount = 0, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, this.categories, this.sellers, @JsonKey(name: 'variant_options') final  List<VariantOption>? variantOptions, @JsonKey(name: 'variant_combinations') final  List<VariantCombination>? variantCombinations}): _images = images,_variantOptions = variantOptions,_variantCombinations = variantCombinations;
  factory _Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);

@override final  String id;
@override@JsonKey(name: 'seller_id') final  String sellerId;
@override@JsonKey(name: 'category_id') final  String? categoryId;
@override@JsonKey(name: 'brand_id') final  String? brandId;
@override final  String name;
@override final  String? slug;
@override final  String? sku;
@override final  String? description;
@override@JsonKey(name: 'short_description') final  String? shortDescription;
@override final  double price;
@override@JsonKey(name: 'discount_price') final  double? discountPrice;
@override@JsonKey(name: 'discount_start') final  DateTime? discountStart;
@override@JsonKey(name: 'discount_end') final  DateTime? discountEnd;
@override@JsonKey(name: 'cost_price') final  double? costPrice;
@override@JsonKey() final  int quantity;
@override@JsonKey(name: 'low_stock_threshold') final  int? lowStockThreshold;
@override final  double? weight;
@override final  double? length;
@override final  double? width;
@override final  double? height;
// Pharmacy specific fields
@override final  String? dosage;
@override@JsonKey(name: 'expiry_date') final  DateTime? expiryDate;
@override final  String? manufacturer;
@override@JsonKey(name: 'prescription_required') final  bool prescriptionRequired;
@override@JsonKey(name: 'is_featured') final  bool isFeatured;
@override@JsonKey(name: 'is_published') final  bool isPublished;
@override@JsonKey(name: 'is_boosted') final  bool isBoosted;
@override@JsonKey(name: 'boost_start') final  DateTime? boostStart;
@override@JsonKey(name: 'boost_end') final  DateTime? boostEnd;
@override@JsonKey(name: 'approval_status') final  String approvalStatus;
@override@JsonKey(name: 'approved_by') final  String? approvedBy;
@override@JsonKey(name: 'approved_at') final  DateTime? approvedAt;
@override@JsonKey(name: 'rejection_reason') final  String? rejectionReason;
@override@JsonKey() final  int views;
@override@JsonKey() final  double rating;
@override@JsonKey(name: 'review_count') final  int reviewCount;
 final  List<String> _images;
@override@JsonKey() List<String> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

@override@JsonKey(name: 'sold_count') final  int soldCount;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;
@override final  Category? categories;
@override final  Seller? sellers;
 final  List<VariantOption>? _variantOptions;
@override@JsonKey(name: 'variant_options') List<VariantOption>? get variantOptions {
  final value = _variantOptions;
  if (value == null) return null;
  if (_variantOptions is EqualUnmodifiableListView) return _variantOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<VariantCombination>? _variantCombinations;
@override@JsonKey(name: 'variant_combinations') List<VariantCombination>? get variantCombinations {
  final value = _variantCombinations;
  if (value == null) return null;
  if (_variantCombinations is EqualUnmodifiableListView) return _variantCombinations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCopyWith<_Product> get copyWith => __$ProductCopyWithImpl<_Product>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Product&&(identical(other.id, id) || other.id == id)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.brandId, brandId) || other.brandId == brandId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.description, description) || other.description == description)&&(identical(other.shortDescription, shortDescription) || other.shortDescription == shortDescription)&&(identical(other.price, price) || other.price == price)&&(identical(other.discountPrice, discountPrice) || other.discountPrice == discountPrice)&&(identical(other.discountStart, discountStart) || other.discountStart == discountStart)&&(identical(other.discountEnd, discountEnd) || other.discountEnd == discountEnd)&&(identical(other.costPrice, costPrice) || other.costPrice == costPrice)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.lowStockThreshold, lowStockThreshold) || other.lowStockThreshold == lowStockThreshold)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.length, length) || other.length == length)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.expiryDate, expiryDate) || other.expiryDate == expiryDate)&&(identical(other.manufacturer, manufacturer) || other.manufacturer == manufacturer)&&(identical(other.prescriptionRequired, prescriptionRequired) || other.prescriptionRequired == prescriptionRequired)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.isBoosted, isBoosted) || other.isBoosted == isBoosted)&&(identical(other.boostStart, boostStart) || other.boostStart == boostStart)&&(identical(other.boostEnd, boostEnd) || other.boostEnd == boostEnd)&&(identical(other.approvalStatus, approvalStatus) || other.approvalStatus == approvalStatus)&&(identical(other.approvedBy, approvedBy) || other.approvedBy == approvedBy)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.views, views) || other.views == views)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.reviewCount, reviewCount) || other.reviewCount == reviewCount)&&const DeepCollectionEquality().equals(other._images, _images)&&(identical(other.soldCount, soldCount) || other.soldCount == soldCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.categories, categories) || other.categories == categories)&&(identical(other.sellers, sellers) || other.sellers == sellers)&&const DeepCollectionEquality().equals(other._variantOptions, _variantOptions)&&const DeepCollectionEquality().equals(other._variantCombinations, _variantCombinations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,sellerId,categoryId,brandId,name,slug,sku,description,shortDescription,price,discountPrice,discountStart,discountEnd,costPrice,quantity,lowStockThreshold,weight,length,width,height,dosage,expiryDate,manufacturer,prescriptionRequired,isFeatured,isPublished,isBoosted,boostStart,boostEnd,approvalStatus,approvedBy,approvedAt,rejectionReason,views,rating,reviewCount,const DeepCollectionEquality().hash(_images),soldCount,createdAt,updatedAt,categories,sellers,const DeepCollectionEquality().hash(_variantOptions),const DeepCollectionEquality().hash(_variantCombinations)]);

@override
String toString() {
  return 'Product(id: $id, sellerId: $sellerId, categoryId: $categoryId, brandId: $brandId, name: $name, slug: $slug, sku: $sku, description: $description, shortDescription: $shortDescription, price: $price, discountPrice: $discountPrice, discountStart: $discountStart, discountEnd: $discountEnd, costPrice: $costPrice, quantity: $quantity, lowStockThreshold: $lowStockThreshold, weight: $weight, length: $length, width: $width, height: $height, dosage: $dosage, expiryDate: $expiryDate, manufacturer: $manufacturer, prescriptionRequired: $prescriptionRequired, isFeatured: $isFeatured, isPublished: $isPublished, isBoosted: $isBoosted, boostStart: $boostStart, boostEnd: $boostEnd, approvalStatus: $approvalStatus, approvedBy: $approvedBy, approvedAt: $approvedAt, rejectionReason: $rejectionReason, views: $views, rating: $rating, reviewCount: $reviewCount, images: $images, soldCount: $soldCount, createdAt: $createdAt, updatedAt: $updatedAt, categories: $categories, sellers: $sellers, variantOptions: $variantOptions, variantCombinations: $variantCombinations)';
}


}

/// @nodoc
abstract mixin class _$ProductCopyWith<$Res> implements $ProductCopyWith<$Res> {
  factory _$ProductCopyWith(_Product value, $Res Function(_Product) _then) = __$ProductCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'seller_id') String sellerId,@JsonKey(name: 'category_id') String? categoryId,@JsonKey(name: 'brand_id') String? brandId, String name, String? slug, String? sku, String? description,@JsonKey(name: 'short_description') String? shortDescription, double price,@JsonKey(name: 'discount_price') double? discountPrice,@JsonKey(name: 'discount_start') DateTime? discountStart,@JsonKey(name: 'discount_end') DateTime? discountEnd,@JsonKey(name: 'cost_price') double? costPrice, int quantity,@JsonKey(name: 'low_stock_threshold') int? lowStockThreshold, double? weight, double? length, double? width, double? height, String? dosage,@JsonKey(name: 'expiry_date') DateTime? expiryDate, String? manufacturer,@JsonKey(name: 'prescription_required') bool prescriptionRequired,@JsonKey(name: 'is_featured') bool isFeatured,@JsonKey(name: 'is_published') bool isPublished,@JsonKey(name: 'is_boosted') bool isBoosted,@JsonKey(name: 'boost_start') DateTime? boostStart,@JsonKey(name: 'boost_end') DateTime? boostEnd,@JsonKey(name: 'approval_status') String approvalStatus,@JsonKey(name: 'approved_by') String? approvedBy,@JsonKey(name: 'approved_at') DateTime? approvedAt,@JsonKey(name: 'rejection_reason') String? rejectionReason, int views, double rating,@JsonKey(name: 'review_count') int reviewCount, List<String> images,@JsonKey(name: 'sold_count') int soldCount,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt, Category? categories, Seller? sellers,@JsonKey(name: 'variant_options') List<VariantOption>? variantOptions,@JsonKey(name: 'variant_combinations') List<VariantCombination>? variantCombinations
});


@override $CategoryCopyWith<$Res>? get categories;@override $SellerCopyWith<$Res>? get sellers;

}
/// @nodoc
class __$ProductCopyWithImpl<$Res>
    implements _$ProductCopyWith<$Res> {
  __$ProductCopyWithImpl(this._self, this._then);

  final _Product _self;
  final $Res Function(_Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sellerId = null,Object? categoryId = freezed,Object? brandId = freezed,Object? name = null,Object? slug = freezed,Object? sku = freezed,Object? description = freezed,Object? shortDescription = freezed,Object? price = null,Object? discountPrice = freezed,Object? discountStart = freezed,Object? discountEnd = freezed,Object? costPrice = freezed,Object? quantity = null,Object? lowStockThreshold = freezed,Object? weight = freezed,Object? length = freezed,Object? width = freezed,Object? height = freezed,Object? dosage = freezed,Object? expiryDate = freezed,Object? manufacturer = freezed,Object? prescriptionRequired = null,Object? isFeatured = null,Object? isPublished = null,Object? isBoosted = null,Object? boostStart = freezed,Object? boostEnd = freezed,Object? approvalStatus = null,Object? approvedBy = freezed,Object? approvedAt = freezed,Object? rejectionReason = freezed,Object? views = null,Object? rating = null,Object? reviewCount = null,Object? images = null,Object? soldCount = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? categories = freezed,Object? sellers = freezed,Object? variantOptions = freezed,Object? variantCombinations = freezed,}) {
  return _then(_Product(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,brandId: freezed == brandId ? _self.brandId : brandId // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,sku: freezed == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,shortDescription: freezed == shortDescription ? _self.shortDescription : shortDescription // ignore: cast_nullable_to_non_nullable
as String?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,discountPrice: freezed == discountPrice ? _self.discountPrice : discountPrice // ignore: cast_nullable_to_non_nullable
as double?,discountStart: freezed == discountStart ? _self.discountStart : discountStart // ignore: cast_nullable_to_non_nullable
as DateTime?,discountEnd: freezed == discountEnd ? _self.discountEnd : discountEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,costPrice: freezed == costPrice ? _self.costPrice : costPrice // ignore: cast_nullable_to_non_nullable
as double?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,lowStockThreshold: freezed == lowStockThreshold ? _self.lowStockThreshold : lowStockThreshold // ignore: cast_nullable_to_non_nullable
as int?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double?,length: freezed == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as double?,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,dosage: freezed == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String?,expiryDate: freezed == expiryDate ? _self.expiryDate : expiryDate // ignore: cast_nullable_to_non_nullable
as DateTime?,manufacturer: freezed == manufacturer ? _self.manufacturer : manufacturer // ignore: cast_nullable_to_non_nullable
as String?,prescriptionRequired: null == prescriptionRequired ? _self.prescriptionRequired : prescriptionRequired // ignore: cast_nullable_to_non_nullable
as bool,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,isBoosted: null == isBoosted ? _self.isBoosted : isBoosted // ignore: cast_nullable_to_non_nullable
as bool,boostStart: freezed == boostStart ? _self.boostStart : boostStart // ignore: cast_nullable_to_non_nullable
as DateTime?,boostEnd: freezed == boostEnd ? _self.boostEnd : boostEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,approvalStatus: null == approvalStatus ? _self.approvalStatus : approvalStatus // ignore: cast_nullable_to_non_nullable
as String,approvedBy: freezed == approvedBy ? _self.approvedBy : approvedBy // ignore: cast_nullable_to_non_nullable
as String?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as int,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<String>,soldCount: null == soldCount ? _self.soldCount : soldCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,categories: freezed == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as Category?,sellers: freezed == sellers ? _self.sellers : sellers // ignore: cast_nullable_to_non_nullable
as Seller?,variantOptions: freezed == variantOptions ? _self._variantOptions : variantOptions // ignore: cast_nullable_to_non_nullable
as List<VariantOption>?,variantCombinations: freezed == variantCombinations ? _self._variantCombinations : variantCombinations // ignore: cast_nullable_to_non_nullable
as List<VariantCombination>?,
  ));
}

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryCopyWith<$Res>? get categories {
    if (_self.categories == null) {
    return null;
  }

  return $CategoryCopyWith<$Res>(_self.categories!, (value) {
    return _then(_self.copyWith(categories: value));
  });
}/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SellerCopyWith<$Res>? get sellers {
    if (_self.sellers == null) {
    return null;
  }

  return $SellerCopyWith<$Res>(_self.sellers!, (value) {
    return _then(_self.copyWith(sellers: value));
  });
}
}


/// @nodoc
mixin _$VariantOption {

 String get id;@JsonKey(name: 'product_id') String get productId;@JsonKey(name: 'option_name') String get optionName;@JsonKey(name: 'option_position') int get optionPosition;
/// Create a copy of VariantOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VariantOptionCopyWith<VariantOption> get copyWith => _$VariantOptionCopyWithImpl<VariantOption>(this as VariantOption, _$identity);

  /// Serializes this VariantOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VariantOption&&(identical(other.id, id) || other.id == id)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.optionName, optionName) || other.optionName == optionName)&&(identical(other.optionPosition, optionPosition) || other.optionPosition == optionPosition));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,productId,optionName,optionPosition);

@override
String toString() {
  return 'VariantOption(id: $id, productId: $productId, optionName: $optionName, optionPosition: $optionPosition)';
}


}

/// @nodoc
abstract mixin class $VariantOptionCopyWith<$Res>  {
  factory $VariantOptionCopyWith(VariantOption value, $Res Function(VariantOption) _then) = _$VariantOptionCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'product_id') String productId,@JsonKey(name: 'option_name') String optionName,@JsonKey(name: 'option_position') int optionPosition
});




}
/// @nodoc
class _$VariantOptionCopyWithImpl<$Res>
    implements $VariantOptionCopyWith<$Res> {
  _$VariantOptionCopyWithImpl(this._self, this._then);

  final VariantOption _self;
  final $Res Function(VariantOption) _then;

/// Create a copy of VariantOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? productId = null,Object? optionName = null,Object? optionPosition = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,optionName: null == optionName ? _self.optionName : optionName // ignore: cast_nullable_to_non_nullable
as String,optionPosition: null == optionPosition ? _self.optionPosition : optionPosition // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [VariantOption].
extension VariantOptionPatterns on VariantOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VariantOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VariantOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VariantOption value)  $default,){
final _that = this;
switch (_that) {
case _VariantOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VariantOption value)?  $default,){
final _that = this;
switch (_that) {
case _VariantOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'option_name')  String optionName, @JsonKey(name: 'option_position')  int optionPosition)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VariantOption() when $default != null:
return $default(_that.id,_that.productId,_that.optionName,_that.optionPosition);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'option_name')  String optionName, @JsonKey(name: 'option_position')  int optionPosition)  $default,) {final _that = this;
switch (_that) {
case _VariantOption():
return $default(_that.id,_that.productId,_that.optionName,_that.optionPosition);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'option_name')  String optionName, @JsonKey(name: 'option_position')  int optionPosition)?  $default,) {final _that = this;
switch (_that) {
case _VariantOption() when $default != null:
return $default(_that.id,_that.productId,_that.optionName,_that.optionPosition);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VariantOption implements VariantOption {
  const _VariantOption({required this.id, @JsonKey(name: 'product_id') required this.productId, @JsonKey(name: 'option_name') required this.optionName, @JsonKey(name: 'option_position') required this.optionPosition});
  factory _VariantOption.fromJson(Map<String, dynamic> json) => _$VariantOptionFromJson(json);

@override final  String id;
@override@JsonKey(name: 'product_id') final  String productId;
@override@JsonKey(name: 'option_name') final  String optionName;
@override@JsonKey(name: 'option_position') final  int optionPosition;

/// Create a copy of VariantOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VariantOptionCopyWith<_VariantOption> get copyWith => __$VariantOptionCopyWithImpl<_VariantOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VariantOptionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VariantOption&&(identical(other.id, id) || other.id == id)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.optionName, optionName) || other.optionName == optionName)&&(identical(other.optionPosition, optionPosition) || other.optionPosition == optionPosition));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,productId,optionName,optionPosition);

@override
String toString() {
  return 'VariantOption(id: $id, productId: $productId, optionName: $optionName, optionPosition: $optionPosition)';
}


}

/// @nodoc
abstract mixin class _$VariantOptionCopyWith<$Res> implements $VariantOptionCopyWith<$Res> {
  factory _$VariantOptionCopyWith(_VariantOption value, $Res Function(_VariantOption) _then) = __$VariantOptionCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'product_id') String productId,@JsonKey(name: 'option_name') String optionName,@JsonKey(name: 'option_position') int optionPosition
});




}
/// @nodoc
class __$VariantOptionCopyWithImpl<$Res>
    implements _$VariantOptionCopyWith<$Res> {
  __$VariantOptionCopyWithImpl(this._self, this._then);

  final _VariantOption _self;
  final $Res Function(_VariantOption) _then;

/// Create a copy of VariantOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? productId = null,Object? optionName = null,Object? optionPosition = null,}) {
  return _then(_VariantOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,optionName: null == optionName ? _self.optionName : optionName // ignore: cast_nullable_to_non_nullable
as String,optionPosition: null == optionPosition ? _self.optionPosition : optionPosition // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$VariantValue {

 String get id;@JsonKey(name: 'variant_option_id') String get variantOptionId;@JsonKey(name: 'value_name') String get valueName;@JsonKey(name: 'value_position') int get valuePosition;
/// Create a copy of VariantValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VariantValueCopyWith<VariantValue> get copyWith => _$VariantValueCopyWithImpl<VariantValue>(this as VariantValue, _$identity);

  /// Serializes this VariantValue to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VariantValue&&(identical(other.id, id) || other.id == id)&&(identical(other.variantOptionId, variantOptionId) || other.variantOptionId == variantOptionId)&&(identical(other.valueName, valueName) || other.valueName == valueName)&&(identical(other.valuePosition, valuePosition) || other.valuePosition == valuePosition));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,variantOptionId,valueName,valuePosition);

@override
String toString() {
  return 'VariantValue(id: $id, variantOptionId: $variantOptionId, valueName: $valueName, valuePosition: $valuePosition)';
}


}

/// @nodoc
abstract mixin class $VariantValueCopyWith<$Res>  {
  factory $VariantValueCopyWith(VariantValue value, $Res Function(VariantValue) _then) = _$VariantValueCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'variant_option_id') String variantOptionId,@JsonKey(name: 'value_name') String valueName,@JsonKey(name: 'value_position') int valuePosition
});




}
/// @nodoc
class _$VariantValueCopyWithImpl<$Res>
    implements $VariantValueCopyWith<$Res> {
  _$VariantValueCopyWithImpl(this._self, this._then);

  final VariantValue _self;
  final $Res Function(VariantValue) _then;

/// Create a copy of VariantValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? variantOptionId = null,Object? valueName = null,Object? valuePosition = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,variantOptionId: null == variantOptionId ? _self.variantOptionId : variantOptionId // ignore: cast_nullable_to_non_nullable
as String,valueName: null == valueName ? _self.valueName : valueName // ignore: cast_nullable_to_non_nullable
as String,valuePosition: null == valuePosition ? _self.valuePosition : valuePosition // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [VariantValue].
extension VariantValuePatterns on VariantValue {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VariantValue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VariantValue() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VariantValue value)  $default,){
final _that = this;
switch (_that) {
case _VariantValue():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VariantValue value)?  $default,){
final _that = this;
switch (_that) {
case _VariantValue() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'variant_option_id')  String variantOptionId, @JsonKey(name: 'value_name')  String valueName, @JsonKey(name: 'value_position')  int valuePosition)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VariantValue() when $default != null:
return $default(_that.id,_that.variantOptionId,_that.valueName,_that.valuePosition);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'variant_option_id')  String variantOptionId, @JsonKey(name: 'value_name')  String valueName, @JsonKey(name: 'value_position')  int valuePosition)  $default,) {final _that = this;
switch (_that) {
case _VariantValue():
return $default(_that.id,_that.variantOptionId,_that.valueName,_that.valuePosition);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'variant_option_id')  String variantOptionId, @JsonKey(name: 'value_name')  String valueName, @JsonKey(name: 'value_position')  int valuePosition)?  $default,) {final _that = this;
switch (_that) {
case _VariantValue() when $default != null:
return $default(_that.id,_that.variantOptionId,_that.valueName,_that.valuePosition);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VariantValue implements VariantValue {
  const _VariantValue({required this.id, @JsonKey(name: 'variant_option_id') required this.variantOptionId, @JsonKey(name: 'value_name') required this.valueName, @JsonKey(name: 'value_position') required this.valuePosition});
  factory _VariantValue.fromJson(Map<String, dynamic> json) => _$VariantValueFromJson(json);

@override final  String id;
@override@JsonKey(name: 'variant_option_id') final  String variantOptionId;
@override@JsonKey(name: 'value_name') final  String valueName;
@override@JsonKey(name: 'value_position') final  int valuePosition;

/// Create a copy of VariantValue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VariantValueCopyWith<_VariantValue> get copyWith => __$VariantValueCopyWithImpl<_VariantValue>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VariantValueToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VariantValue&&(identical(other.id, id) || other.id == id)&&(identical(other.variantOptionId, variantOptionId) || other.variantOptionId == variantOptionId)&&(identical(other.valueName, valueName) || other.valueName == valueName)&&(identical(other.valuePosition, valuePosition) || other.valuePosition == valuePosition));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,variantOptionId,valueName,valuePosition);

@override
String toString() {
  return 'VariantValue(id: $id, variantOptionId: $variantOptionId, valueName: $valueName, valuePosition: $valuePosition)';
}


}

/// @nodoc
abstract mixin class _$VariantValueCopyWith<$Res> implements $VariantValueCopyWith<$Res> {
  factory _$VariantValueCopyWith(_VariantValue value, $Res Function(_VariantValue) _then) = __$VariantValueCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'variant_option_id') String variantOptionId,@JsonKey(name: 'value_name') String valueName,@JsonKey(name: 'value_position') int valuePosition
});




}
/// @nodoc
class __$VariantValueCopyWithImpl<$Res>
    implements _$VariantValueCopyWith<$Res> {
  __$VariantValueCopyWithImpl(this._self, this._then);

  final _VariantValue _self;
  final $Res Function(_VariantValue) _then;

/// Create a copy of VariantValue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? variantOptionId = null,Object? valueName = null,Object? valuePosition = null,}) {
  return _then(_VariantValue(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,variantOptionId: null == variantOptionId ? _self.variantOptionId : variantOptionId // ignore: cast_nullable_to_non_nullable
as String,valueName: null == valueName ? _self.valueName : valueName // ignore: cast_nullable_to_non_nullable
as String,valuePosition: null == valuePosition ? _self.valuePosition : valuePosition // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$VariantCombination {

 String get id;@JsonKey(name: 'product_id') String get productId; String get sku; double get price;@JsonKey(name: 'stock_quantity') int get stockQuantity;@JsonKey(name: 'image_url') String? get imageUrl;@JsonKey(name: 'is_active') bool get isActive;
/// Create a copy of VariantCombination
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VariantCombinationCopyWith<VariantCombination> get copyWith => _$VariantCombinationCopyWithImpl<VariantCombination>(this as VariantCombination, _$identity);

  /// Serializes this VariantCombination to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VariantCombination&&(identical(other.id, id) || other.id == id)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.price, price) || other.price == price)&&(identical(other.stockQuantity, stockQuantity) || other.stockQuantity == stockQuantity)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,productId,sku,price,stockQuantity,imageUrl,isActive);

@override
String toString() {
  return 'VariantCombination(id: $id, productId: $productId, sku: $sku, price: $price, stockQuantity: $stockQuantity, imageUrl: $imageUrl, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $VariantCombinationCopyWith<$Res>  {
  factory $VariantCombinationCopyWith(VariantCombination value, $Res Function(VariantCombination) _then) = _$VariantCombinationCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'product_id') String productId, String sku, double price,@JsonKey(name: 'stock_quantity') int stockQuantity,@JsonKey(name: 'image_url') String? imageUrl,@JsonKey(name: 'is_active') bool isActive
});




}
/// @nodoc
class _$VariantCombinationCopyWithImpl<$Res>
    implements $VariantCombinationCopyWith<$Res> {
  _$VariantCombinationCopyWithImpl(this._self, this._then);

  final VariantCombination _self;
  final $Res Function(VariantCombination) _then;

/// Create a copy of VariantCombination
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? productId = null,Object? sku = null,Object? price = null,Object? stockQuantity = null,Object? imageUrl = freezed,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,stockQuantity: null == stockQuantity ? _self.stockQuantity : stockQuantity // ignore: cast_nullable_to_non_nullable
as int,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [VariantCombination].
extension VariantCombinationPatterns on VariantCombination {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VariantCombination value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VariantCombination() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VariantCombination value)  $default,){
final _that = this;
switch (_that) {
case _VariantCombination():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VariantCombination value)?  $default,){
final _that = this;
switch (_that) {
case _VariantCombination() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'product_id')  String productId,  String sku,  double price, @JsonKey(name: 'stock_quantity')  int stockQuantity, @JsonKey(name: 'image_url')  String? imageUrl, @JsonKey(name: 'is_active')  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VariantCombination() when $default != null:
return $default(_that.id,_that.productId,_that.sku,_that.price,_that.stockQuantity,_that.imageUrl,_that.isActive);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'product_id')  String productId,  String sku,  double price, @JsonKey(name: 'stock_quantity')  int stockQuantity, @JsonKey(name: 'image_url')  String? imageUrl, @JsonKey(name: 'is_active')  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _VariantCombination():
return $default(_that.id,_that.productId,_that.sku,_that.price,_that.stockQuantity,_that.imageUrl,_that.isActive);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'product_id')  String productId,  String sku,  double price, @JsonKey(name: 'stock_quantity')  int stockQuantity, @JsonKey(name: 'image_url')  String? imageUrl, @JsonKey(name: 'is_active')  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _VariantCombination() when $default != null:
return $default(_that.id,_that.productId,_that.sku,_that.price,_that.stockQuantity,_that.imageUrl,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VariantCombination implements VariantCombination {
  const _VariantCombination({required this.id, @JsonKey(name: 'product_id') required this.productId, required this.sku, required this.price, @JsonKey(name: 'stock_quantity') this.stockQuantity = 0, @JsonKey(name: 'image_url') this.imageUrl, @JsonKey(name: 'is_active') this.isActive = true});
  factory _VariantCombination.fromJson(Map<String, dynamic> json) => _$VariantCombinationFromJson(json);

@override final  String id;
@override@JsonKey(name: 'product_id') final  String productId;
@override final  String sku;
@override final  double price;
@override@JsonKey(name: 'stock_quantity') final  int stockQuantity;
@override@JsonKey(name: 'image_url') final  String? imageUrl;
@override@JsonKey(name: 'is_active') final  bool isActive;

/// Create a copy of VariantCombination
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VariantCombinationCopyWith<_VariantCombination> get copyWith => __$VariantCombinationCopyWithImpl<_VariantCombination>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VariantCombinationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VariantCombination&&(identical(other.id, id) || other.id == id)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.price, price) || other.price == price)&&(identical(other.stockQuantity, stockQuantity) || other.stockQuantity == stockQuantity)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,productId,sku,price,stockQuantity,imageUrl,isActive);

@override
String toString() {
  return 'VariantCombination(id: $id, productId: $productId, sku: $sku, price: $price, stockQuantity: $stockQuantity, imageUrl: $imageUrl, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$VariantCombinationCopyWith<$Res> implements $VariantCombinationCopyWith<$Res> {
  factory _$VariantCombinationCopyWith(_VariantCombination value, $Res Function(_VariantCombination) _then) = __$VariantCombinationCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'product_id') String productId, String sku, double price,@JsonKey(name: 'stock_quantity') int stockQuantity,@JsonKey(name: 'image_url') String? imageUrl,@JsonKey(name: 'is_active') bool isActive
});




}
/// @nodoc
class __$VariantCombinationCopyWithImpl<$Res>
    implements _$VariantCombinationCopyWith<$Res> {
  __$VariantCombinationCopyWithImpl(this._self, this._then);

  final _VariantCombination _self;
  final $Res Function(_VariantCombination) _then;

/// Create a copy of VariantCombination
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? productId = null,Object? sku = null,Object? price = null,Object? stockQuantity = null,Object? imageUrl = freezed,Object? isActive = null,}) {
  return _then(_VariantCombination(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,stockQuantity: null == stockQuantity ? _self.stockQuantity : stockQuantity // ignore: cast_nullable_to_non_nullable
as int,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Attribute {

 String get id; String get name; String get type;@JsonKey(name: 'is_filterable') bool get isFilterable;
/// Create a copy of Attribute
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttributeCopyWith<Attribute> get copyWith => _$AttributeCopyWithImpl<Attribute>(this as Attribute, _$identity);

  /// Serializes this Attribute to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Attribute&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.isFilterable, isFilterable) || other.isFilterable == isFilterable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,type,isFilterable);

@override
String toString() {
  return 'Attribute(id: $id, name: $name, type: $type, isFilterable: $isFilterable)';
}


}

/// @nodoc
abstract mixin class $AttributeCopyWith<$Res>  {
  factory $AttributeCopyWith(Attribute value, $Res Function(Attribute) _then) = _$AttributeCopyWithImpl;
@useResult
$Res call({
 String id, String name, String type,@JsonKey(name: 'is_filterable') bool isFilterable
});




}
/// @nodoc
class _$AttributeCopyWithImpl<$Res>
    implements $AttributeCopyWith<$Res> {
  _$AttributeCopyWithImpl(this._self, this._then);

  final Attribute _self;
  final $Res Function(Attribute) _then;

/// Create a copy of Attribute
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? type = null,Object? isFilterable = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,isFilterable: null == isFilterable ? _self.isFilterable : isFilterable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Attribute].
extension AttributePatterns on Attribute {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Attribute value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Attribute() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Attribute value)  $default,){
final _that = this;
switch (_that) {
case _Attribute():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Attribute value)?  $default,){
final _that = this;
switch (_that) {
case _Attribute() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String type, @JsonKey(name: 'is_filterable')  bool isFilterable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Attribute() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.isFilterable);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String type, @JsonKey(name: 'is_filterable')  bool isFilterable)  $default,) {final _that = this;
switch (_that) {
case _Attribute():
return $default(_that.id,_that.name,_that.type,_that.isFilterable);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String type, @JsonKey(name: 'is_filterable')  bool isFilterable)?  $default,) {final _that = this;
switch (_that) {
case _Attribute() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.isFilterable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Attribute implements Attribute {
  const _Attribute({required this.id, required this.name, this.type = 'text', @JsonKey(name: 'is_filterable') this.isFilterable = true});
  factory _Attribute.fromJson(Map<String, dynamic> json) => _$AttributeFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String type;
@override@JsonKey(name: 'is_filterable') final  bool isFilterable;

/// Create a copy of Attribute
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttributeCopyWith<_Attribute> get copyWith => __$AttributeCopyWithImpl<_Attribute>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttributeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Attribute&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.isFilterable, isFilterable) || other.isFilterable == isFilterable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,type,isFilterable);

@override
String toString() {
  return 'Attribute(id: $id, name: $name, type: $type, isFilterable: $isFilterable)';
}


}

/// @nodoc
abstract mixin class _$AttributeCopyWith<$Res> implements $AttributeCopyWith<$Res> {
  factory _$AttributeCopyWith(_Attribute value, $Res Function(_Attribute) _then) = __$AttributeCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String type,@JsonKey(name: 'is_filterable') bool isFilterable
});




}
/// @nodoc
class __$AttributeCopyWithImpl<$Res>
    implements _$AttributeCopyWith<$Res> {
  __$AttributeCopyWithImpl(this._self, this._then);

  final _Attribute _self;
  final $Res Function(_Attribute) _then;

/// Create a copy of Attribute
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? type = null,Object? isFilterable = null,}) {
  return _then(_Attribute(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,isFilterable: null == isFilterable ? _self.isFilterable : isFilterable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$AttributeValue {

 String get id;@JsonKey(name: 'attribute_id') String get attributeId; String get value;@JsonKey(name: 'color_code') String? get colorCode;@JsonKey(name: 'sort_order') int get sortOrder;
/// Create a copy of AttributeValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttributeValueCopyWith<AttributeValue> get copyWith => _$AttributeValueCopyWithImpl<AttributeValue>(this as AttributeValue, _$identity);

  /// Serializes this AttributeValue to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttributeValue&&(identical(other.id, id) || other.id == id)&&(identical(other.attributeId, attributeId) || other.attributeId == attributeId)&&(identical(other.value, value) || other.value == value)&&(identical(other.colorCode, colorCode) || other.colorCode == colorCode)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,attributeId,value,colorCode,sortOrder);

@override
String toString() {
  return 'AttributeValue(id: $id, attributeId: $attributeId, value: $value, colorCode: $colorCode, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class $AttributeValueCopyWith<$Res>  {
  factory $AttributeValueCopyWith(AttributeValue value, $Res Function(AttributeValue) _then) = _$AttributeValueCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'attribute_id') String attributeId, String value,@JsonKey(name: 'color_code') String? colorCode,@JsonKey(name: 'sort_order') int sortOrder
});




}
/// @nodoc
class _$AttributeValueCopyWithImpl<$Res>
    implements $AttributeValueCopyWith<$Res> {
  _$AttributeValueCopyWithImpl(this._self, this._then);

  final AttributeValue _self;
  final $Res Function(AttributeValue) _then;

/// Create a copy of AttributeValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? attributeId = null,Object? value = null,Object? colorCode = freezed,Object? sortOrder = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,attributeId: null == attributeId ? _self.attributeId : attributeId // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,colorCode: freezed == colorCode ? _self.colorCode : colorCode // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AttributeValue].
extension AttributeValuePatterns on AttributeValue {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttributeValue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttributeValue() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttributeValue value)  $default,){
final _that = this;
switch (_that) {
case _AttributeValue():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttributeValue value)?  $default,){
final _that = this;
switch (_that) {
case _AttributeValue() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'attribute_id')  String attributeId,  String value, @JsonKey(name: 'color_code')  String? colorCode, @JsonKey(name: 'sort_order')  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttributeValue() when $default != null:
return $default(_that.id,_that.attributeId,_that.value,_that.colorCode,_that.sortOrder);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'attribute_id')  String attributeId,  String value, @JsonKey(name: 'color_code')  String? colorCode, @JsonKey(name: 'sort_order')  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _AttributeValue():
return $default(_that.id,_that.attributeId,_that.value,_that.colorCode,_that.sortOrder);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'attribute_id')  String attributeId,  String value, @JsonKey(name: 'color_code')  String? colorCode, @JsonKey(name: 'sort_order')  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _AttributeValue() when $default != null:
return $default(_that.id,_that.attributeId,_that.value,_that.colorCode,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AttributeValue implements AttributeValue {
  const _AttributeValue({required this.id, @JsonKey(name: 'attribute_id') required this.attributeId, required this.value, @JsonKey(name: 'color_code') this.colorCode, @JsonKey(name: 'sort_order') this.sortOrder = 0});
  factory _AttributeValue.fromJson(Map<String, dynamic> json) => _$AttributeValueFromJson(json);

@override final  String id;
@override@JsonKey(name: 'attribute_id') final  String attributeId;
@override final  String value;
@override@JsonKey(name: 'color_code') final  String? colorCode;
@override@JsonKey(name: 'sort_order') final  int sortOrder;

/// Create a copy of AttributeValue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttributeValueCopyWith<_AttributeValue> get copyWith => __$AttributeValueCopyWithImpl<_AttributeValue>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttributeValueToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttributeValue&&(identical(other.id, id) || other.id == id)&&(identical(other.attributeId, attributeId) || other.attributeId == attributeId)&&(identical(other.value, value) || other.value == value)&&(identical(other.colorCode, colorCode) || other.colorCode == colorCode)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,attributeId,value,colorCode,sortOrder);

@override
String toString() {
  return 'AttributeValue(id: $id, attributeId: $attributeId, value: $value, colorCode: $colorCode, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$AttributeValueCopyWith<$Res> implements $AttributeValueCopyWith<$Res> {
  factory _$AttributeValueCopyWith(_AttributeValue value, $Res Function(_AttributeValue) _then) = __$AttributeValueCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'attribute_id') String attributeId, String value,@JsonKey(name: 'color_code') String? colorCode,@JsonKey(name: 'sort_order') int sortOrder
});




}
/// @nodoc
class __$AttributeValueCopyWithImpl<$Res>
    implements _$AttributeValueCopyWith<$Res> {
  __$AttributeValueCopyWithImpl(this._self, this._then);

  final _AttributeValue _self;
  final $Res Function(_AttributeValue) _then;

/// Create a copy of AttributeValue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? attributeId = null,Object? value = null,Object? colorCode = freezed,Object? sortOrder = null,}) {
  return _then(_AttributeValue(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,attributeId: null == attributeId ? _self.attributeId : attributeId // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,colorCode: freezed == colorCode ? _self.colorCode : colorCode // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ProductParams {

 String? get sellerId; String? get categoryId; String? get search; double? get minPrice; double? get maxPrice; double? get minRating; bool? get prescriptionRequired; bool? get inStock; int get page; int get limit; bool get isPublished;
/// Create a copy of ProductParams
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductParamsCopyWith<ProductParams> get copyWith => _$ProductParamsCopyWithImpl<ProductParams>(this as ProductParams, _$identity);

  /// Serializes this ProductParams to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductParams&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.search, search) || other.search == search)&&(identical(other.minPrice, minPrice) || other.minPrice == minPrice)&&(identical(other.maxPrice, maxPrice) || other.maxPrice == maxPrice)&&(identical(other.minRating, minRating) || other.minRating == minRating)&&(identical(other.prescriptionRequired, prescriptionRequired) || other.prescriptionRequired == prescriptionRequired)&&(identical(other.inStock, inStock) || other.inStock == inStock)&&(identical(other.page, page) || other.page == page)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sellerId,categoryId,search,minPrice,maxPrice,minRating,prescriptionRequired,inStock,page,limit,isPublished);

@override
String toString() {
  return 'ProductParams(sellerId: $sellerId, categoryId: $categoryId, search: $search, minPrice: $minPrice, maxPrice: $maxPrice, minRating: $minRating, prescriptionRequired: $prescriptionRequired, inStock: $inStock, page: $page, limit: $limit, isPublished: $isPublished)';
}


}

/// @nodoc
abstract mixin class $ProductParamsCopyWith<$Res>  {
  factory $ProductParamsCopyWith(ProductParams value, $Res Function(ProductParams) _then) = _$ProductParamsCopyWithImpl;
@useResult
$Res call({
 String? sellerId, String? categoryId, String? search, double? minPrice, double? maxPrice, double? minRating, bool? prescriptionRequired, bool? inStock, int page, int limit, bool isPublished
});




}
/// @nodoc
class _$ProductParamsCopyWithImpl<$Res>
    implements $ProductParamsCopyWith<$Res> {
  _$ProductParamsCopyWithImpl(this._self, this._then);

  final ProductParams _self;
  final $Res Function(ProductParams) _then;

/// Create a copy of ProductParams
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sellerId = freezed,Object? categoryId = freezed,Object? search = freezed,Object? minPrice = freezed,Object? maxPrice = freezed,Object? minRating = freezed,Object? prescriptionRequired = freezed,Object? inStock = freezed,Object? page = null,Object? limit = null,Object? isPublished = null,}) {
  return _then(_self.copyWith(
sellerId: freezed == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,search: freezed == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String?,minPrice: freezed == minPrice ? _self.minPrice : minPrice // ignore: cast_nullable_to_non_nullable
as double?,maxPrice: freezed == maxPrice ? _self.maxPrice : maxPrice // ignore: cast_nullable_to_non_nullable
as double?,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as double?,prescriptionRequired: freezed == prescriptionRequired ? _self.prescriptionRequired : prescriptionRequired // ignore: cast_nullable_to_non_nullable
as bool?,inStock: freezed == inStock ? _self.inStock : inStock // ignore: cast_nullable_to_non_nullable
as bool?,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductParams].
extension ProductParamsPatterns on ProductParams {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductParams value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductParams() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductParams value)  $default,){
final _that = this;
switch (_that) {
case _ProductParams():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductParams value)?  $default,){
final _that = this;
switch (_that) {
case _ProductParams() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? sellerId,  String? categoryId,  String? search,  double? minPrice,  double? maxPrice,  double? minRating,  bool? prescriptionRequired,  bool? inStock,  int page,  int limit,  bool isPublished)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductParams() when $default != null:
return $default(_that.sellerId,_that.categoryId,_that.search,_that.minPrice,_that.maxPrice,_that.minRating,_that.prescriptionRequired,_that.inStock,_that.page,_that.limit,_that.isPublished);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? sellerId,  String? categoryId,  String? search,  double? minPrice,  double? maxPrice,  double? minRating,  bool? prescriptionRequired,  bool? inStock,  int page,  int limit,  bool isPublished)  $default,) {final _that = this;
switch (_that) {
case _ProductParams():
return $default(_that.sellerId,_that.categoryId,_that.search,_that.minPrice,_that.maxPrice,_that.minRating,_that.prescriptionRequired,_that.inStock,_that.page,_that.limit,_that.isPublished);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? sellerId,  String? categoryId,  String? search,  double? minPrice,  double? maxPrice,  double? minRating,  bool? prescriptionRequired,  bool? inStock,  int page,  int limit,  bool isPublished)?  $default,) {final _that = this;
switch (_that) {
case _ProductParams() when $default != null:
return $default(_that.sellerId,_that.categoryId,_that.search,_that.minPrice,_that.maxPrice,_that.minRating,_that.prescriptionRequired,_that.inStock,_that.page,_that.limit,_that.isPublished);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductParams implements ProductParams {
  const _ProductParams({this.sellerId, this.categoryId, this.search, this.minPrice, this.maxPrice, this.minRating, this.prescriptionRequired, this.inStock, this.page = 1, this.limit = 20, this.isPublished = true});
  factory _ProductParams.fromJson(Map<String, dynamic> json) => _$ProductParamsFromJson(json);

@override final  String? sellerId;
@override final  String? categoryId;
@override final  String? search;
@override final  double? minPrice;
@override final  double? maxPrice;
@override final  double? minRating;
@override final  bool? prescriptionRequired;
@override final  bool? inStock;
@override@JsonKey() final  int page;
@override@JsonKey() final  int limit;
@override@JsonKey() final  bool isPublished;

/// Create a copy of ProductParams
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductParamsCopyWith<_ProductParams> get copyWith => __$ProductParamsCopyWithImpl<_ProductParams>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductParamsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductParams&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.search, search) || other.search == search)&&(identical(other.minPrice, minPrice) || other.minPrice == minPrice)&&(identical(other.maxPrice, maxPrice) || other.maxPrice == maxPrice)&&(identical(other.minRating, minRating) || other.minRating == minRating)&&(identical(other.prescriptionRequired, prescriptionRequired) || other.prescriptionRequired == prescriptionRequired)&&(identical(other.inStock, inStock) || other.inStock == inStock)&&(identical(other.page, page) || other.page == page)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sellerId,categoryId,search,minPrice,maxPrice,minRating,prescriptionRequired,inStock,page,limit,isPublished);

@override
String toString() {
  return 'ProductParams(sellerId: $sellerId, categoryId: $categoryId, search: $search, minPrice: $minPrice, maxPrice: $maxPrice, minRating: $minRating, prescriptionRequired: $prescriptionRequired, inStock: $inStock, page: $page, limit: $limit, isPublished: $isPublished)';
}


}

/// @nodoc
abstract mixin class _$ProductParamsCopyWith<$Res> implements $ProductParamsCopyWith<$Res> {
  factory _$ProductParamsCopyWith(_ProductParams value, $Res Function(_ProductParams) _then) = __$ProductParamsCopyWithImpl;
@override @useResult
$Res call({
 String? sellerId, String? categoryId, String? search, double? minPrice, double? maxPrice, double? minRating, bool? prescriptionRequired, bool? inStock, int page, int limit, bool isPublished
});




}
/// @nodoc
class __$ProductParamsCopyWithImpl<$Res>
    implements _$ProductParamsCopyWith<$Res> {
  __$ProductParamsCopyWithImpl(this._self, this._then);

  final _ProductParams _self;
  final $Res Function(_ProductParams) _then;

/// Create a copy of ProductParams
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sellerId = freezed,Object? categoryId = freezed,Object? search = freezed,Object? minPrice = freezed,Object? maxPrice = freezed,Object? minRating = freezed,Object? prescriptionRequired = freezed,Object? inStock = freezed,Object? page = null,Object? limit = null,Object? isPublished = null,}) {
  return _then(_ProductParams(
sellerId: freezed == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,search: freezed == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String?,minPrice: freezed == minPrice ? _self.minPrice : minPrice // ignore: cast_nullable_to_non_nullable
as double?,maxPrice: freezed == maxPrice ? _self.maxPrice : maxPrice // ignore: cast_nullable_to_non_nullable
as double?,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as double?,prescriptionRequired: freezed == prescriptionRequired ? _self.prescriptionRequired : prescriptionRequired // ignore: cast_nullable_to_non_nullable
as bool?,inStock: freezed == inStock ? _self.inStock : inStock // ignore: cast_nullable_to_non_nullable
as bool?,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
