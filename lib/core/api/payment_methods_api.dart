import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/payment_method_model.dart';
import '../utils/logger.dart';

final paymentMethodsApiProvider = Provider<PaymentMethodsApi>(
  (ref) => PaymentMethodsApi(Supabase.instance.client),
);

class PaymentMethodsApi {
  final SupabaseClient _supabase;

  PaymentMethodsApi(this._supabase);

  Future<List<PaymentMethod>> getPaymentMethods(String userId) async {
    try {
      final data = await _supabase
          .from('payment_methods')
          .select()
          .eq('user_id', userId)
          .eq('is_active', true)
          .order('is_default', ascending: false)
          .order('created_at', ascending: false);

      return (data as List).map((json) => PaymentMethod.fromJson(json)).toList();
    } catch (e) {
      AppLogger.e('Error fetching payment methods: $e');
      rethrow;
    }
  }

  Future<PaymentMethod> addPaymentMethod(PaymentMethod method) async {
    try {
      final json = method.toJson();
      json.remove('id');
      json.remove('created_at');
      json.remove('updated_at');

      final response = await _supabase
          .from('payment_methods')
          .insert(json)
          .select()
          .single();

      return PaymentMethod.fromJson(response);
    } catch (e) {
      AppLogger.e('Error adding payment method: $e');
      rethrow;
    }
  }

  Future<void> updatePaymentMethod(String id, Map<String, dynamic> data) async {
    try {
      data['updated_at'] = DateTime.now().toIso8601String();
      await _supabase.from('payment_methods').update(data).eq('id', id);
    } catch (e) {
      AppLogger.e('Error updating payment method: $e');
      rethrow;
    }
  }

  Future<void> deletePaymentMethod(String id) async {
    try {
      await _supabase.from('payment_methods').delete().eq('id', id);
    } catch (e) {
      AppLogger.e('Error deleting payment method: $e');
      rethrow;
    }
  }

  Future<void> setDefault(String id, String userId) async {
    try {
      await _supabase
          .from('payment_methods')
          .update({'is_default': false})
          .eq('user_id', userId);

      await _supabase
          .from('payment_methods')
          .update({'is_default': true})
          .eq('id', id);
    } catch (e) {
      AppLogger.e('Error setting default payment method: $e');
      rethrow;
    }
  }
}
