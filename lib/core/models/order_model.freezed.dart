// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Order {

 String get id;@JsonKey(name: 'order_number') String get orderNumber;@JsonKey(name: 'user_id') String? get userId;@JsonKey(name: 'address_id') String? get addressId;@JsonKey(name: 'shipping_address') Map<String, dynamic>? get shippingAddress; double get subtotal;@JsonKey(name: 'shipping_cost') double get shippingCost;@JsonKey(name: 'tax_amount') double get taxAmount;@JsonKey(name: 'discount_amount') double get discountAmount;@JsonKey(name: 'total_amount') double get totalAmount;@JsonKey(name: 'payment_method') String? get paymentMethod;@JsonKey(name: 'payment_status') String get paymentStatus;@JsonKey(name: 'order_status') String get orderStatus; String? get notes;@JsonKey(name: 'admin_notes') String? get adminNotes;@JsonKey(name: 'estimated_delivery_date') DateTime? get estimatedDeliveryDate;@JsonKey(name: 'tracking_number') String? get trackingNumber; String? get carrier;@JsonKey(name: 'delivered_at') DateTime? get deliveredAt;@JsonKey(name: 'cancelled_at') DateTime? get cancelledAt;@JsonKey(name: 'cancellation_reason') String? get cancellationReason;@JsonKey(name: 'paid_at') DateTime? get paidAt;@JsonKey(name: 'prescription_url') String? get prescriptionUrl;@JsonKey(name: 'prescription_status') String get prescriptionStatus;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;@JsonKey(name: 'updated_by') String? get updatedBy; Profile? get user;@JsonKey(name: 'order_items') List<OrderItem>? get items;
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderCopyWith<Order> get copyWith => _$OrderCopyWithImpl<Order>(this as Order, _$identity);

  /// Serializes this Order to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Order&&(identical(other.id, id) || other.id == id)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.addressId, addressId) || other.addressId == addressId)&&const DeepCollectionEquality().equals(other.shippingAddress, shippingAddress)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.shippingCost, shippingCost) || other.shippingCost == shippingCost)&&(identical(other.taxAmount, taxAmount) || other.taxAmount == taxAmount)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.orderStatus, orderStatus) || other.orderStatus == orderStatus)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.adminNotes, adminNotes) || other.adminNotes == adminNotes)&&(identical(other.estimatedDeliveryDate, estimatedDeliveryDate) || other.estimatedDeliveryDate == estimatedDeliveryDate)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber)&&(identical(other.carrier, carrier) || other.carrier == carrier)&&(identical(other.deliveredAt, deliveredAt) || other.deliveredAt == deliveredAt)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&(identical(other.cancellationReason, cancellationReason) || other.cancellationReason == cancellationReason)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.prescriptionUrl, prescriptionUrl) || other.prescriptionUrl == prescriptionUrl)&&(identical(other.prescriptionStatus, prescriptionStatus) || other.prescriptionStatus == prescriptionStatus)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&(identical(other.user, user) || other.user == user)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,orderNumber,userId,addressId,const DeepCollectionEquality().hash(shippingAddress),subtotal,shippingCost,taxAmount,discountAmount,totalAmount,paymentMethod,paymentStatus,orderStatus,notes,adminNotes,estimatedDeliveryDate,trackingNumber,carrier,deliveredAt,cancelledAt,cancellationReason,paidAt,prescriptionUrl,prescriptionStatus,createdAt,updatedAt,updatedBy,user,const DeepCollectionEquality().hash(items)]);

@override
String toString() {
  return 'Order(id: $id, orderNumber: $orderNumber, userId: $userId, addressId: $addressId, shippingAddress: $shippingAddress, subtotal: $subtotal, shippingCost: $shippingCost, taxAmount: $taxAmount, discountAmount: $discountAmount, totalAmount: $totalAmount, paymentMethod: $paymentMethod, paymentStatus: $paymentStatus, orderStatus: $orderStatus, notes: $notes, adminNotes: $adminNotes, estimatedDeliveryDate: $estimatedDeliveryDate, trackingNumber: $trackingNumber, carrier: $carrier, deliveredAt: $deliveredAt, cancelledAt: $cancelledAt, cancellationReason: $cancellationReason, paidAt: $paidAt, prescriptionUrl: $prescriptionUrl, prescriptionStatus: $prescriptionStatus, createdAt: $createdAt, updatedAt: $updatedAt, updatedBy: $updatedBy, user: $user, items: $items)';
}


}

/// @nodoc
abstract mixin class $OrderCopyWith<$Res>  {
  factory $OrderCopyWith(Order value, $Res Function(Order) _then) = _$OrderCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'order_number') String orderNumber,@JsonKey(name: 'user_id') String? userId,@JsonKey(name: 'address_id') String? addressId,@JsonKey(name: 'shipping_address') Map<String, dynamic>? shippingAddress, double subtotal,@JsonKey(name: 'shipping_cost') double shippingCost,@JsonKey(name: 'tax_amount') double taxAmount,@JsonKey(name: 'discount_amount') double discountAmount,@JsonKey(name: 'total_amount') double totalAmount,@JsonKey(name: 'payment_method') String? paymentMethod,@JsonKey(name: 'payment_status') String paymentStatus,@JsonKey(name: 'order_status') String orderStatus, String? notes,@JsonKey(name: 'admin_notes') String? adminNotes,@JsonKey(name: 'estimated_delivery_date') DateTime? estimatedDeliveryDate,@JsonKey(name: 'tracking_number') String? trackingNumber, String? carrier,@JsonKey(name: 'delivered_at') DateTime? deliveredAt,@JsonKey(name: 'cancelled_at') DateTime? cancelledAt,@JsonKey(name: 'cancellation_reason') String? cancellationReason,@JsonKey(name: 'paid_at') DateTime? paidAt,@JsonKey(name: 'prescription_url') String? prescriptionUrl,@JsonKey(name: 'prescription_status') String prescriptionStatus,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'updated_by') String? updatedBy, Profile? user,@JsonKey(name: 'order_items') List<OrderItem>? items
});


