// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Order _$OrderFromJson(Map<String, dynamic> json) => _Order(
  id: json['id'] as String,
  orderNumber: json['order_number'] as String,
  userId: json['user_id'] as String?,
  addressId: json['address_id'] as String?,
  shippingAddress: json['shipping_address'] as Map<String, dynamic>?,
  subtotal: (json['subtotal'] as num).toDouble(),
  shippingCost: (json['shipping_cost'] as num?)?.toDouble() ?? 0,
  taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
  discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
  totalAmount: (json['total_amount'] as num).toDouble(),
  paymentMethod: json['payment_method'] as String?,
  paymentStatus: json['payment_status'] as String? ?? 'pending',
  orderStatus: json['order_status'] as String? ?? 'pending',
  notes: json['notes'] as String?,
  adminNotes: json['admin_notes'] as String?,
  estimatedDeliveryDate: json['estimated_delivery_date'] == null
      ? null
      : DateTime.parse(json['estimated_delivery_date'] as String),
  trackingNumber: json['tracking_number'] as String?,
  carrier: json['carrier'] as String?,
  deliveredAt: json['delivered_at'] == null
      ? null
      : DateTime.parse(json['delivered_at'] as String),
  cancelledAt: json['cancelled_at'] == null
      ? null
      : DateTime.parse(json['cancelled_at'] as String),
  cancellationReason: json['cancellation_reason'] as String?,
  paidAt: json['paid_at'] == null
      ? null
      : DateTime.parse(json['paid_at'] as String),
  prescriptionUrl: json['prescription_url'] as String?,
  prescriptionStatus: json['prescription_status'] as String? ?? 'pending',
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  updatedBy: json['updated_by'] as String?,
  user: json['user'] == null
      ? null
      : Profile.fromJson(json['user'] as Map<String, dynamic>),
  items: (json['order_items'] as List<dynamic>?)
      ?.map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$OrderToJson(_Order instance) => <String, dynamic>{
  'id': instance.id,
  'order_number': instance.orderNumber,
  'user_id': instance.userId,
  'address_id': instance.addressId,
  'shipping_address': instance.shippingAddress,
  'subtotal': instance.subtotal,
  'shipping_cost': instance.shippingCost,
  'tax_amount': instance.taxAmount,
  'discount_amount': instance.discountAmount,
  'total_amount': instance.totalAmount,
  'payment_method': instance.paymentMethod,
  'payment_status': instance.paymentStatus,
  'order_status': instance.orderStatus,
  'notes': instance.notes,
  'admin_notes': instance.adminNotes,
  'estimated_delivery_date': instance.estimatedDeliveryDate?.toIso8601String(),
  'tracking_number': instance.trackingNumber,
  'carrier': instance.carrier,
  'delivered_at': instance.deliveredAt?.toIso8601String(),
  'cancelled_at': instance.cancelledAt?.toIso8601String(),
  'cancellation_reason': instance.cancellationReason,
  'paid_at': instance.paidAt?.toIso8601String(),
  'prescription_url': instance.prescriptionUrl,
  'prescription_status': instance.prescriptionStatus,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
  'updated_by': instance.updatedBy,
  'user': instance.user?.toJson(),
  'order_items': instance.items?.map((e) => e.toJson()).toList(),
};

_OrderItem _$OrderItemFromJson(Map<String, dynamic> json) => _OrderItem(
  id: json['id'] as String,
  orderId: json['order_id'] as String,
  productId: json['product_id'] as String?,
  sellerId: json['seller_id'] as String?,
  variantCombinationId: json['variant_combination_id'] as String?,
  quantity: (json['quantity'] as num).toInt(),
  priceAtPurchase: (json['price_at_purchase'] as num).toDouble(),
  status: json['status'] as String? ?? 'pending',
  products: const ProductNullableJsonConverter().fromJson(
    json['products'] as Map<String, dynamic>?,
  ),
);

Map<String, dynamic> _$OrderItemToJson(
  _OrderItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'order_id': instance.orderId,
  'product_id': instance.productId,
  'seller_id': instance.sellerId,
  'variant_combination_id': instance.variantCombinationId,
  'quantity': instance.quantity,
  'price_at_purchase': instance.priceAtPurchase,
  'status': instance.status,
  'products': const ProductNullableJsonConverter().toJson(instance.products),
};

_Payment _$PaymentFromJson(Map<String, dynamic> json) => _Payment(
  id: json['id'] as String,
  orderId: json['order_id'] as String,
  transactionId: json['transaction_id'] as String?,
  paymentMethod: json['payment_method'] as String?,
  amount: (json['amount'] as num).toDouble(),
  currency: json['currency'] as String? ?? 'ETB',
  status: json['status'] as String? ?? 'pending',
  chapaTxRef: json['chapa_tx_ref'] as String?,
  chapaResponse: json['chapa_response'] as Map<String, dynamic>?,
  paymentData: json['payment_data'] as Map<String, dynamic>?,
  paidAt: json['paid_at'] == null
      ? null
      : DateTime.parse(json['paid_at'] as String),
  refundedAt: json['refunded_at'] == null
      ? null
      : DateTime.parse(json['refunded_at'] as String),
  refundReason: json['refund_reason'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$PaymentToJson(_Payment instance) => <String, dynamic>{
  'id': instance.id,
  'order_id': instance.orderId,
  'transaction_id': instance.transactionId,
  'payment_method': instance.paymentMethod,
  'amount': instance.amount,
  'currency': instance.currency,
  'status': instance.status,
  'chapa_tx_ref': instance.chapaTxRef,
  'chapa_response': instance.chapaResponse,
  'payment_data': instance.paymentData,
  'paid_at': instance.paidAt?.toIso8601String(),
  'refunded_at': instance.refundedAt?.toIso8601String(),
  'refund_reason': instance.refundReason,
  'created_at': instance.createdAt?.toIso8601String(),
};

_OrderStatusHistory _$OrderStatusHistoryFromJson(Map<String, dynamic> json) =>
    _OrderStatusHistory(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      oldStatus: json['old_status'] as String?,
      newStatus: json['new_status'] as String,
      updatedBy: json['updated_by'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$OrderStatusHistoryToJson(_OrderStatusHistory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'order_id': instance.orderId,
      'old_status': instance.oldStatus,
      'new_status': instance.newStatus,
      'updated_by': instance.updatedBy,
      'notes': instance.notes,
      'created_at': instance.createdAt?.toIso8601String(),
    };
