import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/logger.dart';

final loyaltyApiProvider = Provider<LoyaltyApi>(
  (ref) => LoyaltyApi(Supabase.instance.client),
);

class LoyaltyApi {
  final SupabaseClient _supabase;

  LoyaltyApi(this._supabase);

  Future<Map<String, dynamic>?> getLoyaltyPoints(String userId) async {
    try {
      final data = await _supabase
          .from('loyalty_points')
          .select('*')
          .eq('user_id', userId)
          .maybeSingle();
      return data;
    } catch (e) {
      AppLogger.e('Error fetching loyalty points', e);
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getLoyaltyTransactions(
      String userId) async {
    try {
      final data = await _supabase
          .from('loyalty_transactions')
          .select('*')
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return data;
    } catch (e) {
      AppLogger.e('Error fetching loyalty transactions', e);
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> redeemPoints(
    String userId,
    int points,
    String referenceId,
  ) async {
    try {
      final data = await _supabase.rpc('redeem_loyalty_points', params: {
        'p_user_id': userId,
        'p_points': points,
        'p_reference_id': referenceId,
      });
      return data as Map<String, dynamic>;
    } catch (e) {
      AppLogger.e('Error redeeming loyalty points', e);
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