$ProfileCopyWith<$Res>? get user;

}
/// @nodoc
class _$OrderCopyWithImpl<$Res>
    implements $OrderCopyWith<$Res> {
  _$OrderCopyWithImpl(this._self, this._then);

  final Order _self;
  final $Res Function(Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderNumber = null,Object? userId = freezed,Object? addressId = freezed,Object? shippingAddress = freezed,Object? subtotal = null,Object? shippingCost = null,Object? taxAmount = null,Object? discountAmount = null,Object? totalAmount = null,Object? paymentMethod = freezed,Object? paymentStatus = null,Object? orderStatus = null,Object? notes = freezed,Object? adminNotes = freezed,Object? estimatedDeliveryDate = freezed,Object? trackingNumber = freezed,Object? carrier = freezed,Object? deliveredAt = freezed,Object? cancelledAt = freezed,Object? cancellationReason = freezed,Object? paidAt = freezed,Object? prescriptionUrl = freezed,Object? prescriptionStatus = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? updatedBy = freezed,Object? user = freezed,Object? items = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderNumber: null == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,addressId: freezed == addressId ? _self.addressId : addressId // ignore: cast_nullable_to_non_nullable
as String?,shippingAddress: freezed == shippingAddress ? _self.shippingAddress : shippingAddress // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,shippingCost: null == shippingCost ? _self.shippingCost : shippingCost // ignore: cast_nullable_to_non_nullable
as double,taxAmount: null == taxAmount ? _self.taxAmount : taxAmount // ignore: cast_nullable_to_non_nullable
as double,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as double,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as double,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String?,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String,orderStatus: null == orderStatus ? _self.orderStatus : orderStatus // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,adminNotes: freezed == adminNotes ? _self.adminNotes : adminNotes // ignore: cast_nullable_to_non_nullable
as String?,estimatedDeliveryDate: freezed == estimatedDeliveryDate ? _self.estimatedDeliveryDate : estimatedDeliveryDate // ignore: cast_nullable_to_non_nullable
as DateTime?,trackingNumber: freezed == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
as String?,carrier: freezed == carrier ? _self.carrier : carrier // ignore: cast_nullable_to_non_nullable
as String?,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,prescriptionUrl: freezed == prescriptionUrl ? _self.prescriptionUrl : prescriptionUrl // ignore: cast_nullable_to_non_nullable
as String?,prescriptionStatus: null == prescriptionStatus ? _self.prescriptionStatus : prescriptionStatus // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as Profile?,items: freezed == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderItem>?,
  ));
}
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $ProfileCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [Order].
extension OrderPatterns on Order {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Order value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Order() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Order value)  $default,){
final _that = this;
switch (_that) {
case _Order():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Order value)?  $default,){
final _that = this;
switch (_that) {
case _Order() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_number')  String orderNumber, @JsonKey(name: 'user_id')  String? userId, @JsonKey(name: 'address_id')  String? addressId, @JsonKey(name: 'shipping_address')  Map<String, dynamic>? shippingAddress,  double subtotal, @JsonKey(name: 'shipping_cost')  double shippingCost, @JsonKey(name: 'tax_amount')  double taxAmount, @JsonKey(name: 'discount_amount')  double discountAmount, @JsonKey(name: 'total_amount')  double totalAmount, @JsonKey(name: 'payment_method')  String? paymentMethod, @JsonKey(name: 'payment_status')  String paymentStatus, @JsonKey(name: 'order_status')  String orderStatus,  String? notes, @JsonKey(name: 'admin_notes')  String? adminNotes, @JsonKey(name: 'estimated_delivery_date')  DateTime? estimatedDeliveryDate, @JsonKey(name: 'tracking_number')  String? trackingNumber,  String? carrier, @JsonKey(name: 'delivered_at')  DateTime? deliveredAt, @JsonKey(name: 'cancelled_at')  DateTime? cancelledAt, @JsonKey(name: 'cancellation_reason')  String? cancellationReason, @JsonKey(name: 'paid_at')  DateTime? paidAt, @JsonKey(name: 'prescription_url')  String? prescriptionUrl, @JsonKey(name: 'prescription_status')  String prescriptionStatus, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'updated_by')  String? updatedBy,  Profile? user, @JsonKey(name: 'order_items')  List<OrderItem>? items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.id,_that.orderNumber,_that.userId,_that.addressId,_that.shippingAddress,_that.subtotal,_that.shippingCost,_that.taxAmount,_that.discountAmount,_that.totalAmount,_that.paymentMethod,_that.paymentStatus,_that.orderStatus,_that.notes,_that.adminNotes,_that.estimatedDeliveryDate,_that.trackingNumber,_that.carrier,_that.deliveredAt,_that.cancelledAt,_that.cancellationReason,_that.paidAt,_that.prescriptionUrl,_that.prescriptionStatus,_that.createdAt,_that.updatedAt,_that.updatedBy,_that.user,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_number')  String orderNumber, @JsonKey(name: 'user_id')  String? userId, @JsonKey(name: 'address_id')  String? addressId, @JsonKey(name: 'shipping_address')  Map<String, dynamic>? shippingAddress,  double subtotal, @JsonKey(name: 'shipping_cost')  double shippingCost, @JsonKey(name: 'tax_amount')  double taxAmount, @JsonKey(name: 'discount_amount')  double discountAmount, @JsonKey(name: 'total_amount')  double totalAmount, @JsonKey(name: 'payment_method')  String? paymentMethod, @JsonKey(name: 'payment_status')  String paymentStatus, @JsonKey(name: 'order_status')  String orderStatus,  String? notes, @JsonKey(name: 'admin_notes')  String? adminNotes, @JsonKey(name: 'estimated_delivery_date')  DateTime? estimatedDeliveryDate, @JsonKey(name: 'tracking_number')  String? trackingNumber,  String? carrier, @JsonKey(name: 'delivered_at')  DateTime? deliveredAt, @JsonKey(name: 'cancelled_at')  DateTime? cancelledAt, @JsonKey(name: 'cancellation_reason')  String? cancellationReason, @JsonKey(name: 'paid_at')  DateTime? paidAt, @JsonKey(name: 'prescription_url')  String? prescriptionUrl, @JsonKey(name: 'prescription_status')  String prescriptionStatus, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'updated_by')  String? updatedBy,  Profile? user, @JsonKey(name: 'order_items')  List<OrderItem>? items)  $default,) {final _that = this;
switch (_that) {
case _Order():
return $default(_that.id,_that.orderNumber,_that.userId,_that.addressId,_that.shippingAddress,_that.subtotal,_that.shippingCost,_that.taxAmount,_that.discountAmount,_that.totalAmount,_that.paymentMethod,_that.paymentStatus,_that.orderStatus,_that.notes,_that.adminNotes,_that.estimatedDeliveryDate,_that.trackingNumber,_that.carrier,_that.deliveredAt,_that.cancelledAt,_that.cancellationReason,_that.paidAt,_that.prescriptionUrl,_that.prescriptionStatus,_that.createdAt,_that.updatedAt,_that.updatedBy,_that.user,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'order_number')  String orderNumber, @JsonKey(name: 'user_id')  String? userId, @JsonKey(name: 'address_id')  String? addressId, @JsonKey(name: 'shipping_address')  Map<String, dynamic>? shippingAddress,  double subtotal, @JsonKey(name: 'shipping_cost')  double shippingCost, @JsonKey(name: 'tax_amount')  double taxAmount, @JsonKey(name: 'discount_amount')  double discountAmount, @JsonKey(name: 'total_amount')  double totalAmount, @JsonKey(name: 'payment_method')  String? paymentMethod, @JsonKey(name: 'payment_status')  String paymentStatus, @JsonKey(name: 'order_status')  String orderStatus,  String? notes, @JsonKey(name: 'admin_notes')  String? adminNotes, @JsonKey(name: 'estimated_delivery_date')  DateTime? estimatedDeliveryDate, @JsonKey(name: 'tracking_number')  String? trackingNumber,  String? carrier, @JsonKey(name: 'delivered_at')  DateTime? deliveredAt, @JsonKey(name: 'cancelled_at')  DateTime? cancelledAt, @JsonKey(name: 'cancellation_reason')  String? cancellationReason, @JsonKey(name: 'paid_at')  DateTime? paidAt, @JsonKey(name: 'prescription_url')  String? prescriptionUrl, @JsonKey(name: 'prescription_status')  String prescriptionStatus, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'updated_by')  String? updatedBy,  Profile? user, @JsonKey(name: 'order_items')  List<OrderItem>? items)?  $default,) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.id,_that.orderNumber,_that.userId,_that.addressId,_that.shippingAddress,_that.subtotal,_that.shippingCost,_that.taxAmount,_that.discountAmount,_that.totalAmount,_that.paymentMethod,_that.paymentStatus,_that.orderStatus,_that.notes,_that.adminNotes,_that.estimatedDeliveryDate,_that.trackingNumber,_that.carrier,_that.deliveredAt,_that.cancelledAt,_that.cancellationReason,_that.paidAt,_that.prescriptionUrl,_that.prescriptionStatus,_that.createdAt,_that.updatedAt,_that.updatedBy,_that.user,_that.items);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _Order implements Order {
  const _Order({required this.id, @JsonKey(name: 'order_number') required this.orderNumber, @JsonKey(name: 'user_id') this.userId, @JsonKey(name: 'address_id') this.addressId, @JsonKey(name: 'shipping_address') final  Map<String, dynamic>? shippingAddress, required this.subtotal, @JsonKey(name: 'shipping_cost') this.shippingCost = 0, @JsonKey(name: 'tax_amount') this.taxAmount = 0, @JsonKey(name: 'discount_amount') this.discountAmount = 0, @JsonKey(name: 'total_amount') required this.totalAmount, @JsonKey(name: 'payment_method') this.paymentMethod, @JsonKey(name: 'payment_status') this.paymentStatus = 'pending', @JsonKey(name: 'order_status') this.orderStatus = 'pending', this.notes, @JsonKey(name: 'admin_notes') this.adminNotes, @JsonKey(name: 'estimated_delivery_date') this.estimatedDeliveryDate, @JsonKey(name: 'tracking_number') this.trackingNumber, this.carrier, @JsonKey(name: 'delivered_at') this.deliveredAt, @JsonKey(name: 'cancelled_at') this.cancelledAt, @JsonKey(name: 'cancellation_reason') this.cancellationReason, @JsonKey(name: 'paid_at') this.paidAt, @JsonKey(name: 'prescription_url') this.prescriptionUrl, @JsonKey(name: 'prescription_status') this.prescriptionStatus = 'pending', @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'updated_by') this.updatedBy, this.user, @JsonKey(name: 'order_items') final  List<OrderItem>? items}): _shippingAddress = shippingAddress,_items = items;
  factory _Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);

