import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Lightweight notification wrapper. Unsupported desktop platforms are skipped
/// so notifications never interfere with the typing test itself.
class LocalNotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || defaultTargetPlatform == TargetPlatform.windows) {
      return;
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
      macOS: DarwinInitializationSettings(),
      linux: LinuxInitializationSettings(defaultActionName: 'Open'),
    );

    try {
      await _plugin.initialize(settings: settings);

      if (defaultTargetPlatform == TargetPlatform.android) {
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      }

      _initialized = true;
    } catch (_) {
      // Notifications are optional; the core app remains fully usable if the
      // host platform has not configured the native notification plugin.
    }
  }

  Future<void> showTimeUp() async {
    if (!_initialized || defaultTargetPlatform == TargetPlatform.windows) {
      return;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'typing_test_alerts',
        'Typing test alerts',
        channelDescription: 'Alerts when a typing test has finished.',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
      linux: LinuxNotificationDetails(urgency: LinuxNotificationUrgency.normal),
    );

    try {
      await _plugin.show(
        id: 1001,
        title: "Time's up!",
        body: 'Your typing test has finished. View your results.',
        notificationDetails: details,
      );
    } catch (_) {
      // A notification failure must not interrupt saving or showing results.
    }
  }
}
