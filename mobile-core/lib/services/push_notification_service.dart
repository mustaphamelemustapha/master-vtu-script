import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../screens/notification_center_screen.dart';
import '../screens/promo_screen.dart';
import '../state/session.dart';
import '../widgets/interactive_notification_banner.dart';

import 'package:flutter/foundation.dart';

class PushNotificationService {
  static const _pushNotificationsKey = 'axis_profile_push_notifications_v1';
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static bool _listenersAttached = false;

  static Future<void> initialize(SessionController? session) async {
    // Web is handled via FCM Web or skipped; dart:io Platform crashes on web
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      debugPrint("[PushNotification] Disabled for unsupported platforms.");
      return;
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      
      final messaging = FirebaseMessaging.instance;
      
      // Request permissions (critical for Android 13+ and iOS)
      try {
        final settings = await messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );
        debugPrint("[PushNotification] Permission status: ${settings.authorizationStatus}");
      } catch (permErr) {
        debugPrint("[PushNotification] Could not request permission: $permErr");
      }

      // On iOS, wait for APNs token to be registered before requesting FCM token
      if (Platform.isIOS) {
        String? apnsToken = await messaging.getAPNSToken();
        int attempts = 0;
        while (apnsToken == null && attempts < 10) {
          await Future.delayed(const Duration(milliseconds: 500));
          apnsToken = await messaging.getAPNSToken();
          attempts++;
        }
        debugPrint("[PushNotification] iOS APNs token status: ${apnsToken != null ? 'Retrieved' : 'Not available after 5s'}");
      }

      // Always subscribe device to brand topic (e.g. meledata_users, mzdata_users, kullomadata_users)
      // This ensures broadcast announcements from admin reach the phone regardless of login state
      try {
        await messaging.unsubscribeFromTopic('all_users');
        await messaging.subscribeToTopic(AppConfig.topicName);
        debugPrint("[PushNotification] Subscribed to broadcast topic: ${AppConfig.topicName}");
      } catch (topicExc) {
        debugPrint("[PushNotification] Failed to manage topic subscriptions: $topicExc");
      }

      final prefs = await SharedPreferences.getInstance();
      final isEnabled = prefs.getBool(_pushNotificationsKey) ?? true;

      // Get the token
      final fcmToken = await messaging.getToken();
      debugPrint("[PushNotification] Device FCM Token: ${fcmToken != null ? 'Retrieved (${fcmToken.substring(0, 10)}...)' : 'null'}");

      // Sync with backend if user is authenticated
      if (session != null && session.isAuthenticated && session.token != null) {
        if (isEnabled && fcmToken != null) {
          await syncTokenWithBackend(fcmToken, session.token!);
        } else if (!isEnabled) {
          debugPrint("[PushNotification] Notification option is disabled in settings. Wiping token from backend.");
          await syncTokenWithBackend("", session.token!);
        }
      }

      // Attach message listeners only once per app session
      if (!_listenersAttached) {
        _listenersAttached = true;

        // Listen for token refreshes
        messaging.onTokenRefresh.listen((newToken) async {
          debugPrint("[PushNotification] FCM token refreshed.");
          final currentPrefs = await SharedPreferences.getInstance();
          final currentEnabled = currentPrefs.getBool(_pushNotificationsKey) ?? true;
          if (session != null && session.isAuthenticated && session.token != null && currentEnabled) {
            syncTokenWithBackend(newToken, session.token!);
          }
        });

        // Handle foreground messages
        FirebaseMessaging.onMessage.listen((RemoteMessage message) {
          debugPrint('Got a message whilst in the foreground!');
          debugPrint('Message data: ${message.data}');
          
          // Always refresh balance when a foreground push is received (wallet funding, tx success, etc)
          if (session != null && session.isAuthenticated) {
            session.refreshBalance();
          }

          if (message.notification != null) {
            debugPrint('Message also contained a notification: ${message.notification}');
            final context = navigatorKey.currentContext;
            if (context != null && context.mounted) {
              final title = message.notification?.title ?? AppConfig.appName;
              final body = message.notification?.body ?? '';
              final soundType = message.data['sound_type'] as String?;
              final imageUrl = message.notification?.android?.imageUrl ??
                  message.notification?.apple?.imageUrl ??
                  (message.data['image_url'] as String?) ??
                  (message.data['image'] as String?);
              InteractiveNotificationBanner.show(
                context,
                title: title,
                message: body,
                soundType: soundType,
                imageUrl: imageUrl,
                overlayState: navigatorKey.currentState?.overlay,
              );
            }
          }
        });

        // Handle notification click when app was in background
        FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
          debugPrint('App opened via notification click: ${message.data}');
          if (session != null && session.isAuthenticated) {
            session.refreshBalance();
          }
          _handleNotificationNavigation(message.data);
        });

        // Handle initial notification if app was terminated
        FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
          if (message != null) {
            debugPrint('App launched from terminated state via notification: ${message.data}');
            if (session != null && session.isAuthenticated) {
              session.refreshBalance();
            }
            Future.delayed(const Duration(milliseconds: 600), () {
              _handleNotificationNavigation(message.data);
            });
          }
        });
      }
    } catch (e) {
      debugPrint("Failed to initialize Firebase Messaging: $e");
    }
  }

  static void _handleNotificationNavigation(Map<String, dynamic> data) {
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    if (type == 'promo') {
      nav.push(MaterialPageRoute(builder: (_) => const PromoScreen()));
      return;
    }
    if (type == 'announcement' || type == 'broadcast' || type == 'notification') {
      nav.push(
        MaterialPageRoute(builder: (_) => const NotificationCenterScreen()),
      );
    }
  }

  static Future<void> syncTokenWithBackend(String fcmToken, String authToken) async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}/auth/fcm-token');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
          'X-App-Brand': AppConfig.prefixName,
        },
        body: jsonEncode({'fcm_token': fcmToken}),
      );

      if (response.statusCode == 200) {
        debugPrint("Successfully synced FCM token with backend.");
      } else {
        debugPrint("Failed to sync FCM token. Status: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error syncing FCM token: $e");
    }
  }
}
