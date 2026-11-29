import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/address_model.dart';
import '../utils/logger.dart';
import 'auth_provider.dart';

final addressesProvider = AsyncNotifierProvider<AddressNotifier, List<Address>>(
  AddressNotifier.new,
);

class AddressNotifier extends AsyncNotifier<List<Address>> {
  final _supabase = Supabase.instance.client;

  @override
  Future<List<Address>> build() async {
    final user = ref.watch(currentUserProvider);
    if (user == null) return [];

    try {
      final response = await _supabase
          .from('addresses')
          .select('*')
          .eq('user_id', user.id)
          .order('is_default', ascending: false);

      return (response as List).map((json) => Address.fromJson(json)).toList();
    } catch (e) {
      AppLogger.e('Error fetching addresses: $e');
      return [];
    }
  }

  Future<void> addAddress(Address address) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      AppLogger.e('Cannot add address: User not logged in');
      return;
    }

    try {
      final addressData = address.toJson();
      addressData.remove('id'); // Let DB handle UUID
      addressData['user_id'] = user.id; // Correctly inject current user ID
      
      // Remove timestamps to let database handle defaults (CURRENT_TIMESTAMP)
      // This fixes the 'null value in column "updated_at"' error
      addressData.remove('created_at');
      addressData.remove('updated_at');

      final response = await _supabase
          .from('addresses')
          .insert(addressData)
          .select()
          .single();
      
      final newAddress = Address.fromJson(response);
      state = AsyncData([...(state.value ?? []), newAddress]);
      AppLogger.i('Address added successfully for user: ${user.id}');
    } catch (e) {
      AppLogger.e('Error adding address: $e');
      rethrow; // Rethrow so the UI can handle/show the error
    }
  }

  Future<void> setDefaultAddress(String addressId) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    try {
      // Set all other addresses to non-default
      await _supabase
          .from('addresses')
          .update({'is_default': false})
          .eq('user_id', user.id);

      // Set current address to default
      await _supabase
          .from('addresses')
          .update({'is_default': true})
          .eq('id', addressId);

      ref.invalidateSelf();
    } catch (e) {
      AppLogger.e('Error setting default address: $e');
    }
  }

  Future<void> updateAddress(Address address) async {
    try {
      final addressData = address.toJson();
      // Remove fields that shouldn't be updated manually or are handled by DB
      addressData.remove('id');
      addressData.remove('user_id');
      addressData.remove('created_at');
      addressData['updated_at'] = DateTime.now().toIso8601String();

      await _supabase
          .from('addresses')
          .update(addressData)
          .eq('id', address.id);

      // If this address is set as default, we need to handle other addresses
      if (address.isDefault) {
        await _supabase
            .from('addresses')
            .update({'is_default': false})
            .eq('user_id', address.userId)
            .neq('id', address.id);
      }

      ref.invalidateSelf();
      AppLogger.i('Address updated successfully: ${address.id}');
    } catch (e) {
      AppLogger.e('Error updating address: $e');
      rethrow;
    }
  }

  Future<void> deleteAddress(String addressId) async {
    try {
      await _supabase.from('addresses').delete().eq('id', addressId);
      state = AsyncData((state.value ?? []).where((a) => a.id != addressId).toList());
    } catch (e) {
      AppLogger.e('Error deleting address: $e');
    }
  }
}

final selectedAddressProvider = NotifierProvider<SelectedAddressNotifier, Address?>(
  SelectedAddressNotifier.new,
);

class SelectedAddressNotifier extends Notifier<Address?> {
  @override
  Address? build() {
    final addresses = ref.watch(addressesProvider).value ?? [];
    if (addresses.isEmpty) return null;
    return addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first);
  }

  void select(Address? address) {
    state = address;
  }
}