@override final  String id;
@override@JsonKey(name: 'order_number') final  String orderNumber;
@override@JsonKey(name: 'user_id') final  String? userId;
@override@JsonKey(name: 'address_id') final  String? addressId;
 final  Map<String, dynamic>? _shippingAddress;
@override@JsonKey(name: 'shipping_address') Map<String, dynamic>? get shippingAddress {
  final value = _shippingAddress;
  if (value == null) return null;
  if (_shippingAddress is EqualUnmodifiableMapView) return _shippingAddress;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  double subtotal;
@override@JsonKey(name: 'shipping_cost') final  double shippingCost;
@override@JsonKey(name: 'tax_amount') final  double taxAmount;
@override@JsonKey(name: 'discount_amount') final  double discountAmount;
@override@JsonKey(name: 'total_amount') final  double totalAmount;
@override@JsonKey(name: 'payment_method') final  String? paymentMethod;
@override@JsonKey(name: 'payment_status') final  String paymentStatus;
@override@JsonKey(name: 'order_status') final  String orderStatus;
@override final  String? notes;
@override@JsonKey(name: 'admin_notes') final  String? adminNotes;
@override@JsonKey(name: 'estimated_delivery_date') final  DateTime? estimatedDeliveryDate;
@override@JsonKey(name: 'tracking_number') final  String? trackingNumber;
@override final  String? carrier;
@override@JsonKey(name: 'delivered_at') final  DateTime? deliveredAt;
@override@JsonKey(name: 'cancelled_at') final  DateTime? cancelledAt;
@override@JsonKey(name: 'cancellation_reason') final  String? cancellationReason;
@override@JsonKey(name: 'paid_at') final  DateTime? paidAt;
@override@JsonKey(name: 'prescription_url') final  String? prescriptionUrl;
@override@JsonKey(name: 'prescription_status') final  String prescriptionStatus;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;
@override@JsonKey(name: 'updated_by') final  String? updatedBy;
@override final  Profile? user;
 final  List<OrderItem>? _items;
@override@JsonKey(name: 'order_items') List<OrderItem>? get items {
  final value = _items;
  if (value == null) return null;
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderCopyWith<_Order> get copyWith => __$OrderCopyWithImpl<_Order>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Order&&(identical(other.id, id) || other.id == id)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.addressId, addressId) || other.addressId == addressId)&&const DeepCollectionEquality().equals(other._shippingAddress, _shippingAddress)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.shippingCost, shippingCost) || other.shippingCost == shippingCost)&&(identical(other.taxAmount, taxAmount) || other.taxAmount == taxAmount)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.orderStatus, orderStatus) || other.orderStatus == orderStatus)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.adminNotes, adminNotes) || other.adminNotes == adminNotes)&&(identical(other.estimatedDeliveryDate, estimatedDeliveryDate) || other.estimatedDeliveryDate == estimatedDeliveryDate)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber)&&(identical(other.carrier, carrier) || other.carrier == carrier)&&(identical(other.deliveredAt, deliveredAt) || other.deliveredAt == deliveredAt)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&(identical(other.cancellationReason, cancellationReason) || other.cancellationReason == cancellationReason)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.prescriptionUrl, prescriptionUrl) || other.prescriptionUrl == prescriptionUrl)&&(identical(other.prescriptionStatus, prescriptionStatus) || other.prescriptionStatus == prescriptionStatus)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&(identical(other.user, user) || other.user == user)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,orderNumber,userId,addressId,const DeepCollectionEquality().hash(_shippingAddress),subtotal,shippingCost,taxAmount,discountAmount,totalAmount,paymentMethod,paymentStatus,orderStatus,notes,adminNotes,estimatedDeliveryDate,trackingNumber,carrier,deliveredAt,cancelledAt,cancellationReason,paidAt,prescriptionUrl,prescriptionStatus,createdAt,updatedAt,updatedBy,user,const DeepCollectionEquality().hash(_items)]);

