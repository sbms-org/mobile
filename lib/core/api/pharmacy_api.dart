import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:geolocator/geolocator.dart';
import 'package:servicebook/core/utils/logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

final pharmacyApiProvider = Provider<PharmacyApi>(
  (ref) => PharmacyApi(Supabase.instance.client),
);

const _cloudinaryCloudName = 'dinhytdqm';
const _cloudinaryUploadPreset = 'ml_default';
const _cloudinaryApiKey = '469711434959164';
const _cloudinaryApiSecret =
    'lIRFAQ-5pRBVT-t4QPIapaVWmRA'; // hardcoded as requested
const _cloudinaryUploadUrl =
    'https://api.cloudinary.com/v1_1/$_cloudinaryCloudName/image/upload';

class PharmacyApi {
  final SupabaseClient _supabase;

  PharmacyApi(this._supabase);

  Future<String> uploadFileToSupabase(
    String filePath, {
    Uint8List? bytes,
    String bucket = 'products',
  }) async {
    AppLogger.i('Supabase storage upload requested for file: $filePath');
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Authentication required');

      final fileExt = filePath.split('.').last;
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${(DateTime.now().microsecondsSinceEpoch % 1000)}.$fileExt';
      final path = '${user.id}/$fileName';

      if (bytes != null) {
        await _supabase.storage.from(bucket).uploadBinary(path, bytes);
      } else {
        // Fallback to File for mobile/desktop if bytes not provided
        final file = File(filePath);
        await _supabase.storage.from(bucket).upload(path, file);
      }
      
      final url = _supabase.storage.from(bucket).getPublicUrl(path);

      AppLogger.i('Supabase storage upload success: $url');
      return url;
    } catch (e, st) {
      AppLogger.e('Supabase storage upload exception: $e', e, st);
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getPharmacyProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        AppLogger.w('getPharmacyProfile called when user is null');
        return null;
      }

      AppLogger.i('Fetching pharmacy profile for user_id=${user.id}');
      final data = await _supabase
          .from('sellers')
          .select('*, user:profiles!user_id(*)')
          .eq('user_id', user.id)
          .maybeSingle();

