abstract class NotificationRepository {
  Future<void> initialize();
  Future<void> showUsageNotification({
    required String title,
    required String body,
  });
  Future<void> cancelNotification(int id);
}