@override
String toString() {
  return 'Order(id: $id, orderNumber: $orderNumber, userId: $userId, addressId: $addressId, shippingAddress: $shippingAddress, subtotal: $subtotal, shippingCost: $shippingCost, taxAmount: $taxAmount, discountAmount: $discountAmount, totalAmount: $totalAmount, paymentMethod: $paymentMethod, paymentStatus: $paymentStatus, orderStatus: $orderStatus, notes: $notes, adminNotes: $adminNotes, estimatedDeliveryDate: $estimatedDeliveryDate, trackingNumber: $trackingNumber, carrier: $carrier, deliveredAt: $deliveredAt, cancelledAt: $cancelledAt, cancellationReason: $cancellationReason, paidAt: $paidAt, prescriptionUrl: $prescriptionUrl, prescriptionStatus: $prescriptionStatus, createdAt: $createdAt, updatedAt: $updatedAt, updatedBy: $updatedBy, user: $user, items: $items)';
}


}

/// @nodoc
abstract mixin class _$OrderCopyWith<$Res> implements $OrderCopyWith<$Res> {
  factory _$OrderCopyWith(_Order value, $Res Function(_Order) _then) = __$OrderCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'order_number') String orderNumber,@JsonKey(name: 'user_id') String? userId,@JsonKey(name: 'address_id') String? addressId,@JsonKey(name: 'shipping_address') Map<String, dynamic>? shippingAddress, double subtotal,@JsonKey(name: 'shipping_cost') double shippingCost,@JsonKey(name: 'tax_amount') double taxAmount,@JsonKey(name: 'discount_amount') double discountAmount,@JsonKey(name: 'total_amount') double totalAmount,@JsonKey(name: 'payment_method') String? paymentMethod,@JsonKey(name: 'payment_status') String paymentStatus,@JsonKey(name: 'order_status') String orderStatus, String? notes,@JsonKey(name: 'admin_notes') String? adminNotes,@JsonKey(name: 'estimated_delivery_date') DateTime? estimatedDeliveryDate,@JsonKey(name: 'tracking_number') String? trackingNumber, String? carrier,@JsonKey(name: 'delivered_at') DateTime? deliveredAt,@JsonKey(name: 'cancelled_at') DateTime? cancelledAt,@JsonKey(name: 'cancellation_reason') String? cancellationReason,@JsonKey(name: 'paid_at') DateTime? paidAt,@JsonKey(name: 'prescription_url') String? prescriptionUrl,@JsonKey(name: 'prescription_status') String prescriptionStatus,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'updated_by') String? updatedBy, Profile? user,@JsonKey(name: 'order_items') List<OrderItem>? items
});


@override $ProfileCopyWith<$Res>? get user;

}
/// @nodoc
class __$OrderCopyWithImpl<$Res>
    implements _$OrderCopyWith<$Res> {
  __$OrderCopyWithImpl(this._self, this._then);

  final _Order _self;
  final $Res Function(_Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderNumber = null,Object? userId = freezed,Object? addressId = freezed,Object? shippingAddress = freezed,Object? subtotal = null,Object? shippingCost = null,Object? taxAmount = null,Object? discountAmount = null,Object? totalAmount = null,Object? paymentMethod = freezed,Object? paymentStatus = null,Object? orderStatus = null,Object? notes = freezed,Object? adminNotes = freezed,Object? estimatedDeliveryDate = freezed,Object? trackingNumber = freezed,Object? carrier = freezed,Object? deliveredAt = freezed,Object? cancelledAt = freezed,Object? cancellationReason = freezed,Object? paidAt = freezed,Object? prescriptionUrl = freezed,Object? prescriptionStatus = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? updatedBy = freezed,Object? user = freezed,Object? items = freezed,}) {
  return _then(_Order(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderNumber: null == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,addressId: freezed == addressId ? _self.addressId : addressId // ignore: cast_nullable_to_non_nullable
as String?,shippingAddress: freezed == shippingAddress ? _self._shippingAddress : shippingAddress // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,shippingCost: null == shippingCost ? _self.shippingCost : shippingCost // ignore: cast_nullable_to_non_nullable
as double,taxAmount: null == taxAmount ? _self.taxAmount : taxAmount // ignore: cast_nullable_to_non_nullable
as double,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as double,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as double,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String?,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String,orderStatus: null == orderStatus ? _self.orderStatus : orderStatus // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,adminNotes: freezed == adminNotes ? _self.adminNotes : adminNotes // ignore: cast_nullable_to_non_nullable
as String?,estimatedDeliveryDate: freezed == estimatedDeliveryDate ? _self.estimatedDeliveryDate : estimatedDeliveryDate // ignore: cast_nullable_to_non_nullable
as DateTime?,trackingNumber: freezed == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
as String?,carrier: freezed == carrier ? _self.carrier : carrier // ignore: cast_nullable_to_non_nullable
as String?,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,prescriptionUrl: freezed == prescriptionUrl ? _self.prescriptionUrl : prescriptionUrl // ignore: cast_nullable_to_non_nullable
as String?,prescriptionStatus: null == prescriptionStatus ? _self.prescriptionStatus : prescriptionStatus // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as Profile?,items: freezed == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderItem>?,
  ));
}

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $ProfileCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// @nodoc
mixin _$OrderItem {

 String get id;@JsonKey(name: 'order_id') String get orderId;@JsonKey(name: 'product_id') String? get productId;@JsonKey(name: 'seller_id') String? get sellerId;@JsonKey(name: 'variant_combination_id') String? get variantCombinationId; int get quantity;@JsonKey(name: 'price_at_purchase') double get priceAtPurchase; String get status;@ProductNullableJsonConverter() Product? get products;
/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderItemCopyWith<OrderItem> get copyWith => _$OrderItemCopyWithImpl<OrderItem>(this as OrderItem, _$identity);

  /// Serializes this OrderItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderItem&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.variantCombinationId, variantCombinationId) || other.variantCombinationId == variantCombinationId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.priceAtPurchase, priceAtPurchase) || other.priceAtPurchase == priceAtPurchase)&&(identical(other.status, status) || other.status == status)&&(identical(other.products, products) || other.products == products));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderId,productId,sellerId,variantCombinationId,quantity,priceAtPurchase,status,products);

@override
String toString() {
  return 'OrderItem(id: $id, orderId: $orderId, productId: $productId, sellerId: $sellerId, variantCombinationId: $variantCombinationId, quantity: $quantity, priceAtPurchase: $priceAtPurchase, status: $status, products: $products)';
}


}

