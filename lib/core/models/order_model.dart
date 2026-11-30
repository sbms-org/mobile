import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:servicebook/core/models/profile_model.dart';
import 'package:servicebook/core/models/product_model.dart';

part 'order_model.freezed.dart';
part 'order_model.g.dart';

@freezed
abstract class Order with _$Order {
  @JsonSerializable(explicitToJson: true)
  const factory Order({
    required String id,
    @JsonKey(name: 'order_number') required String orderNumber,
    @JsonKey(name: 'user_id') String? userId,
    @JsonKey(name: 'address_id') String? addressId,
    @JsonKey(name: 'shipping_address') Map<String, dynamic>? shippingAddress,
    required double subtotal,
    @JsonKey(name: 'shipping_cost') @Default(0) double shippingCost,
    @JsonKey(name: 'tax_amount') @Default(0) double taxAmount,
    @JsonKey(name: 'discount_amount') @Default(0) double discountAmount,
    @JsonKey(name: 'total_amount') required double totalAmount,
    @JsonKey(name: 'payment_method') String? paymentMethod,
    @JsonKey(name: 'payment_status') @Default('pending') String paymentStatus,
    @JsonKey(name: 'order_status') @Default('pending') String orderStatus,
    String? notes,
    @JsonKey(name: 'admin_notes') String? adminNotes,
    @JsonKey(name: 'estimated_delivery_date') DateTime? estimatedDeliveryDate,
    @JsonKey(name: 'tracking_number') String? trackingNumber,
    String? carrier,
    @JsonKey(name: 'delivered_at') DateTime? deliveredAt,
    @JsonKey(name: 'cancelled_at') DateTime? cancelledAt,
    @JsonKey(name: 'cancellation_reason') String? cancellationReason,
    @JsonKey(name: 'paid_at') DateTime? paidAt,
    @JsonKey(name: 'prescription_url') String? prescriptionUrl,
    @JsonKey(name: 'prescription_status')
    @Default('pending')
    String prescriptionStatus,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    @JsonKey(name: 'updated_by') String? updatedBy,
    Profile? user,
    @JsonKey(name: 'order_items') List<OrderItem>? items,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}

@freezed
abstract class OrderItem with _$OrderItem {
  @JsonSerializable(explicitToJson: true)
  const factory OrderItem({
    required String id,
    @JsonKey(name: 'order_id') required String orderId,
    @JsonKey(name: 'product_id') String? productId,
    @JsonKey(name: 'seller_id') String? sellerId,
    @JsonKey(name: 'variant_combination_id') String? variantCombinationId,
    required int quantity,
    @JsonKey(name: 'price_at_purchase') required double priceAtPurchase,
    @Default('pending') String status,
    @ProductNullableJsonConverter() Product? products,
  }) = _OrderItem;

  factory OrderItem.fromJson(Map<String, dynamic> json) =>
      _$OrderItemFromJson(json);
}

@freezed
abstract class Payment with _$Payment {
  const factory Payment({
    required String id,
    @JsonKey(name: 'order_id') required String orderId,
    @JsonKey(name: 'transaction_id') String? transactionId,
    @JsonKey(name: 'payment_method') String? paymentMethod,
    required double amount,
    @Default('ETB') String currency,
    @Default('pending') String status,
    @JsonKey(name: 'chapa_tx_ref') String? chapaTxRef,
    @JsonKey(name: 'chapa_response') Map<String, dynamic>? chapaResponse,
    @JsonKey(name: 'payment_data') Map<String, dynamic>? paymentData,
    @JsonKey(name: 'paid_at') DateTime? paidAt,
    @JsonKey(name: 'refunded_at') DateTime? refundedAt,
    @JsonKey(name: 'refund_reason') String? refundReason,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _Payment;

  factory Payment.fromJson(Map<String, dynamic> json) =>
      _$PaymentFromJson(json);
}

@freezed
abstract class OrderStatusHistory with _$OrderStatusHistory {
  const factory OrderStatusHistory({
    required String id,
    @JsonKey(name: 'order_id') required String orderId,
    @JsonKey(name: 'old_status') String? oldStatus,
    @JsonKey(name: 'new_status') required String newStatus,
    @JsonKey(name: 'updated_by') String? updatedBy,
    String? notes,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _OrderStatusHistory;

  factory OrderStatusHistory.fromJson(Map<String, dynamic> json) =>
      _$OrderStatusHistoryFromJson(json);
}
