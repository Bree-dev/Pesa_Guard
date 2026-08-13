import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationManager {
  static final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  /// Configures the notification engines and hooks into Android channels cleanly
  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid);

    // Initialized cleanly with empty callback handler to support flutter_local_notifications v10-v18+
    await _plugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint("Notification tapped with payload: ${response.payload}");
      },
    );

    // Request permissions securely for modern Android versions (Android 13+)
    try {
      final androidImplementation = _plugin
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
      >();
      await androidImplementation?.requestNotificationsPermission();
    } catch (e) {
      debugPrint("Notification Permission Request Exception: $e");
    }
  }

  /// Triggers an instant overspending banner onto the Android notification drawer
  static Future<void> showOverspendingAlert({
    required double spent,
    required double limit,
  }) async {
    double excess = spent - limit;

    AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'pesaguard_budget_alerts',
      'Pesa Guard Budget Alerts',
      channelDescription:
      'Triggers instant warnings when daily spend limits are broken',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(
        'Your latest transaction puts you <b>KSh ${excess.toStringAsFixed(0)}</b> over your daily <b>KSh ${limit.toStringAsFixed(0)}</b> spending limit. We suggest pausing further transfers today.',
        htmlFormatContent: true,
        summaryText: 'Budget Threshold Exceeded',
      ),
    );

    NotificationDetails generalDetails = NotificationDetails(
      android: androidDetails,
    );

    int notificationId = DateTime.now().millisecondsSinceEpoch.remainder(100000);

    await _plugin.show(
      id: notificationId,
      title: '⚠️ OVERSPENDING ALERT!',
      body: 'You have exceeded your daily limit by KSh ${excess.toStringAsFixed(0)}',
      notificationDetails: generalDetails,
    );
  }

  /// Generic method to fire custom notifications
  static Future<void> showNotification({
    required String title,
    required String body,
    String channelId = 'pesaguard_general',
    String channelName = 'Pesa Guard General Updates',
  }) async {
    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
    );

    NotificationDetails details = NotificationDetails(android: androidDetails);
    int notificationId = DateTime.now().millisecondsSinceEpoch.remainder(100000);

    await _plugin.show(
      id: notificationId,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }
}