      AppLogger.i('Pharmacy profile fetched successfully for user_id=${user.id}: ${data != null ? 'found' : 'not found'}');
      if (data != null) {
        AppLogger.d('Pharmacy profile data: $data');
      }
      return data;
    } on PostgrestException catch (e, st) {
      AppLogger.e('getPharmacyProfile PostgrestException: ${e.message}', e, st);
      throw Exception(e.message);
    } catch (e, st) {
      AppLogger.e('getPharmacyProfile exception: $e', e, st);
      throw Exception(e.toString());
    }
  }

  Future<Map<String, dynamic>> getPharmacyById(String id) async {
    try {
      AppLogger.i('getPharmacyById requested: id=$id');
      final data = await _supabase
          .from('sellers')
          .select('*, user:profiles!user_id(*)')
          .eq('id', id)
          .single();

      AppLogger.i('getPharmacyById success: store_name=${data['store_name']}');
      return data;
    } on PostgrestException catch (e, st) {
      AppLogger.e('getPharmacyById PostgrestException for id=$id: ${e.message}', e, st);
      throw Exception(e.message);
    } catch (e, st) {
      AppLogger.e('getPharmacyById exception for id=$id: $e', e, st);
      throw Exception(e.toString());
    }
  }

  Future<List<Map<String, dynamic>>> fetchAllPharmacies() async {
    try {
      AppLogger.i('fetchAllPharmacies requested');

      // Get active subscription IDs - only show pharmacies with active subscriptions
      final activeSubscriptions = await _supabase
          .from('pharmacy_subscriptions')
          .select('pharmacy_id')
          .eq('status', 'active')
          .or('subscription_end_date.is.null,subscription_end_date.gt.' + DateTime.now().toIso8601String());

      final activePharmacyIds = (activeSubscriptions as List)
          .map((s) => s['pharmacy_id'] as String)
          .toList();

      if (activePharmacyIds.isEmpty) {
        AppLogger.i('fetchAllPharmacies: no active subscriptions found');
        return [];
      }

      final data = await _supabase
          .from('sellers')
          .select('*, user:profiles!user_id(*)')
          .eq('approval_status', 'approved')
          .inFilter('id', activePharmacyIds)
          .order('created_at', ascending: false);

      AppLogger.i('fetchAllPharmacies success: found ${data.length} pharmacies');
      AppLogger.d('fetchAllPharmacies data sample: ${data.take(2).toList()}');
      return List<Map<String, dynamic>>.from(data);
    } on PostgrestException catch (e, st) {
      AppLogger.e('fetchAllPharmacies PostgrestException: ${e.message}', e, st);
      throw Exception(e.message);
    } catch (e, st) {
      AppLogger.e('fetchAllPharmacies exception: $e', e, st);
      throw Exception(e.toString());
    }
  }

  Future<Map<String, dynamic>> registerPharmacy({
    required String storeName,
    required String storeDescription,
    required String businessAddress,
    required String businessPhone,
    required String storeSlug,
    String? businessLicenseUrl,
    String? verificationDocUrl,
    String? storeLogoUrl,
    double? latitude,
    double? longitude,
    String? bankName,
    String? bankAccountName,
    String? bankAccountNumber,
    String? businessRegistration,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null || user.id.isEmpty) {
        AppLogger.w('registerPharmacy tried with unauthenticated user');
        throw Exception(
          'Not authenticated. Please log in to register pharmacy.',
        );
      }

      AppLogger.i('registerPharmacy requested: user=${user.id}, store=$storeName');

      final userId = user.id;
      // Avoid duplicate user_id insert when there is an existing pharmacy request
      final existingSeller = await _supabase
          .from('sellers')
          .select('id, approval_status')
          .eq('user_id', userId)
          .maybeSingle();

      if (existingSeller != null) {
        AppLogger.d('Existing seller record found: $existingSeller');
        final existingStatus =
            (existingSeller['approval_status'] as String?) ?? 'pending';
        if (existingStatus == 'pending') {
          AppLogger.w('User ${user.id} already has pending application');
          throw Exception(
            'Application still under review; you cannot apply again yet.',
          );
        }
        if (existingStatus == 'approved') {
          AppLogger.w('User ${user.id} already approved as seller');
          throw Exception('You already have an approved pharmacy account.');
        }

        AppLogger.i(
          'Existing rejected seller found (id=${existingSeller['id']}), updating record',
        );
        final data = await _supabase
            .from('sellers')
            .update({
              'store_name': storeName,
              'store_slug': storeSlug,
              'store_description': storeDescription,
              'business_address': businessAddress,
              'business_phone': businessPhone,
              'business_license_url': businessLicenseUrl,
              'verification_doc_url': verificationDocUrl,
              'store_logo': storeLogoUrl,
              'latitude': latitude,
              'longitude': longitude,
              'bank_name': bankName,
              'bank_account_name': bankAccountName,
              'bank_account_number': bankAccountNumber,
              'business_registration': businessRegistration,
              'approval_status': 'pending',
            })
            .eq('user_id', user.id)
            .select()
            .single();

        AppLogger.i('Seller record updated successfully: ${data['id']}');

        await _supabase
            .from('profiles')
            .update({'role': 'seller'})
            .eq('id', user.id);

        AppLogger.i('Profile role updated to seller for user ${user.id}');

        return data;
      }

      AppLogger.d('Inserting new seller record');
      final data = await _supabase
          .from('sellers')
          .insert({
            'user_id': user.id,
            'store_name': storeName,
            'store_slug': storeSlug,
            'store_description': storeDescription,
            'business_address': businessAddress,
            'business_phone': businessPhone,
            'business_license_url': businessLicenseUrl,
            'verification_doc_url': verificationDocUrl,
            'store_logo': storeLogoUrl,
            'latitude': latitude,
            'longitude': longitude,
            'bank_name': bankName,
            'bank_account_name': bankAccountName,
            'bank_account_number': bankAccountNumber,
            'business_registration': businessRegistration,
            'approval_status': 'pending',
          })
          .select()
          .single();

      AppLogger.i('Seller record inserted successfully: ${data['id']}');

      await _supabase
          .from('profiles')
          .update({'role': 'seller'})
          .eq('id', user.id);

      AppLogger.i('Profile role updated to seller for user ${user.id}');

      return data;
    } on PostgrestException catch (e, st) {
      AppLogger.e('registerPharmacy PostgrestException: ${e.message}', e, st);
      throw Exception(e.message);
    } catch (e, st) {
      AppLogger.e('registerPharmacy exception: $e', e, st);
      throw Exception(e.toString());
    }
  }

  Future<Map<String, dynamic>> updatePharmacyProfile(
    Map<String, dynamic> updates,
  ) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Not authenticated');

      AppLogger.i('updatePharmacyProfile requested for user ${user.id} with updates: $updates');
      final data = await _supabase
          .from('sellers')
          .update(updates)
          .eq('user_id', user.id)
          .select()
          .single();
      AppLogger.i('updatePharmacyProfile success for user ${user.id}');
      return data;
    } on PostgrestException catch (e, st) {
      AppLogger.e('updatePharmacyProfile PostgrestException: ${e.message}', e, st);
      throw Exception(e.message);
    } catch (e, st) {
      AppLogger.e('updatePharmacyProfile exception: $e', e, st);
      throw Exception(e.toString());
    }
  }

  Future<Map<String, dynamic>> getPharmacyDashboard() async {
    try {
      final user = _supabase.auth.currentUser;
      final pharmacy = await getPharmacyProfile();
      if (pharmacy == null) {
        throw Exception('Pharmacy profile not found');
      }

      final pharmacyId = pharmacy['id'];
      AppLogger.d('Fetching dashboard stats for pharmacyId=$pharmacyId');

      // 1. Total Products
      final productResponse = await _supabase
          .from('products')
          .select('id')
          .eq('seller_id', pharmacyId);
      final productCount = productResponse.length;

      // 2. Low Stock Count
      final lowStockResponse = await _supabase
          .from('products')
          .select('id')
          .eq('seller_id', pharmacyId)
          .lte('quantity', 5);
      final lowStockCount = lowStockResponse.length;

      // 3. Pending Orders (Unique pending orders involving this seller)
      final pendingOrdersResponse = await _supabase
          .from('order_items')
          .select('order_id')
          .eq('seller_id', pharmacyId)
          .eq('status', 'pending');
      final uniquePendingIds = (pendingOrdersResponse as List)
          .map((i) => i['order_id'] as String)
          .toSet();
      final pendingOrderCount = uniquePendingIds.length;

      // 4. Use Synchronized Fields from Sellers Table
      final totalRevenue = (pharmacy['total_revenue'] as num?)?.toDouble() ?? 0.0;
      final totalOrderCount = (pharmacy['total_orders'] as int?) ?? 0;

      // 5. Fetch Sales Trend (Last 7 days)
      final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7)).toIso8601String();
      final trendResponse = await _supabase
          .from('order_items')
          .select('created_at, price_at_purchase, quantity')
          .eq('seller_id', pharmacyId)
          .gte('created_at', sevenDaysAgo)
          .order('created_at', ascending: true);
      
      // 6. Fetch Top Products
      final topProductsResponse = await _supabase
          .from('products')
          .select('*')
          .eq('seller_id', pharmacyId)
          .order('sold_count', ascending: false)
          .limit(5);

      final dashboardData = {
        'totalProducts': productCount,
        'totalOrders': totalOrderCount,
        'pendingOrders': pendingOrderCount,
        'totalSales': totalRevenue,
        'lowStockCount': lowStockCount,
        'pharmacy': pharmacy,
        'salesTrend': trendResponse,
        'topProducts': topProductsResponse,
      };
      
      AppLogger.i('getPharmacyDashboard success: products=$productCount, sales=$totalRevenue');
      return dashboardData;
    } on PostgrestException catch (e, st) {
      AppLogger.e('getPharmacyDashboard PostgrestException: ${e.message}', e, st);
      throw Exception(e.message);
    } catch (e, st) {
      AppLogger.e('getPharmacyDashboard unknown error', e, st);
      throw Exception('Failed to load dashboard: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchPharmacyProducts() async {
    try {
      AppLogger.i('fetchPharmacyProducts requested');
      final pharmacy = await getPharmacyProfile();
      if (pharmacy == null) {
        AppLogger.w('fetchPharmacyProducts: pharmacy profile not found');
        return [];
      }

      AppLogger.d('Fetching products for pharmacy id=${pharmacy['id']}');
      final data = await _supabase
          .from('products')
          .select('*, categories(*)')
          .eq('seller_id', pharmacy['id'])
          .order('created_at', ascending: false);

      AppLogger.i('fetchPharmacyProducts success: found ${data.length} products');
      return List<Map<String, dynamic>>.from(data);
    } on PostgrestException catch (e, st) {
      AppLogger.e('fetchPharmacyProducts PostgrestException: ${e.message}', e, st);
      throw Exception(e.message);
    } catch (e, st) {
      AppLogger.e('fetchPharmacyProducts exception: $e', e, st);
      throw Exception(e.toString());
    }
  }

  Future<List<Map<String, dynamic>>> fetchNearbyPharmacies({
    required double latitude,
    required double longitude,
    double radiusInKm = 5.0,
  }) async {
    try {
      AppLogger.i('fetchNearbyPharmacies requested: lat=$latitude, lng=$longitude, radius=$radiusInKm');

      // Get active subscription IDs - only show pharmacies with active subscriptions
      final activeSubscriptions = await _supabase
          .from('pharmacy_subscriptions')
          .select('pharmacy_id')
          .eq('status', 'active')
          .or('subscription_end_date.is.null,subscription_end_date.gt.' + DateTime.now().toIso8601String());

      final activePharmacyIds = (activeSubscriptions as List)
          .map((s) => s['pharmacy_id'] as String)
          .toList();

      if (activePharmacyIds.isEmpty) {
        AppLogger.i('fetchNearbyPharmacies: no active subscriptions found');
        return [];
      }

      final latDelta = radiusInKm / 111.0;
      final lngDelta = radiusInKm / 111.0;

      var data = await _supabase
          .from('sellers')
          .select('*, user:profiles!user_id(*)')
          .eq('approval_status', 'approved')
          .inFilter('id', activePharmacyIds)
          .gte('latitude', latitude - latDelta)
          .lte('latitude', latitude + latDelta)
          .gte('longitude', longitude - lngDelta)
          .lte('longitude', longitude + lngDelta);

      if (data.isEmpty) {
        AppLogger.w('No subscribed nearby pharmacies found');
        return [];
      }

      final pharmacies = List<Map<String, dynamic>>.from(data);
      AppLogger.d('Bounding box search found ${pharmacies.length} pharmacies');

      // Fine filter by exact distance
      final filtered = pharmacies.where((p) {
        if (p['latitude'] == null || p['longitude'] == null) return false;
        final distance = Geolocator.distanceBetween(
          latitude,
          longitude,
          (p['latitude'] as num).toDouble(),
          (p['longitude'] as num).toDouble(),
        );
        return distance <= (radiusInKm * 1000);
      }).toList();

      AppLogger.i('fetchNearbyPharmacies success: filtered to ${filtered.length} within radius');
      return filtered;
    } on PostgrestException catch (e, st) {
      AppLogger.e('fetchNearbyPharmacies PostgrestException: ${e.message}', e, st);
      throw Exception(e.message);
    } catch (e, st) {
      AppLogger.e('fetchNearbyPharmacies exception: $e', e, st);
      throw Exception(e.toString());
    }
  }

  Future<void> updateLocation(double latitude, double longitude) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        AppLogger.w('updateLocation called but user is null');
        return;
      }

      AppLogger.i('Updating location for user ${user.id}: lat=$latitude, lng=$longitude');
      await _supabase
          .from('profiles')
          .update({'latitude': latitude, 'longitude': longitude})
          .eq('id', user.id);
      AppLogger.i('Location updated successfully for user ${user.id}');
    } catch (e, st) {
      AppLogger.e('Error updating user location: $e', e, st);
    }
  }
}