/// @nodoc
abstract mixin class $OrderItemCopyWith<$Res>  {
  factory $OrderItemCopyWith(OrderItem value, $Res Function(OrderItem) _then) = _$OrderItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'order_id') String orderId,@JsonKey(name: 'product_id') String? productId,@JsonKey(name: 'seller_id') String? sellerId,@JsonKey(name: 'variant_combination_id') String? variantCombinationId, int quantity,@JsonKey(name: 'price_at_purchase') double priceAtPurchase, String status,@ProductNullableJsonConverter() Product? products
});


$ProductCopyWith<$Res>? get products;

}
/// @nodoc
class _$OrderItemCopyWithImpl<$Res>
    implements $OrderItemCopyWith<$Res> {
  _$OrderItemCopyWithImpl(this._self, this._then);

  final OrderItem _self;
  final $Res Function(OrderItem) _then;

/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderId = null,Object? productId = freezed,Object? sellerId = freezed,Object? variantCombinationId = freezed,Object? quantity = null,Object? priceAtPurchase = null,Object? status = null,Object? products = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,sellerId: freezed == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String?,variantCombinationId: freezed == variantCombinationId ? _self.variantCombinationId : variantCombinationId // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,priceAtPurchase: null == priceAtPurchase ? _self.priceAtPurchase : priceAtPurchase // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,products: freezed == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as Product?,
  ));
}
/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res>? get products {
    if (_self.products == null) {
    return null;
  }

  return $ProductCopyWith<$Res>(_self.products!, (value) {
    return _then(_self.copyWith(products: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderItem].
extension OrderItemPatterns on OrderItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderItem value)  $default,){
final _that = this;
switch (_that) {
case _OrderItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderItem value)?  $default,){
final _that = this;
switch (_that) {
case _OrderItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'product_id')  String? productId, @JsonKey(name: 'seller_id')  String? sellerId, @JsonKey(name: 'variant_combination_id')  String? variantCombinationId,  int quantity, @JsonKey(name: 'price_at_purchase')  double priceAtPurchase,  String status, @ProductNullableJsonConverter()  Product? products)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderItem() when $default != null:
return $default(_that.id,_that.orderId,_that.productId,_that.sellerId,_that.variantCombinationId,_that.quantity,_that.priceAtPurchase,_that.status,_that.products);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'product_id')  String? productId, @JsonKey(name: 'seller_id')  String? sellerId, @JsonKey(name: 'variant_combination_id')  String? variantCombinationId,  int quantity, @JsonKey(name: 'price_at_purchase')  double priceAtPurchase,  String status, @ProductNullableJsonConverter()  Product? products)  $default,) {final _that = this;
switch (_that) {
case _OrderItem():
return $default(_that.id,_that.orderId,_that.productId,_that.sellerId,_that.variantCombinationId,_that.quantity,_that.priceAtPurchase,_that.status,_that.products);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'product_id')  String? productId, @JsonKey(name: 'seller_id')  String? sellerId, @JsonKey(name: 'variant_combination_id')  String? variantCombinationId,  int quantity, @JsonKey(name: 'price_at_purchase')  double priceAtPurchase,  String status, @ProductNullableJsonConverter()  Product? products)?  $default,) {final _that = this;
switch (_that) {
case _OrderItem() when $default != null:
return $default(_that.id,_that.orderId,_that.productId,_that.sellerId,_that.variantCombinationId,_that.quantity,_that.priceAtPurchase,_that.status,_that.products);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _OrderItem implements OrderItem {
  const _OrderItem({required this.id, @JsonKey(name: 'order_id') required this.orderId, @JsonKey(name: 'product_id') this.productId, @JsonKey(name: 'seller_id') this.sellerId, @JsonKey(name: 'variant_combination_id') this.variantCombinationId, required this.quantity, @JsonKey(name: 'price_at_purchase') required this.priceAtPurchase, this.status = 'pending', @ProductNullableJsonConverter() this.products});
  factory _OrderItem.fromJson(Map<String, dynamic> json) => _$OrderItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'order_id') final  String orderId;
@override@JsonKey(name: 'product_id') final  String? productId;
@override@JsonKey(name: 'seller_id') final  String? sellerId;
@override@JsonKey(name: 'variant_combination_id') final  String? variantCombinationId;
@override final  int quantity;
@override@JsonKey(name: 'price_at_purchase') final  double priceAtPurchase;
@override@JsonKey() final  String status;
@override@ProductNullableJsonConverter() final  Product? products;

/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderItemCopyWith<_OrderItem> get copyWith => __$OrderItemCopyWithImpl<_OrderItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderItem&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.variantCombinationId, variantCombinationId) || other.variantCombinationId == variantCombinationId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.priceAtPurchase, priceAtPurchase) || other.priceAtPurchase == priceAtPurchase)&&(identical(other.status, status) || other.status == status)&&(identical(other.products, products) || other.products == products));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderId,productId,sellerId,variantCombinationId,quantity,priceAtPurchase,status,products);

@override
String toString() {
  return 'OrderItem(id: $id, orderId: $orderId, productId: $productId, sellerId: $sellerId, variantCombinationId: $variantCombinationId, quantity: $quantity, priceAtPurchase: $priceAtPurchase, status: $status, products: $products)';
}


}

