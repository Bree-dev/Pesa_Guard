import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationManager {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  /// Configures the notification engines and hooks into the Android channels cleanly
  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _plugin.initialize(settings: initializationSettings);

    // Request permissions securely for modern Android versions using clean platform queries
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission(); //  Changed to standard method name to clear errors
  }

  /// Fires an instant overspending banner onto the Android lock screen layout
  static Future<void> showOverspendingAlert({required double spent, required double limit}) async {
    double excess = spent - limit;

    // Use standard HTML string bold tags <b> instead of markdown ** inside BigTextStyle
    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'pesaguard_budget_alerts',
      'Pesa Guard Budget Alerts',
      channelDescription: 'Triggers instant warnings when daily spend limits are broken',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(
        'Your latest transaction puts you KSh ${excess.toInt()} over your daily KSh ${limit.toInt()} spending limit. We suggest pausing further transfers today.',
        htmlFormatContent: true,
        summaryText: 'Budget Threshold Exceeded',
      ),
    );

    NotificationDetails generalDetails = NotificationDetails(android: androidDetails);

    await _plugin.show(
      id: 0,
      title: '⚠️ OVERSPENDING ALERT!', // : Repaired text formatting characters here
      body: 'You have exceeded your daily limit by KSh ${excess.toInt()}',
      notificationDetails: generalDetails,
    );
  }
}
