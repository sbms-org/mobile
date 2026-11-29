import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../providers/cart_provider.dart';
import '../services/notification_service.dart';
import '../utils/logger.dart';

final orderApiProvider = Provider<OrderApi>(
  (ref) => OrderApi(Supabase.instance.client, ref),
);

class OrderApi {
  final SupabaseClient _supabase;
  final Ref _ref;

  OrderApi(this._supabase, this._ref);

  /// Create a new order from provided cart items
  Future<Map<String, dynamic>> createOrder({
    required List<CartItem> items,
    required Map<String, dynamic> shippingAddress,
    required double shippingCost,
    required String paymentMethod,
    String? prescriptionUrl,
    String? notes,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      // Verify the user is a customer (sellers cannot place orders)
      final profile = await _supabase
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .single();
      if (profile['role'] != 'customer') throw 'Only customers can place orders';

      if (items.isEmpty) throw 'Cart is empty';

      // 1. Calculate subtotal from provided items
      double subtotal = 0;
      for (var item in items) {
        subtotal += item.quantity * item.product.price;
      }

      // 2. Create order
      final orderNumber = 'ORD-${DateTime.now().millisecondsSinceEpoch}';
      final totalAmount = subtotal + shippingCost;

      final order = await _supabase
          .from('orders')
          .insert({
            'user_id': user.id,
            'order_number': orderNumber,
            'shipping_address': shippingAddress,
            'subtotal': subtotal,
            'shipping_cost': shippingCost,
            'total_amount': totalAmount,
            'payment_method': paymentMethod,
            'order_status': 'pending',
            'payment_status': 'pending',
            'prescription_url': prescriptionUrl,
            'prescription_status': prescriptionUrl != null ? 'pending' : 'none',
            'notes': notes,
          })
          .select()
          .single();

      // 3. Create order items from provided list
      final orderItems = items.map((item) => {
        'order_id': order['id'],
        'product_id': item.product.id,
        'quantity': item.quantity,
        'price_at_purchase': item.product.price,
        'seller_id': item.product.sellerId, // Ensure seller_id is captured
      }).toList();

      await _supabase.from('order_items').insert(orderItems);

      // Notify sellers and admins about the new order
      try {
        final notificationService = NotificationService(_supabase);
        final sellerIds = items.map((item) => item.product.sellerId).toSet();
        await notificationService.notifySellers(
          orderId: order['id'],
          sellerIds: sellerIds.toList(),
        );
        await notificationService.notifyAdmins(
          type: 'order',
          title: 'New Order Placed',
          message: 'A new order has been placed on the platform.',
          relatedId: order['id'],
          relatedType: 'order',
        );
      } catch (e, st) {
        AppLogger.e('Failed to send order notifications: $e', e, st);
      }

      return order;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch all orders for current user
  Future<List<Order>> fetchOrders() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final data = await _supabase
          .from('orders')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return (data as List).map((json) => Order.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch all orders for current user with items
  Future<List<Map<String, dynamic>>> fetchUserOrders() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final data = await _supabase
          .from('orders')
          .select('*, items:order_items(*, product:products(*))')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get specific order by ID
  Future<Map<String, dynamic>> getOrderById(String orderId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      final data = await _supabase
          .from('orders')
          .select('*, items:order_items(*, product:products(*), seller:sellers(store_name)), payments(*)')
          .eq('id', orderId)
          .eq('user_id', user.id)
          .single();

      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Update payment status for an order
  Future<void> updatePaymentStatus(String orderId, String status) async {
    try {
      await _supabase
          .from('orders')
          .update({
            'payment_status': status,
            if (status == 'paid') 'paid_at': DateTime.now().toIso8601String(),
          })
          .eq('id', orderId);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Cancel an order
  Future<void> cancelOrder(String orderId, String reason) async {
    try {
      await _supabase
          .from('orders')
          .update({
            'order_status': 'cancelled',
            'cancelled_at': DateTime.now().toIso8601String(),
            'cancellation_reason': reason,
          })
          .eq('id', orderId);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch status history for an order
  Future<List<Map<String, dynamic>>> fetchOrderStatusHistory(String orderId) async {
    try {
      final data = await _supabase
          .from('order_status_history')
          .select()
          .eq('order_id', orderId)
          .order('created_at', ascending: true);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(Object e) {
    if (e is PostgrestException) {
      return e.message;
    }
    return e.toString();
  }
}
