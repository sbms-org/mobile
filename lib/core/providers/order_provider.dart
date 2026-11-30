import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../api/order_api.dart';
import '../models/order_model.dart';
import 'package:servicebook/core/providers/auth_provider.dart';

class OrdersNotifier extends StateNotifier<AsyncValue<List<Order>>> {
  final OrderApi _api;
  final Ref _ref;

  OrdersNotifier(this._api, this._ref) : super(const AsyncValue.loading()) {
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    state = const AsyncValue.loading();
    try {
      final orders = await _api.fetchOrders();
      state = AsyncValue.data(orders);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final ordersProvider = StateNotifierProvider<OrdersNotifier, AsyncValue<List<Order>>>((ref) {
  final api = ref.watch(orderApiProvider);
  return OrdersNotifier(api, ref);
});

final orderStreamProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  
  return Supabase.instance.client
      .from('orders')
      .stream(primaryKey: ['id'])
      .eq('user_id', user.id)
      .order('created_at', ascending: false);
});

final orderDetailsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, orderId) async {
  final orderApi = ref.watch(orderApiProvider);
  return orderApi.getOrderById(orderId);
});
