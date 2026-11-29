import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../api/notification_api.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';
import '../utils/logger.dart';

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(Supabase.instance.client),
);

final notificationsProvider = FutureProvider<List<AppNotification>>((ref) async {
  final api = ref.watch(notificationApiProvider);
  final data = await api.fetchNotifications();
  AppLogger.i('notificationsProvider: ${data.length} notifications');
  return data.map((e) => AppNotification.fromJson(e)).toList();
});

final unreadCountProvider = FutureProvider<int>((ref) async {
  final api = ref.watch(notificationApiProvider);
  final count = await api.getUnreadCount();
  return count;
});
