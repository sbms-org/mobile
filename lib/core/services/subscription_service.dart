import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servicebook/core/utils/logger.dart';

class SubscriptionService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> getActiveSubscription(String pharmacyId) async {
    try {
      AppLogger.i('getActiveSubscription: pharmacyId=$pharmacyId');

      final data = await _supabase
          .from('pharmacy_subscriptions')
          .select('*')
          .eq('pharmacy_id', pharmacyId)
          .eq('status', 'active')
          .or(
            'subscription_end_date.is.null,subscription_end_date.gt.' +
                DateTime.now().toIso8601String(),
          )
          .maybeSingle();

      AppLogger.i('getActiveSubscription: found=${data != null}');
      return data;
    } catch (e, st) {
      AppLogger.e('getActiveSubscription error: $e', e, st);
      return null;
    }
  }

  Future<Map<String, dynamic>?> getCurrentSubscription(
    String pharmacyId,
  ) async {
    try {
      final data = await _supabase
          .from('pharmacy_subscriptions')
          .select('*')
          .eq('pharmacy_id', pharmacyId)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      return data;
    } catch (e, st) {
      AppLogger.e('getCurrentSubscription error: $e', e, st);
      return null;
    }
  }

  Future<Map<String, dynamic>> createSubscription({
    required String pharmacyId,
    required String subscriptionType,
    required double amount,
    required String txRef,
    bool autoRenew = false,
  }) async {
    try {
      AppLogger.i(
        'createSubscription: pharmacyId=$pharmacyId, type=$subscriptionType',
      );

      final Map<String, dynamic> data = {
        'pharmacy_id': pharmacyId,
        'subscription_type': subscriptionType,
        'amount': amount,
        'tx_ref': txRef,
        'auto_renew': autoRenew,
        'status': 'pending_payment',
      };

      final result = await _supabase
          .from('pharmacy_subscriptions')
          .insert(data)
          .select()
          .single();

      AppLogger.i('createSubscription success: id=${result['id']}');
      return result;
    } catch (e, st) {
      AppLogger.e('createSubscription error: $e', e, st);
      throw Exception('Failed to create subscription: $e');
    }
  }

  Future<Map<String, dynamic>?> getSubscriptionByTxRef(String txRef) async {
    try {
      final data = await _supabase
          .from('pharmacy_subscriptions')
          .select('*')
          .eq('tx_ref', txRef)
          .maybeSingle();
      return data;
    } catch (e, st) {
      AppLogger.e('getSubscriptionByTxRef error: $e', e, st);
      return null;
    }
  }

  Future<Map<String, dynamic>> activateSubscription(
    String id,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      AppLogger.i('activateSubscription: id=$id');

      final data = await _supabase
          .from('pharmacy_subscriptions')
          .update({
            'status': 'active',
            'subscription_start_date': startDate.toIso8601String(),
            'subscription_end_date': endDate.toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();

      AppLogger.i('activateSubscription success');
      return data;
    } catch (e, st) {
      AppLogger.e('activateSubscription error: $e', e, st);
      throw Exception('Failed to activate subscription: $e');
    }
  }

  Future<Map<String, dynamic>?> createTrialSubscription(
    String pharmacyId,
  ) async {
    try {
      AppLogger.i('createTrialSubscription: pharmacyId=$pharmacyId');

      final trialDays = 14;
      final startDate = DateTime.now();
      final endDate = startDate.add(Duration(days: trialDays));

      final data = {
        'pharmacy_id': pharmacyId,
        'subscription_type': 'monthly',
        'status': 'active',
        'amount': 0,
        'subscription_start_date': startDate.toIso8601String(),
        'subscription_end_date': endDate.toIso8601String(),
        'is_trial': true,
        'trial_start_date': startDate.toIso8601String(),
        'trial_end_date': endDate.toIso8601String(),
      };

      final result = await _supabase
          .from('pharmacy_subscriptions')
          .insert(data)
          .select()
          .single();

      AppLogger.i('createTrialSubscription success: id=${result['id']}');

      await _supabase
          .from('sellers')
          .update({'trial_used': true})
          .eq('id', pharmacyId);

      return result;
    } catch (e, st) {
      AppLogger.e('createTrialSubscription error: $e', e, st);
      return null;
    }
  }

  Future<bool> isPharmacySubscribed(String pharmacyId) async {
    final subscription = await getActiveSubscription(pharmacyId);
    return subscription != null;
  }

  Future<List<Map<String, dynamic>>> getSubscriptionHistory(
    String pharmacyId,
  ) async {
    try {
      final data = await _supabase
          .from('pharmacy_subscriptions')
          .select('*')
          .eq('pharmacy_id', pharmacyId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e, st) {
      AppLogger.e('getSubscriptionHistory error: $e', e, st);
      return [];
    }
  }

  Future<Map<String, dynamic>> cancelSubscription(String id) async {
    try {
      final data = await _supabase
          .from('pharmacy_subscriptions')
          .update({'status': 'cancelled'})
          .eq('id', id)
          .select()
          .single();
      return data;
    } catch (e, st) {
      AppLogger.e('cancelSubscription error: $e', e, st);
      throw Exception('Failed to cancel subscription: $e');
    }
  }

  Future<Map<String, dynamic>> updateAutoRenew(
    String id,
    bool autoRenew,
  ) async {
    try {
      final data = await _supabase
          .from('pharmacy_subscriptions')
          .update({'auto_renew': autoRenew})
          .eq('id', id)
          .select()
          .single();
      return data;
    } catch (e, st) {
      AppLogger.e('updateAutoRenew error: $e', e, st);
      throw Exception('Failed to update auto-renew: $e');
    }
  }

  Map<String, dynamic> getPricingPlans() {
    return {
      'plans': [
        {
          'type': 'monthly',
          'label': 'Monthly Plan',
          'price': 500,
          'currency': 'ETB',
          'duration': '30 days',
          'features': [
            'Full platform access',
            'Unlimited products',
            'Featured products: 5/month',
            'Priority support',
          ],
        },
        {
          'type': 'quarterly',
          'label': 'Quarterly Plan',
          'price': 1350,
          'currency': 'ETB',
          'duration': '90 days',
          'features': [
            'Full platform access',
            'Unlimited products',
            'Featured products: 7/month',
            'Priority support',
            'Advanced analytics',
          ],
        },
        {
          'type': 'yearly',
          'label': 'Yearly Plan',
          'price': 5000,
          'currency': 'ETB',
          'duration': '365 days',
          'features': [
            'Full platform access',
            'Unlimited products',
            'Featured products: 10/month',
            'Dedicated account manager',
            'Advanced analytics',
            '2 months FREE',
          ],
        },
      ],
    };
  }

  DateTime calculateEndDate(String type) {
    final now = DateTime.now();
    if (type == 'yearly') {
      return DateTime(now.year, now.month + 12, now.day);
    } else if (type == 'quarterly') {
      return DateTime(now.year, now.month + 3, now.day);
    }
    return DateTime(now.year, now.month + 1, now.day);
  }
}
