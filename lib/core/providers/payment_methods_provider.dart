import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/payment_methods_api.dart';
import '../models/payment_method_model.dart';
import '../utils/logger.dart';
import 'auth_provider.dart';

final paymentMethodsProvider =
    AsyncNotifierProvider<PaymentMethodsNotifier, List<PaymentMethod>>(
  PaymentMethodsNotifier.new,
);

class PaymentMethodsNotifier extends AsyncNotifier<List<PaymentMethod>> {
  @override
  Future<List<PaymentMethod>> build() async {
    final user = ref.watch(currentUserProvider);
    if (user == null) return [];

    try {
      final api = ref.read(paymentMethodsApiProvider);
      return await api.getPaymentMethods(user.id);
    } catch (e) {
      AppLogger.e('Error fetching payment methods: $e');
      return [];
    }
  }

  Future<void> addPaymentMethod(PaymentMethod method) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    try {
      final api = ref.read(paymentMethodsApiProvider);
      final created = await api.addPaymentMethod(method);

      state = AsyncData([...(state.value ?? []), created]);
      AppLogger.i('Payment method added successfully');
    } catch (e) {
      AppLogger.e('Error adding payment method: $e');
      rethrow;
    }
  }

  Future<void> updatePaymentMethod(
      String id, Map<String, dynamic> data) async {
    try {
      final api = ref.read(paymentMethodsApiProvider);
      await api.updatePaymentMethod(id, data);

      final methods = (state.value ?? []).map((m) {
        if (m.id == id) {
          return m.copyWith(
            isDefault: data['is_default'] as bool? ?? m.isDefault,
            isActive: data['is_active'] as bool? ?? m.isActive,
            phoneNumber: data['phone_number'] as String? ?? m.phoneNumber,
            accountHolderName:
                data['account_holder_name'] as String? ?? m.accountHolderName,
          );
        }
        return m;
      }).toList();

      state = AsyncData(methods);
    } catch (e) {
      AppLogger.e('Error updating payment method: $e');
    }
  }

  Future<void> deletePaymentMethod(String id) async {
    try {
      final api = ref.read(paymentMethodsApiProvider);
      await api.deletePaymentMethod(id);

      state = AsyncData(
          (state.value ?? []).where((m) => m.id != id).toList());
      AppLogger.i('Payment method deleted');
    } catch (e) {
      AppLogger.e('Error deleting payment method: $e');
    }
  }

  Future<void> setDefault(String id) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    try {
      final api = ref.read(paymentMethodsApiProvider);
      await api.setDefault(id, user.id);

      final methods = (state.value ?? []).map((m) {
        return m.copyWith(isDefault: m.id == id);
      }).toList();

      state = AsyncData(methods);
    } catch (e) {
      AppLogger.e('Error setting default payment method: $e');
    }
  }
}
