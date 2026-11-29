import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile_model.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../services/pharmacist_service.dart';
import '../utils/logger.dart';

final pharmacistServiceProvider = Provider<PharmacistService>(
  (ref) => PharmacistService(),
);

class BadgeCounts {
  final int pendingOrders;
  final int pendingPrescriptions;
  final int unreadMessages;

  const BadgeCounts({
    this.pendingOrders = 0,
    this.pendingPrescriptions = 0,
    this.unreadMessages = 0,
  });
}

class PharmacistState {
  final Seller? pharmacyProfile;
  final Map<String, dynamic>? stats;
  final List<Product> medications;
  final List<Order> orders;
  final Map<String, dynamic>? earnings;
  final bool isLoading;
  final String? error;
  final BadgeCounts badgeCounts;

  const PharmacistState({
    this.pharmacyProfile,
    this.stats,
    this.medications = const [],
    this.orders = const [],
    this.earnings,
    this.isLoading = false,
    this.error,
    this.badgeCounts = const BadgeCounts(),
  });

  PharmacistState copyWith({
    Seller? pharmacyProfile,
    Map<String, dynamic>? stats,
    List<Product>? medications,
    List<Order>? orders,
    Map<String, dynamic>? earnings,
    bool? isLoading,
    String? error,
    bool clearError = false,
    BadgeCounts? badgeCounts,
  }) {
    return PharmacistState(
      pharmacyProfile: pharmacyProfile ?? this.pharmacyProfile,
      stats: stats ?? this.stats,
      medications: medications ?? this.medications,
      orders: orders ?? this.orders,
      earnings: earnings ?? this.earnings,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      badgeCounts: badgeCounts ?? this.badgeCounts,
    );
  }
}

// In Riverpod 3.x, AutoDisposeNotifier is replaced by Notifier
class PharmacistNotifier extends Notifier<PharmacistState> {
  @override
  PharmacistState build() => const PharmacistState();

  PharmacistService get _service => ref.read(pharmacistServiceProvider);

  Future<void> loadDashboard({bool silent = false}) async {
    if (state.isLoading) return;
    if (!silent) state = state.copyWith(isLoading: true, clearError: true);
    try {
      final data = await _service.getDashboardData();
      state = PharmacistState(
        pharmacyProfile: data['profile'] as Seller?,
        stats: data['stats'] as Map<String, dynamic>?,
        medications: data['medications'] as List<Product>? ?? [],
        orders: data['orders'] as List<Order>? ?? [],
        earnings: data['earnings'] as Map<String, dynamic>?,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadBadgeCounts() async {
    try {
      final counts = await _service.getLiveBadgeCounts();
      state = state.copyWith(
        badgeCounts: BadgeCounts(
          pendingOrders: counts['pendingOrders'] as int? ?? 0,
          pendingPrescriptions: counts['pendingPrescriptions'] as int? ?? 0,
          unreadMessages: counts['unreadMessages'] as int? ?? 0,
        ),
      );
    } catch (e) {
      AppLogger.e('Failed to load badge counts', e);
    }
  }

  Future<void> loadOrders({String? status, bool silent = false}) async {
    if (!silent) state = state.copyWith(isLoading: true, clearError: true);
    try {
      final orders = await _service.getPharmacyOrders(status: status);
      state = state.copyWith(orders: orders, isLoading: false);
    } catch (e) {
      if (!silent) state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMedications({bool silent = false}) async {
    if (!silent) state = state.copyWith(isLoading: true, clearError: true);
    try {
      final medications = await _service.getPharmacyMedications();
      state = state.copyWith(medications: medications, isLoading: false);
    } catch (e) {
      if (!silent) state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await _service.updatePharmacyProfile(data);
      state = state.copyWith(pharmacyProfile: profile, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addMedication(
    Map<String, dynamic> data,
    List<XFile>? images,
  ) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final medication = await _service.createMedication(data, images);
      state = state.copyWith(
        medications: [medication, ...state.medications],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateMedication(
    String id,
    Map<String, dynamic> data,
    List<XFile>? images,
  ) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final medication = await _service.updateMedication(id, data, images);
      state = state.copyWith(
        medications: state.medications
            .map((m) => m.id == id ? medication : m)
            .toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteMedication(String id) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _service.deleteMedication(id);
      state = state.copyWith(
        medications: state.medications.where((m) => m.id != id).toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateOrder(String orderId, Map<String, dynamic> updates) async {
    try {
      await _service.updateOrder(orderId, updates);
      state = state.copyWith(
        orders: state.orders.map((o) {
          if (o.id == orderId) {
            // Apply updates to the model if possible, or just reload
            // Simplest is to reload the order list or specific order
            return o; 
          }
          return o;
        }).toList(),
        clearError: true,
      );
      // Trigger a silent reload to get fresh data
      loadOrders(silent: true);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<Order?> loadOrderDetails(String orderId) async {
    try {
      return await _service.getOrderById(orderId);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<void> updateOrderStatus(
    String orderId,
    String status, {
    String? notes,
  }) async {
    try {
      await _service.updateOrderStatus(
        orderId,
        status,
        notes: notes,
      );
      state = state.copyWith(
        orders: state.orders.map((o) {
          if (o.id == orderId) return o.copyWith(orderStatus: status);
          return o;
        }).toList(),
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

// In Riverpod 3.x, AutoDisposeNotifierProvider is replaced by NotifierProvider
final pharmacistProvider =
    NotifierProvider<PharmacistNotifier, PharmacistState>(
      PharmacistNotifier.new,
    );

final pharmacistOrdersStreamProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final pharmacyId = ref.watch(pharmacistProvider.select((s) => s.pharmacyProfile?.id));
  
  if (pharmacyId == null) return Stream.value([]);
  
  // Note: We listen to orders, but we can't easily filter by order_items in a stream
  // A better way is to listen to changes in orders and trigger a reload, 
  // or use a more complex setup. For now, listening to all orders and 
  // relying on the manual load for the detailed filtering is a fallback, 
  // but let's try to filter by metadata if available, or just broad listen.
  return Supabase.instance.client
      .from('orders')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false);
});
