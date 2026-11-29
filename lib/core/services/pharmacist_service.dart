import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile_model.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../utils/logger.dart';
import '../api/pharmacy_api.dart';

class PharmacistService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final PharmacyApi _pharmacyApi = PharmacyApi(Supabase.instance.client);

  Future<Seller> getPharmacyProfile() async {
    try {
      final data = await _pharmacyApi.getPharmacyProfile();
      if (data == null) throw Exception('Pharmacy profile not found');
      return Seller.fromJson(data);
    } catch (e) {
      AppLogger.e('Failed to load pharmacy profile', e);
      throw Exception('Failed to load pharmacy profile: $e');
    }
  }

  Future<Seller> updatePharmacyProfile(Map<String, dynamic> data) async {
    try {
      final updated = await _pharmacyApi.updatePharmacyProfile(data);
      return Seller.fromJson(updated);
    } catch (e) {
      AppLogger.e('Failed to update pharmacy profile', e);
      throw Exception('Failed to update pharmacy profile: $e');
    }
  }

  Future<String> uploadLogo(XFile logoFile) async {
    try {
      return await _pharmacyApi.uploadFileToSupabase(
        logoFile.path,
        bytes: await logoFile.readAsBytes(),
        bucket: 'pharmacy_logos',
      );
    } catch (e) {
      AppLogger.e('Failed to upload logo', e);
      throw Exception('Failed to upload logo: $e');
    }
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      return await _pharmacyApi.getPharmacyDashboard();
    } catch (e) {
      AppLogger.e('Failed to load dashboard stats', e);
      throw Exception('Failed to load dashboard stats: $e');
    }
  }

  Future<List<Product>> getPharmacyMedications({
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    String? status,
  }) async {
    try {
      final pharmacy = await _pharmacyApi.getPharmacyProfile();
      if (pharmacy == null) return [];

      var query = _supabase
          .from('products')
          .select('*, categories(*)')
          .eq('seller_id', pharmacy['id']);

      if (search != null && search.isNotEmpty) {
        query = query.ilike('name', '%$search%');
      }
      if (category != null) {
        query = query.eq('category_id', category);
      }
      if (status != null) {
        query = query.eq('approval_status', status);
      }

      final from = (page - 1) * limit;
      final to = from + limit - 1;
      final data = await query
          .range(from, to)
          .order('created_at', ascending: false);

      return (data as List).map((e) => Product.fromJson(e)).toList();
    } catch (e) {
      AppLogger.e('Failed to load medications', e);
      throw Exception('Failed to load medications: $e');
    }
  }

  Future<Set<String>> getActiveFeaturedProductIds() async {
    try {
      final pharmacy = await _pharmacyApi.getPharmacyProfile();
      if (pharmacy == null) return {};
      final sellerId = pharmacy['id'];
      final now = DateTime.now().toIso8601String();
      final data = await _supabase
          .from('featured_product_payments')
          .select('product_id')
          .eq('pharmacy_id', sellerId)
          .eq('status', 'active')
          .eq('payment_status', 'active')
          .gte('end_date', now);
      return (data as List).map((e) => e['product_id'] as String).toSet();
    } catch (e) {
      AppLogger.e('Failed to get active featured product IDs', e);
      return {};
    }
  }

  Future<Product> createMedication(Map<String, dynamic> data, List<XFile>? images) async {
    try {
      final pharmacy = await _pharmacyApi.getPharmacyProfile();
      if (pharmacy == null) throw Exception('Pharmacy profile not found');

      final List<String> imageUrls = [];
      if (images != null && images.isNotEmpty) {
        for (final image in images) {
          final url = await _pharmacyApi.uploadFileToSupabase(
            image.path,
            bytes: await image.readAsBytes(),
            bucket: 'products',
          );
          imageUrls.add(url);
        }
      }

      final medicationData = {
        ...data,
        'seller_id': pharmacy['id'],
        'images': imageUrls,
        'is_published': true,
        'approval_status': 'approved',
      };

      final response = await _supabase
          .from('products')
          .insert(medicationData)
          .select('*, categories(*)')
          .single();

      return Product.fromJson(response);
    } catch (e) {
      AppLogger.e('Failed to create medication', e);
      throw Exception('Failed to create medication: $e');
    }
  }

  Future<Product> updateMedication(String id, Map<String, dynamic> data, List<XFile>? images) async {
    try {
      final List<String> imageUrls = [];
      if (images != null && images.isNotEmpty) {
        for (final image in images) {
          final url = await _pharmacyApi.uploadFileToSupabase(
            image.path,
            bytes: await image.readAsBytes(),
            bucket: 'products',
          );
          imageUrls.add(url);
        }
      }

      final updateData = {
        ...data,
      };
      
      if (imageUrls.isNotEmpty) {
        // Fetch current images first to potentially append?
        // For now, let's just replace or handle as needed.
        // Assuming data['images'] might contain existing ones.
        final current = await _supabase.from('products').select('images').eq('id', id).single();
        final existing = List<String>.from(current['images'] ?? []);
        updateData['images'] = [...existing, ...imageUrls];
      }

      final response = await _supabase
          .from('products')
          .update(updateData)
          .eq('id', id)
          .select('*, categories(*)')
          .single();

      return Product.fromJson(response);
    } catch (e) {
      AppLogger.e('Failed to update medication', e);
      throw Exception('Failed to update medication: $e');
    }
  }

  Future<void> deleteMedication(String id) async {
    try {
      await _supabase.from('products').delete().eq('id', id);
    } catch (e) {
      AppLogger.e('Failed to delete medication', e);
      throw Exception('Failed to delete medication: $e');
    }
  }

  Future<List<Order>> getPharmacyOrders({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    try {
      final pharmacy = await _pharmacyApi.getPharmacyProfile();
      AppLogger.d('Pharmacy profile for orders: $pharmacy');
      if (pharmacy == null) {
        AppLogger.w('Pharmacy profile is null, returning empty orders');
        return [];
      }

      final sellerId = pharmacy['id'];
      AppLogger.d('Fetching orders for seller_id: $sellerId with status: $status');

      var query = _supabase
          .from('orders')
          .select('*, user:profiles!user_id(*), order_items!inner(*, products(*))')
          .eq('order_items.seller_id', sellerId);

      if (status != null && status != 'all' && status.isNotEmpty) {
        // Filter by item-level status for this seller when provided
        query = query.eq('order_items.status', status.toLowerCase());
      }

      final from = (page - 1) * limit;
      final to = from + limit - 1;
      final data = await query
          .range(from, to)
          .order('created_at', ascending: false);

      AppLogger.d('Raw orders data count: ${(data as List).length}');
      
      final orders = (data as List).map((e) => Order.fromJson(e)).toList();
      AppLogger.d('Successfully parsed ${orders.length} orders');
      
      return orders;
    } catch (e) {
      AppLogger.e('Failed to load orders', e);
      throw Exception('Failed to load orders: $e');
    }
  }

  Future<void> updateOrder(String orderId, Map<String, dynamic> updates) async {
    try {
      await _supabase.from('orders').update(updates).eq('id', orderId);
      
      // If order_status is being updated, also update order_items status for this seller
      if (updates.containsKey('order_status')) {
        final status = updates['order_status'];
        final pharmacy = await _pharmacyApi.getPharmacyProfile();
        if (pharmacy != null) {
          await _supabase.from('order_items').update({
            'status': status,
          }).eq('order_id', orderId).eq('seller_id', pharmacy['id']);
        }
      }
    } catch (e) {
      AppLogger.e('Failed to update order', e);
      throw Exception('Failed to update order: $e');
    }
  }

  Future<Order> getOrderById(String orderId) async {
    try {
      final data = await _supabase
          .from('orders')
          .select('*, user:profiles!user_id(*), order_items(*, products(*))')
          .eq('id', orderId)
          .single();
      
      return Order.fromJson(data);
    } catch (e) {
      AppLogger.e('Failed to get order details', e);
      throw Exception('Failed to get order details: $e');
    }
  }

  Future<void> updateOrderStatus(
    String orderId, 
    String status, {
    String? notes,
  }) async {
    return updateOrder(orderId, {
      'order_status': status,
      if (notes != null) 'notes': notes,
    });
  }

  Future<Map<String, dynamic>> getEarnings() async {
    try {
      final pharmacy = await _pharmacyApi.getPharmacyProfile();
      if (pharmacy == null) return {};

      final response = await _supabase
          .from('order_items')
          .select('price_at_purchase, quantity')
          .eq('seller_id', pharmacy['id'])
          .inFilter('status', ['delivered', 'completed']);

      double totalRevenue = 0;
      for (final item in response) {
        totalRevenue +=
            (item['quantity'] as int) *
            (item['price_at_purchase'] as num).toDouble();
      }

      return {'revenue': totalRevenue};
    } catch (e) {
      AppLogger.e('Failed to get earnings', e);
      throw Exception('Failed to get earnings: $e');
    }
  }

  Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final results = await Future.wait([
        getPharmacyProfile(),
        getDashboardStats(),
        getPharmacyMedications(),
        getPharmacyOrders(),
        getEarnings(),
      ]);
      return {
        'profile': results[0],
        'stats': results[1],
        'medications': results[2],
        'orders': results[3],
        'earnings': results[4],
      };
    } catch (e) {
      AppLogger.e('Failed to load dashboard data', e);
      throw Exception('Failed to load dashboard data: $e');
    }
  }

  Future<Map<String, dynamic>> getAnalyticsData(String pharmacyId) async {
    try {
      AppLogger.i('Fetching analytics data for pharmacyId=$pharmacyId');

      final results = await Future.wait([
        // 1. Fetch products with categories for sales-by-category
        _supabase
            .from('products')
            .select('id, category:categories(name)')
            .eq('seller_id', pharmacyId),
        // 2. Fetch recent order items with prices for revenue-over-time
        _supabase
            .from('order_items')
            .select('created_at, price_at_purchase, quantity')
            .eq('seller_id', pharmacyId)
            .gte(
              'created_at',
              DateTime.now()
                  .subtract(const Duration(days: 30))
                  .toIso8601String(),
            )
            .order('created_at', ascending: true),
        // 3. Fetch order status counts for order distribution
        _supabase
            .from('order_items')
            .select('status')
            .eq('seller_id', pharmacyId),
      ]);

      final productsWithCategories = results[0] as List;
      final revenueData = results[1] as List;
      final statusData = results[2] as List;

      // Build product-id -> category map
      final productCategoryMap = <String, String>{};
      for (final p in productsWithCategories) {
        final category = p['category'];
        productCategoryMap[p['id'] as String] =
            (category is Map ? category['name'] as String? : null) ??
                'Uncategorized';
      }

      // Compute sales by category from order items
      Map<String, double> salesByCategory = {};
      if (productsWithCategories.isNotEmpty) {
        final orderItemResults = await _supabase
            .from('order_items')
            .select('product_id, quantity, price_at_purchase')
            .eq('seller_id', pharmacyId);
        for (final item in orderItemResults) {
          final productId = item['product_id'] as String;
          final category =
              productCategoryMap[productId] ?? 'Uncategorized';
          final total = (item['quantity'] as int) *
              (item['price_at_purchase'] as num).toDouble();
          salesByCategory[category] =
              (salesByCategory[category] ?? 0) + total;
        }
      }

      // Compute order status distribution
      Map<String, int> orderStatusDistribution = {};
      for (final item in statusData) {
        final status = item['status'] as String;
        orderStatusDistribution[status] =
            (orderStatusDistribution[status] ?? 0) + 1;
      }

      AppLogger.i(
        'Analytics data fetched: ${salesByCategory.length} categories, '
        '${revenueData.length} revenue points, '
        '${orderStatusDistribution.length} statuses',
      );

      return {
        'salesByCategory': salesByCategory,
        'revenueOverTime': revenueData,
        'orderStatusDistribution': orderStatusDistribution,
      };
    } catch (e) {
      AppLogger.e('Failed to get analytics data', e);
      throw Exception('Failed to get analytics data: $e');
    }
  }

  Future<Map<String, dynamic>> getLiveBadgeCounts() async {
    try {
      final pharmacy = await _pharmacyApi.getPharmacyProfile();
      if (pharmacy == null) {
        return {
          'pendingOrders': 0,
          'pendingPrescriptions': 0,
          'unreadMessages': 0,
        };
      }

      final pharmacyId = pharmacy['id'];
      final userId = pharmacy['user_id'] as String? ?? '';

      final results = await Future.wait<dynamic>([
        _supabase
            .from('order_items')
            .select('id')
            .eq('seller_id', pharmacyId)
            .eq('status', 'pending'),
        _supabase
            .from('orders')
            .select('id')
            .not('prescription_url', 'is', null)
            .eq('prescription_status', 'pending'),
        _getUnreadMessageCount(userId) as Future<dynamic>,
      ]);

      return {
        'pendingOrders': (results[0] as List).length,
        'pendingPrescriptions': (results[1] as List).length,
        'unreadMessages': results[2] as int,
      };
    } catch (e) {
      AppLogger.e('Failed to get live badge counts', e);
      return {
        'pendingOrders': 0,
        'pendingPrescriptions': 0,
        'unreadMessages': 0,
      };
    }
  }

  Future<Map<String, dynamic>> getAnalyticsSalesReport() async {
    try {
      final pharmacy = await _pharmacyApi.getPharmacyProfile();
      if (pharmacy == null) return {};
      final sellerId = pharmacy['id'];

      final data = await _supabase
          .from('order_items')
          .select('order_id, created_at, price_at_purchase, quantity')
          .eq('seller_id', sellerId)
          .inFilter('status', ['delivered', 'completed'])
          .order('created_at', ascending: true);

      double totalSales = 0;
      int totalItems = 0;
      final distinctOrders = <String>{};

      final Map<String, Map<String, dynamic>> byDate = {};
      for (final item in data) {
        distinctOrders.add(item['order_id'] as String);
        final date = (item['created_at'] as String).split('T')[0];
        byDate.putIfAbsent(date, () => {'date': date, 'totalSales': 0.0, 'itemsSold': 0});
        final qty = item['quantity'] as int;
        final price = (item['price_at_purchase'] as num).toDouble();
        final lineTotal = price * qty;
        byDate[date]!['totalSales'] = (byDate[date]!['totalSales'] as double) + lineTotal;
        byDate[date]!['itemsSold'] = (byDate[date]!['itemsSold'] as int) + qty;
        totalSales += lineTotal;
        totalItems += qty;
      }

      return {
        'totalSales': totalSales,
        'totalOrders': distinctOrders.length,
        'totalItems': totalItems,
        'salesByDate': byDate.values.toList(),
      };
    } catch (e) {
      AppLogger.e('Failed to get analytics sales report', e);
      return {};
    }
  }

  Future<Map<String, dynamic>> getProductPerformance() async {
    try {
      final pharmacy = await _pharmacyApi.getPharmacyProfile();
      if (pharmacy == null) return {};
      final sellerId = pharmacy['id'];

      final topSelling = await _supabase
          .from('products')
          .select('*, categories(name)')
          .eq('seller_id', sellerId)
          .order('sold_count', ascending: false)
          .limit(10);

      final lowStock = await _supabase
          .from('products')
          .select('*, categories(name)')
          .eq('seller_id', sellerId)
          .lt('quantity', 10)
          .order('quantity', ascending: true)
          .limit(10);

      final allProducts = await _supabase
          .from('products')
          .select('id, views')
          .eq('seller_id', sellerId);

      int totalViews = 0;
      for (final v in allProducts) {
        totalViews += (v['views'] as int?) ?? 0;
      }

      return {
        'topSelling': topSelling,
        'lowStock': lowStock,
        'totalProducts': (allProducts as List).length,
        'lowStockCount': (lowStock as List).length,
        'totalViews': totalViews,
      };
    } catch (e) {
      AppLogger.e('Failed to get product performance', e);
      return {};
    }
  }

  Future<List<Map<String, dynamic>>> getTransactions({
    int page = 1,
    int limit = 20,
    String? search,
    String? status,
  }) async {
    try {
      final pharmacy = await _pharmacyApi.getPharmacyProfile();
      if (pharmacy == null) return [];
      final sellerId = pharmacy['id'];

      final orderItems = await _supabase
          .from('order_items')
          .select('order_id')
          .eq('seller_id', sellerId);

      final orderIds = (orderItems as List)
          .map((o) => o['order_id'] as String)
          .toSet()
          .toList();
      if (orderIds.isEmpty) return [];

      var query = _supabase
          .from('payments')
          .select('''
            *,
            order:orders!inner(
              order_number, total_amount,
              customer:profiles!user_id(email, first_name, last_name)
            )
          ''')
          .inFilter('order_id', orderIds);

      if (status != null && status.isNotEmpty && status != 'all') {
        query = query.eq('status', status);
      }
      if (search != null && search.isNotEmpty) {
        query = query.or(
          'transaction_id.ilike.%$search%,chapa_tx_ref.ilike.%$search%',
        );
      }

      final from = (page - 1) * limit;
      final to = from + limit - 1;
      final data = await query
          .order('created_at', ascending: false)
          .range(from, to);

      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      AppLogger.e('Failed to get transactions', e);
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getPaymentLogs({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final pharmacy = await _pharmacyApi.getPharmacyProfile();
      if (pharmacy == null) return [];
      final sellerId = pharmacy['id'];

      final orderItems = await _supabase
          .from('order_items')
          .select('order_id')
          .eq('seller_id', sellerId);

      final orderIds = (orderItems as List)
          .map((o) => o['order_id'] as String)
          .toSet()
          .toList();
      if (orderIds.isEmpty) return [];

      final from = (page - 1) * limit;
      final to = from + limit - 1;
      final data = await _supabase
          .from('payments')
          .select('*, order:orders!inner(order_number)')
          .inFilter('order_id', orderIds)
          .order('created_at', ascending: false)
          .range(from, to);
      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      AppLogger.e('Failed to get payment logs', e);
      return [];
    }
  }

  Future<int> _getUnreadMessageCount(String userId) async {
    try {
      final chatParticipants = await _supabase
          .from('chat_participants')
          .select('chat_id')
          .eq('user_id', userId);

      if (chatParticipants.isEmpty) return 0;

      final chatIds = chatParticipants.map((cp) => cp['chat_id'] as String).toList();

      final messages = await _supabase
          .from('messages')
          .select('id')
          .inFilter('chat_id', chatIds)
          .neq('sender_id', userId)
          .eq('is_read', false);

      return (messages as List).length;
    } catch (e) {
      AppLogger.e('Failed to get unread message count', e);
      return 0;
    }
  }
}