/// @nodoc
abstract mixin class _$OrderItemCopyWith<$Res> implements $OrderItemCopyWith<$Res> {
  factory _$OrderItemCopyWith(_OrderItem value, $Res Function(_OrderItem) _then) = __$OrderItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'order_id') String orderId,@JsonKey(name: 'product_id') String? productId,@JsonKey(name: 'seller_id') String? sellerId,@JsonKey(name: 'variant_combination_id') String? variantCombinationId, int quantity,@JsonKey(name: 'price_at_purchase') double priceAtPurchase, String status,@ProductNullableJsonConverter() Product? products
});


@override $ProductCopyWith<$Res>? get products;

}
/// @nodoc
class __$OrderItemCopyWithImpl<$Res>
    implements _$OrderItemCopyWith<$Res> {
  __$OrderItemCopyWithImpl(this._self, this._then);

  final _OrderItem _self;
  final $Res Function(_OrderItem) _then;

/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderId = null,Object? productId = freezed,Object? sellerId = freezed,Object? variantCombinationId = freezed,Object? quantity = null,Object? priceAtPurchase = null,Object? status = null,Object? products = freezed,}) {
  return _then(_OrderItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,sellerId: freezed == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String?,variantCombinationId: freezed == variantCombinationId ? _self.variantCombinationId : variantCombinationId // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,priceAtPurchase: null == priceAtPurchase ? _self.priceAtPurchase : priceAtPurchase // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,products: freezed == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as Product?,
  ));
}

/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res>? get products {
    if (_self.products == null) {
    return null;
  }

  return $ProductCopyWith<$Res>(_self.products!, (value) {
    return _then(_self.copyWith(products: value));
  });
}
}


/// @nodoc
mixin _$Payment {

 String get id;@JsonKey(name: 'order_id') String get orderId;@JsonKey(name: 'transaction_id') String? get transactionId;@JsonKey(name: 'payment_method') String? get paymentMethod; double get amount; String get currency; String get status;@JsonKey(name: 'chapa_tx_ref') String? get chapaTxRef;@JsonKey(name: 'chapa_response') Map<String, dynamic>? get chapaResponse;@JsonKey(name: 'payment_data') Map<String, dynamic>? get paymentData;@JsonKey(name: 'paid_at') DateTime? get paidAt;@JsonKey(name: 'refunded_at') DateTime? get refundedAt;@JsonKey(name: 'refund_reason') String? get refundReason;@JsonKey(name: 'created_at') DateTime? get createdAt;
/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentCopyWith<Payment> get copyWith => _$PaymentCopyWithImpl<Payment>(this as Payment, _$identity);

  /// Serializes this Payment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Payment&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.status, status) || other.status == status)&&(identical(other.chapaTxRef, chapaTxRef) || other.chapaTxRef == chapaTxRef)&&const DeepCollectionEquality().equals(other.chapaResponse, chapaResponse)&&const DeepCollectionEquality().equals(other.paymentData, paymentData)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.refundedAt, refundedAt) || other.refundedAt == refundedAt)&&(identical(other.refundReason, refundReason) || other.refundReason == refundReason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderId,transactionId,paymentMethod,amount,currency,status,chapaTxRef,const DeepCollectionEquality().hash(chapaResponse),const DeepCollectionEquality().hash(paymentData),paidAt,refundedAt,refundReason,createdAt);

@override
String toString() {
  return 'Payment(id: $id, orderId: $orderId, transactionId: $transactionId, paymentMethod: $paymentMethod, amount: $amount, currency: $currency, status: $status, chapaTxRef: $chapaTxRef, chapaResponse: $chapaResponse, paymentData: $paymentData, paidAt: $paidAt, refundedAt: $refundedAt, refundReason: $refundReason, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $PaymentCopyWith<$Res>  {
  factory $PaymentCopyWith(Payment value, $Res Function(Payment) _then) = _$PaymentCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'order_id') String orderId,@JsonKey(name: 'transaction_id') String? transactionId,@JsonKey(name: 'payment_method') String? paymentMethod, double amount, String currency, String status,@JsonKey(name: 'chapa_tx_ref') String? chapaTxRef,@JsonKey(name: 'chapa_response') Map<String, dynamic>? chapaResponse,@JsonKey(name: 'payment_data') Map<String, dynamic>? paymentData,@JsonKey(name: 'paid_at') DateTime? paidAt,@JsonKey(name: 'refunded_at') DateTime? refundedAt,@JsonKey(name: 'refund_reason') String? refundReason,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class _$PaymentCopyWithImpl<$Res>
    implements $PaymentCopyWith<$Res> {
  _$PaymentCopyWithImpl(this._self, this._then);

  final Payment _self;
  final $Res Function(Payment) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderId = null,Object? transactionId = freezed,Object? paymentMethod = freezed,Object? amount = null,Object? currency = null,Object? status = null,Object? chapaTxRef = freezed,Object? chapaResponse = freezed,Object? paymentData = freezed,Object? paidAt = freezed,Object? refundedAt = freezed,Object? refundReason = freezed,Object? createdAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,transactionId: freezed == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,chapaTxRef: freezed == chapaTxRef ? _self.chapaTxRef : chapaTxRef // ignore: cast_nullable_to_non_nullable
as String?,chapaResponse: freezed == chapaResponse ? _self.chapaResponse : chapaResponse // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,paymentData: freezed == paymentData ? _self.paymentData : paymentData // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,refundedAt: freezed == refundedAt ? _self.refundedAt : refundedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,refundReason: freezed == refundReason ? _self.refundReason : refundReason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Payment].
extension PaymentPatterns on Payment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Payment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Payment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Payment value)  $default,){
final _that = this;
switch (_that) {
case _Payment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Payment value)?  $default,){
final _that = this;
switch (_that) {
case _Payment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'transaction_id')  String? transactionId, @JsonKey(name: 'payment_method')  String? paymentMethod,  double amount,  String currency,  String status, @JsonKey(name: 'chapa_tx_ref')  String? chapaTxRef, @JsonKey(name: 'chapa_response')  Map<String, dynamic>? chapaResponse, @JsonKey(name: 'payment_data')  Map<String, dynamic>? paymentData, @JsonKey(name: 'paid_at')  DateTime? paidAt, @JsonKey(name: 'refunded_at')  DateTime? refundedAt, @JsonKey(name: 'refund_reason')  String? refundReason, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that.id,_that.orderId,_that.transactionId,_that.paymentMethod,_that.amount,_that.currency,_that.status,_that.chapaTxRef,_that.chapaResponse,_that.paymentData,_that.paidAt,_that.refundedAt,_that.refundReason,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'transaction_id')  String? transactionId, @JsonKey(name: 'payment_method')  String? paymentMethod,  double amount,  String currency,  String status, @JsonKey(name: 'chapa_tx_ref')  String? chapaTxRef, @JsonKey(name: 'chapa_response')  Map<String, dynamic>? chapaResponse, @JsonKey(name: 'payment_data')  Map<String, dynamic>? paymentData, @JsonKey(name: 'paid_at')  DateTime? paidAt, @JsonKey(name: 'refunded_at')  DateTime? refundedAt, @JsonKey(name: 'refund_reason')  String? refundReason, @JsonKey(name: 'created_at')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _Payment():
return $default(_that.id,_that.orderId,_that.transactionId,_that.paymentMethod,_that.amount,_that.currency,_that.status,_that.chapaTxRef,_that.chapaResponse,_that.paymentData,_that.paidAt,_that.refundedAt,_that.refundReason,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'transaction_id')  String? transactionId, @JsonKey(name: 'payment_method')  String? paymentMethod,  double amount,  String currency,  String status, @JsonKey(name: 'chapa_tx_ref')  String? chapaTxRef, @JsonKey(name: 'chapa_response')  Map<String, dynamic>? chapaResponse, @JsonKey(name: 'payment_data')  Map<String, dynamic>? paymentData, @JsonKey(name: 'paid_at')  DateTime? paidAt, @JsonKey(name: 'refunded_at')  DateTime? refundedAt, @JsonKey(name: 'refund_reason')  String? refundReason, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that.id,_that.orderId,_that.transactionId,_that.paymentMethod,_that.amount,_that.currency,_that.status,_that.chapaTxRef,_that.chapaResponse,_that.paymentData,_that.paidAt,_that.refundedAt,_that.refundReason,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Payment implements Payment {
  const _Payment({required this.id, @JsonKey(name: 'order_id') required this.orderId, @JsonKey(name: 'transaction_id') this.transactionId, @JsonKey(name: 'payment_method') this.paymentMethod, required this.amount, this.currency = 'ETB', this.status = 'pending', @JsonKey(name: 'chapa_tx_ref') this.chapaTxRef, @JsonKey(name: 'chapa_response') final  Map<String, dynamic>? chapaResponse, @JsonKey(name: 'payment_data') final  Map<String, dynamic>? paymentData, @JsonKey(name: 'paid_at') this.paidAt, @JsonKey(name: 'refunded_at') this.refundedAt, @JsonKey(name: 'refund_reason') this.refundReason, @JsonKey(name: 'created_at') this.createdAt}): _chapaResponse = chapaResponse,_paymentData = paymentData;
  factory _Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);

