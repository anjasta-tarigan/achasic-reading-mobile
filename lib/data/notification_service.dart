import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:reading_apps/core/constants.dart';
import 'package:reading_apps/domain/notification_repository.dart';

class NotificationService implements NotificationRepository {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  FlutterLocalNotificationsPlugin get plugin => _plugin;

  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  @override
  Future<void> showUsageNotification({
    required String title,
    required String body,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    const androidDetails = AndroidNotificationDetails(
      kNotificationChannelId,
      kNotificationChannelName,
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
      showWhen: false,
      silent: true,
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(kNotificationId, title, body, details);
  }

  @override
  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
  }
}
