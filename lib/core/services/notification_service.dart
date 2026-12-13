import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../api/sbms_api.dart';
import '../utils/logger.dart';
import 'app_info.dart';

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  // The OS renders the notification payload while the app is terminated.
  debugPrint('Background push: ${message.messageId}');
}

/// Push registration and foreground notification display.
///
/// Push is best-effort: a device without Google Play services or a denied
/// permission still uses the in-app notification list from the API.
class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  static bool _initialised = false;

  static Future<void> initialise() async {
    if (_initialised) {
      // A different account may have signed in on this device since the last
      // call; re-register the existing token so `/devices` is re-bound.
      await _registerCurrentToken();
      return;
    }
    _initialised = true;
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      if (!kIsWeb) {
        const android = AndroidInitializationSettings('@mipmap/ic_launcher');
        const ios = DarwinInitializationSettings();
        await _local.initialize(
          const InitializationSettings(android: android, iOS: ios),
        );
        // Must exist before the API targets it: background FCM messages fall
        // back to the default channel when `sbms_updates` is missing.
        if (defaultTargetPlatform == TargetPlatform.android) {
          await _local
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.createNotificationChannel(
                const AndroidNotificationChannel(
                  'sbms_updates',
                  'ServiceBook updates',
                  description: 'Bookings, check-ins and support replies',
                  importance: Importance.high,
                ),
              );
        }
      }

      FirebaseMessaging.onMessage.listen(_showForeground);
      FirebaseMessaging.instance.onTokenRefresh.listen(_registerToken);
      await _registerCurrentToken();
    } catch (error) {
      AppLogger.w('Push notifications unavailable: $error');
    }
  }

  static Future<void> _registerCurrentToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _registerToken(token);
    } catch (error) {
      AppLogger.w('Push token unavailable: $error');
    }
  }

  static Future<void> _registerToken(String token) async {
    try {
      final platform = kIsWeb
          ? 'web'
          : defaultTargetPlatform == TargetPlatform.iOS
          ? 'ios'
          : 'android';
      await SbmsApi.registerDevice(
        pushToken: token,
        platform: platform,
        appVersion: AppInfo.version.isEmpty ? null : AppInfo.version,
      );
    } catch (error) {
      AppLogger.w('Device registration failed: $error');
    }
  }

  static Future<void> _showForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null || kIsWeb) return;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'sbms_updates',
        'ServiceBook updates',
        channelDescription: 'Bookings, check-ins and support replies',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _local.show(
      notification.hashCode,
      notification.title,
      notification.body,
      details,
    );
  }
}