@override final  String id;
@override@JsonKey(name: 'order_id') final  String orderId;
@override@JsonKey(name: 'transaction_id') final  String? transactionId;
@override@JsonKey(name: 'payment_method') final  String? paymentMethod;
@override final  double amount;
@override@JsonKey() final  String currency;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'chapa_tx_ref') final  String? chapaTxRef;
 final  Map<String, dynamic>? _chapaResponse;
@override@JsonKey(name: 'chapa_response') Map<String, dynamic>? get chapaResponse {
  final value = _chapaResponse;
  if (value == null) return null;
  if (_chapaResponse is EqualUnmodifiableMapView) return _chapaResponse;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, dynamic>? _paymentData;
@override@JsonKey(name: 'payment_data') Map<String, dynamic>? get paymentData {
  final value = _paymentData;
  if (value == null) return null;
  if (_paymentData is EqualUnmodifiableMapView) return _paymentData;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey(name: 'paid_at') final  DateTime? paidAt;
@override@JsonKey(name: 'refunded_at') final  DateTime? refundedAt;
@override@JsonKey(name: 'refund_reason') final  String? refundReason;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentCopyWith<_Payment> get copyWith => __$PaymentCopyWithImpl<_Payment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Payment&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.status, status) || other.status == status)&&(identical(other.chapaTxRef, chapaTxRef) || other.chapaTxRef == chapaTxRef)&&const DeepCollectionEquality().equals(other._chapaResponse, _chapaResponse)&&const DeepCollectionEquality().equals(other._paymentData, _paymentData)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.refundedAt, refundedAt) || other.refundedAt == refundedAt)&&(identical(other.refundReason, refundReason) || other.refundReason == refundReason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderId,transactionId,paymentMethod,amount,currency,status,chapaTxRef,const DeepCollectionEquality().hash(_chapaResponse),const DeepCollectionEquality().hash(_paymentData),paidAt,refundedAt,refundReason,createdAt);

