import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final addressApiProvider = Provider<AddressApi>(
  (ref) => AddressApi(Supabase.instance.client),
);

class AddressApi {
  final SupabaseClient _supabase;

  AddressApi(this._supabase);

  /// Fetch user addresses
  Future<List<Map<String, dynamic>>> fetchAddresses() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final data = await _supabase
          .from('addresses')
          .select('*')
          .eq('user_id', user.id)
          .order('is_default', ascending: false)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Create new address
  Future<Map<String, dynamic>> createAddress(Map<String, dynamic> addressData) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      // If this is default, unset other defaults
      if (addressData['is_default'] == true) {
        await _supabase
            .from('addresses')
            .update({'is_default': false})
            .eq('user_id', user.id);
      }

      final data = await _supabase
          .from('addresses')
          .insert({
            ...addressData,
            'user_id': user.id,
          })
          .select()
          .single();
      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Update address
  Future<Map<String, dynamic>> updateAddress(int addressId, Map<String, dynamic> updates) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      if (updates['is_default'] == true) {
        await _supabase
            .from('addresses')
            .update({'is_default': false})
            .eq('user_id', user.id);
      }

      final data = await _supabase
          .from('addresses')
          .update(updates)
          .eq('id', addressId)
          .eq('user_id', user.id)
          .select()
          .single();
      return data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Delete address
  Future<void> deleteAddress(int addressId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      await _supabase
          .from('addresses')
          .delete()
          .eq('id', addressId)
          .eq('user_id', user.id);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Set address as default
  Future<void> setDefaultAddress(int addressId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw 'Not authenticated';

      await _supabase
          .from('addresses')
          .update({'is_default': false})
          .eq('user_id', user.id);

      await _supabase
          .from('addresses')
          .update({'is_default': true})
          .eq('id', addressId)
          .eq('user_id', user.id);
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
