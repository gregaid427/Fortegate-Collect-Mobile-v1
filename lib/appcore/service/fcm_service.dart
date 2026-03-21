// lib/appcore/service/fcm_service.dart
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../api/api_service.dart';
import '../helpers/storage_helper.dart';

class FCMService {
  FCMService._();
  static final FCMService instance = FCMService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  String? _fcmToken;

  String? get fcmToken => _fcmToken;

  // ═══════════════════════════════════════════════════════════
  // PUBLIC ENTRY POINTS
  // ═══════════════════════════════════════════════════════════

  /// Initialize FCM with timeout
  Future<void> init() async {
    if (_initialized) return;

    try {
      await _initWithTimeout();
      _initialized = true;
    } catch (e) {
      debugPrint('⚠️ FCM init error: $e');
      _initialized = true; // Mark as initialized to prevent retry
    }
  }

  Future<void> _initWithTimeout() async {
    await Future.wait([
      _requestPermission(),
      _initLocalNotifications(),
    ]).timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        debugPrint('⚠️ FCM init timeout');
        return [];
      },
    );

    await _getToken().timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        debugPrint('⚠️ FCM token timeout');
      },
    );

    _bindMessageListeners();
  }

  /// Initialize FCM without user (guest mode)
  Future<void> initWithoutUser() async {
    if (_initialized) return;

    try {
      await _initWithTimeout();
      _initialized = true;
      debugPrint('📱 FCM initialized (guest mode)');
    } catch (e) {
      debugPrint('⚠️ FCM init failed (guest): $e');
      _initialized = true;
    }
  }

  /// Initialize FCM with user (authenticated)
  Future<void> initWithUser({
    required String userId,
    String? apiToken,
  }) async {
        print('apiToken is __________________________');

    print(apiToken);
    if (_initialized) return;

    try {
      await _initWithTimeout();
      await _syncTokenWithBackend(userId, apiToken);
      _bindTokenRefresh(userId);
      _initialized = true;
      debugPrint('📱 FCM initialized (user mode)');
    } catch (e) {
      debugPrint('⚠️ FCM init failed (user): $e');
      _initialized = true;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // PERMISSIONS & INITIALIZATION
  // ═══════════════════════════════════════════════════════════

  Future<void> _requestPermission() async {
    try {
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      debugPrint('⚠️ FCM permission request failed: $e');
    }
  }

  Future<void> _initLocalNotifications() async {
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings();

      await _localNotifications.initialize(
        const InitializationSettings(android: android, iOS: ios),
        onDidReceiveNotificationResponse: (details) {
          if (details.payload != null) {
            _handleNotificationTap(jsonDecode(details.payload!));
          }
        },
      );
    } catch (e) {
      debugPrint('⚠️ Local notifications init failed: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // TOKEN HANDLING
  // ═══════════════════════════════════════════════════════════

  Future<void> _getToken() async {
    try {
      _fcmToken = await _messaging.getToken().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          debugPrint('⚠️ FCM token timeout');
          return null;
        },
      );

      if (_fcmToken != null) {
        await StorageHelper.setFCMToken(_fcmToken!);
        debugPrint('📱 FCM Token: ${_fcmToken!.substring(0, 20)}...');
      } else {
        debugPrint('⚠️ FCM token is null');
      }
    } catch (e) {
      debugPrint('⚠️ FCM token retrieval failed: $e');
    }
  }

  Future<void> _syncTokenWithBackend(String userId, String? apiToken) async {
    print('sync with backend called');
    try {
      final token = await _messaging.getToken();
      if (token == null) return;

      _fcmToken = token;
      await StorageHelper.setFCMToken(token);

      // Only sync if token changed
      if (apiToken != token) {
        await ApiService.instance.respondent.updateFcmToken(
          userId: userId,
          fcmToken: token,
        );
        debugPrint('✅ FCM token synced with backend');
      }
    } catch (e) {
      debugPrint('⚠️ FCM backend sync failed: $e');
    }
  }

  void _bindTokenRefresh(String userId) {
    try {
      _messaging.onTokenRefresh.listen((newToken) async {
        _fcmToken = newToken;
        await StorageHelper.setFCMToken(newToken);
        
        try {
          await ApiService.instance.respondent.updateFcmToken(
            userId: userId,
            fcmToken: newToken,
          );
          debugPrint('🔄 FCM token refreshed and synced');
        } catch (e) {
          debugPrint('⚠️ Token refresh sync failed: $e');
        }
      });
    } catch (e) {
      debugPrint('⚠️ Token refresh binding failed: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // MESSAGE LISTENERS
  // ═══════════════════════════════════════════════════════════

  void _bindMessageListeners() {
    try {
      // Foreground messages
      FirebaseMessaging.onMessage.listen(_showLocalNotification);

      // Background/terminated - app opened from notification
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationNavigation);

      // App opened from terminated state
      _messaging.getInitialMessage().then((message) {
        if (message != null) _handleNotificationNavigation(message);
      });
    } catch (e) {
      debugPrint('⚠️ FCM listeners setup failed: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // NOTIFICATIONS
  // ═══════════════════════════════════════════════════════════

  Future<void> _showLocalNotification(RemoteMessage message) async {
    try {
      final notification = message.notification;
      if (notification == null) return;

      const android = AndroidNotificationDetails(
        'default_channel',
        'Default',
        importance: Importance.max,
        priority: Priority.high,
      );
      const ios = DarwinNotificationDetails();

      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(android: android, iOS: ios),
        payload: jsonEncode(message.data),
      );
    } catch (e) {
      debugPrint('⚠️ Show notification failed: $e');
    }
  }

  void _handleNotificationNavigation(RemoteMessage message) {
    if (message.data.isEmpty) return;
    _handleNotificationTap(message.data);
  }

  void _handleNotificationTap(Map<String, dynamic> data) {
    final screen = data['screen'];
    debugPrint('🔔 Notification tapped - Screen: $screen');
    
    // Navigation will be handled by the app's navigator key
    // You can implement navigation logic here if needed
  }
}