@override
String toString() {
  return 'Payment(id: $id, orderId: $orderId, transactionId: $transactionId, paymentMethod: $paymentMethod, amount: $amount, currency: $currency, status: $status, chapaTxRef: $chapaTxRef, chapaResponse: $chapaResponse, paymentData: $paymentData, paidAt: $paidAt, refundedAt: $refundedAt, refundReason: $refundReason, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PaymentCopyWith<$Res> implements $PaymentCopyWith<$Res> {
  factory _$PaymentCopyWith(_Payment value, $Res Function(_Payment) _then) = __$PaymentCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'order_id') String orderId,@JsonKey(name: 'transaction_id') String? transactionId,@JsonKey(name: 'payment_method') String? paymentMethod, double amount, String currency, String status,@JsonKey(name: 'chapa_tx_ref') String? chapaTxRef,@JsonKey(name: 'chapa_response') Map<String, dynamic>? chapaResponse,@JsonKey(name: 'payment_data') Map<String, dynamic>? paymentData,@JsonKey(name: 'paid_at') DateTime? paidAt,@JsonKey(name: 'refunded_at') DateTime? refundedAt,@JsonKey(name: 'refund_reason') String? refundReason,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class __$PaymentCopyWithImpl<$Res>
    implements _$PaymentCopyWith<$Res> {
  __$PaymentCopyWithImpl(this._self, this._then);

  final _Payment _self;
  final $Res Function(_Payment) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderId = null,Object? transactionId = freezed,Object? paymentMethod = freezed,Object? amount = null,Object? currency = null,Object? status = null,Object? chapaTxRef = freezed,Object? chapaResponse = freezed,Object? paymentData = freezed,Object? paidAt = freezed,Object? refundedAt = freezed,Object? refundReason = freezed,Object? createdAt = freezed,}) {
  return _then(_Payment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,transactionId: freezed == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,chapaTxRef: freezed == chapaTxRef ? _self.chapaTxRef : chapaTxRef // ignore: cast_nullable_to_non_nullable
as String?,chapaResponse: freezed == chapaResponse ? _self._chapaResponse : chapaResponse // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,paymentData: freezed == paymentData ? _self._paymentData : paymentData // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,refundedAt: freezed == refundedAt ? _self.refundedAt : refundedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,refundReason: freezed == refundReason ? _self.refundReason : refundReason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$OrderStatusHistory {

 String get id;@JsonKey(name: 'order_id') String get orderId;@JsonKey(name: 'old_status') String? get oldStatus;@JsonKey(name: 'new_status') String get newStatus;@JsonKey(name: 'updated_by') String? get updatedBy; String? get notes;@JsonKey(name: 'created_at') DateTime? get createdAt;
/// Create a copy of OrderStatusHistory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderStatusHistoryCopyWith<OrderStatusHistory> get copyWith => _$OrderStatusHistoryCopyWithImpl<OrderStatusHistory>(this as OrderStatusHistory, _$identity);

  /// Serializes this OrderStatusHistory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderStatusHistory&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.oldStatus, oldStatus) || other.oldStatus == oldStatus)&&(identical(other.newStatus, newStatus) || other.newStatus == newStatus)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderId,oldStatus,newStatus,updatedBy,notes,createdAt);

@override
String toString() {
  return 'OrderStatusHistory(id: $id, orderId: $orderId, oldStatus: $oldStatus, newStatus: $newStatus, updatedBy: $updatedBy, notes: $notes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $OrderStatusHistoryCopyWith<$Res>  {
  factory $OrderStatusHistoryCopyWith(OrderStatusHistory value, $Res Function(OrderStatusHistory) _then) = _$OrderStatusHistoryCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'order_id') String orderId,@JsonKey(name: 'old_status') String? oldStatus,@JsonKey(name: 'new_status') String newStatus,@JsonKey(name: 'updated_by') String? updatedBy, String? notes,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class _$OrderStatusHistoryCopyWithImpl<$Res>
    implements $OrderStatusHistoryCopyWith<$Res> {
  _$OrderStatusHistoryCopyWithImpl(this._self, this._then);

  final OrderStatusHistory _self;
  final $Res Function(OrderStatusHistory) _then;

/// Create a copy of OrderStatusHistory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderId = null,Object? oldStatus = freezed,Object? newStatus = null,Object? updatedBy = freezed,Object? notes = freezed,Object? createdAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,oldStatus: freezed == oldStatus ? _self.oldStatus : oldStatus // ignore: cast_nullable_to_non_nullable
as String?,newStatus: null == newStatus ? _self.newStatus : newStatus // ignore: cast_nullable_to_non_nullable
as String,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderStatusHistory].
extension OrderStatusHistoryPatterns on OrderStatusHistory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderStatusHistory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderStatusHistory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderStatusHistory value)  $default,){
final _that = this;
switch (_that) {
case _OrderStatusHistory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderStatusHistory value)?  $default,){
final _that = this;
switch (_that) {
case _OrderStatusHistory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'old_status')  String? oldStatus, @JsonKey(name: 'new_status')  String newStatus, @JsonKey(name: 'updated_by')  String? updatedBy,  String? notes, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderStatusHistory() when $default != null:
return $default(_that.id,_that.orderId,_that.oldStatus,_that.newStatus,_that.updatedBy,_that.notes,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'old_status')  String? oldStatus, @JsonKey(name: 'new_status')  String newStatus, @JsonKey(name: 'updated_by')  String? updatedBy,  String? notes, @JsonKey(name: 'created_at')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _OrderStatusHistory():
return $default(_that.id,_that.orderId,_that.oldStatus,_that.newStatus,_that.updatedBy,_that.notes,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'old_status')  String? oldStatus, @JsonKey(name: 'new_status')  String newStatus, @JsonKey(name: 'updated_by')  String? updatedBy,  String? notes, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _OrderStatusHistory() when $default != null:
return $default(_that.id,_that.orderId,_that.oldStatus,_that.newStatus,_that.updatedBy,_that.notes,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderStatusHistory implements OrderStatusHistory {
  const _OrderStatusHistory({required this.id, @JsonKey(name: 'order_id') required this.orderId, @JsonKey(name: 'old_status') this.oldStatus, @JsonKey(name: 'new_status') required this.newStatus, @JsonKey(name: 'updated_by') this.updatedBy, this.notes, @JsonKey(name: 'created_at') this.createdAt});
  factory _OrderStatusHistory.fromJson(Map<String, dynamic> json) => _$OrderStatusHistoryFromJson(json);

@override final  String id;
@override@JsonKey(name: 'order_id') final  String orderId;
@override@JsonKey(name: 'old_status') final  String? oldStatus;
@override@JsonKey(name: 'new_status') final  String newStatus;
@override@JsonKey(name: 'updated_by') final  String? updatedBy;
@override final  String? notes;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;

/// Create a copy of OrderStatusHistory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderStatusHistoryCopyWith<_OrderStatusHistory> get copyWith => __$OrderStatusHistoryCopyWithImpl<_OrderStatusHistory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderStatusHistoryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderStatusHistory&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.oldStatus, oldStatus) || other.oldStatus == oldStatus)&&(identical(other.newStatus, newStatus) || other.newStatus == newStatus)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderId,oldStatus,newStatus,updatedBy,notes,createdAt);

@override
String toString() {
  return 'OrderStatusHistory(id: $id, orderId: $orderId, oldStatus: $oldStatus, newStatus: $newStatus, updatedBy: $updatedBy, notes: $notes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$OrderStatusHistoryCopyWith<$Res> implements $OrderStatusHistoryCopyWith<$Res> {
  factory _$OrderStatusHistoryCopyWith(_OrderStatusHistory value, $Res Function(_OrderStatusHistory) _then) = __$OrderStatusHistoryCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'order_id') String orderId,@JsonKey(name: 'old_status') String? oldStatus,@JsonKey(name: 'new_status') String newStatus,@JsonKey(name: 'updated_by') String? updatedBy, String? notes,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class __$OrderStatusHistoryCopyWithImpl<$Res>
    implements _$OrderStatusHistoryCopyWith<$Res> {
  __$OrderStatusHistoryCopyWithImpl(this._self, this._then);

  final _OrderStatusHistory _self;
  final $Res Function(_OrderStatusHistory) _then;

/// Create a copy of OrderStatusHistory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderId = null,Object? oldStatus = freezed,Object? newStatus = null,Object? updatedBy = freezed,Object? notes = freezed,Object? createdAt = freezed,}) {
  return _then(_OrderStatusHistory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,oldStatus: freezed == oldStatus ? _self.oldStatus : oldStatus // ignore: cast_nullable_to_non_nullable
as String?,newStatus: null == newStatus ? _self.newStatus : newStatus // ignore: cast_nullable_to_non_nullable
as String,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
