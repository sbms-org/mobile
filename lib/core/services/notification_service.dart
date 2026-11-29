import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/logger.dart';

class NotificationService {
  final SupabaseClient _supabase;

  NotificationService(this._supabase);

  Future<Map<String, dynamic>> createNotification({
    required String userId,
    required String type,
    String? title,
    String? message,
    String? relatedId,
    String? relatedType,
    Map<String, dynamic>? data,
  }) async {
    try {
      AppLogger.i('NotificationService.createNotification: type=$type, userId=$userId');
      final response = await _supabase.from('notifications').insert({
        'user_id': userId,
        'type': type,
        'title': title,
        'message': message,
        'related_id': relatedId,
        'related_type': relatedType,
        'data': data,
      }).select().single();
      return response;
    } catch (e, st) {
      AppLogger.e('NotificationService.createNotification failed: $e', e, st);
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> createBulkNotifications({
    required List<String> userIds,
    required String type,
    String? title,
    String? message,
    String? relatedId,
    String? relatedType,
    Map<String, dynamic>? data,
  }) async {
    try {
      AppLogger.i('NotificationService.createBulkNotifications: ${userIds.length} users, type=$type');
      if (userIds.isEmpty) return [];
      final notifications = userIds.map((uid) => {
        'user_id': uid,
        'type': type,
        'title': title,
        'message': message,
        'related_id': relatedId,
        'related_type': relatedType,
        'data': data,
      }).toList();
      final response = await _supabase.from('notifications').insert(notifications).select();
      return List<Map<String, dynamic>>.from(response);
    } catch (e, st) {
      AppLogger.e('NotificationService.createBulkNotifications failed: $e', e, st);
      rethrow;
    }
  }

  Future<void> notifySellers({
    required String orderId,
    required List<String> sellerIds,
  }) async {
    try {
      AppLogger.i('NotificationService.notifySellers: order=$orderId, ${sellerIds.length} sellers');
      if (sellerIds.isEmpty) return;
      for (final sellerId in sellerIds) {
        final sellerData = await _supabase
            .from('sellers')
            .select('user_id, store_name')
            .eq('id', sellerId)
            .single();
        if (sellerData != null) {
          await _supabase.from('notifications').insert({
            'user_id': sellerData['user_id'],
            'type': 'order',
            'title': 'New Order Received',
            'message': 'A new order has been placed for your store.',
            'related_id': orderId,
            'related_type': 'order',
          });
        }
      }
    } catch (e, st) {
      AppLogger.e('NotificationService.notifySellers failed: $e', e, st);
    }
  }

  Future<void> notifyPaymentReceiptUploaded({
    required String sellerUserId,
    required String orderId,
    required String orderNumber,
    required String customerName,
    required double amount,
  }) async {
    try {
      AppLogger.i('NotificationService.notifyPaymentReceiptUploaded: order=$orderId');
      await _supabase.from('notifications').insert({
        'user_id': sellerUserId,
        'type': 'payment',
        'title': 'New Payment Receipt',
        'message': '$customerName uploaded a receipt of ETB ${amount.toStringAsFixed(2)} for order #$orderNumber.',
        'related_id': orderId,
        'related_type': 'order',
        'data': {'action': 'review_payment'},
      });
    } catch (e, st) {
      AppLogger.e('NotificationService.notifyPaymentReceiptUploaded failed: $e', e, st);
    }
  }

  Future<void> notifyPaymentVerified({
    required String customerUserId,
    required String orderId,
    required String orderNumber,
    required double amount,
  }) async {
    try {
      AppLogger.i('NotificationService.notifyPaymentVerified: order=$orderId');
      await _supabase.from('notifications').insert({
        'user_id': customerUserId,
        'type': 'payment',
        'title': 'Payment Verified',
        'message': 'Your payment of ETB ${amount.toStringAsFixed(2)} for order #$orderNumber has been verified.',
        'related_id': orderId,
        'related_type': 'order',
        'data': {'action': 'payment_verified'},
      });
    } catch (e, st) {
      AppLogger.e('NotificationService.notifyPaymentVerified failed: $e', e, st);
    }
  }

  Future<void> notifyPaymentRejected({
    required String customerUserId,
    required String orderId,
    required String orderNumber,
    required double amount,
    required String reason,
  }) async {
    try {
      AppLogger.i('NotificationService.notifyPaymentRejected: order=$orderId');
      await _supabase.from('notifications').insert({
        'user_id': customerUserId,
        'type': 'payment',
        'title': 'Payment Rejected',
        'message': 'Your payment of ETB ${amount.toStringAsFixed(2)} for order #$orderNumber was rejected. Reason: $reason',
        'related_id': orderId,
        'related_type': 'order',
        'data': {'action': 'payment_rejected', 'reason': reason},
      });
    } catch (e, st) {
      AppLogger.e('NotificationService.notifyPaymentRejected failed: $e', e, st);
    }
  }

  Future<void> notifyAdmins({
    required String title,
    String? message,
    String? type,
    String? relatedId,
    String? relatedType,
  }) async {
    try {
      final adminData = await _supabase
          .from('profiles')
          .select('id')
          .eq('role', 'admin');
      final userIds = adminData.map<String>((a) => a['id'] as String).toList();
      if (userIds.isEmpty) return;
      await createBulkNotifications(
        userIds: userIds,
        type: type ?? 'system',
        title: title,
        message: message,
        relatedId: relatedId,
        relatedType: relatedType,
      );
    } catch (e, st) {
      AppLogger.e('NotificationService.notifyAdmins failed: $e', e, st);
    }
  }
}
