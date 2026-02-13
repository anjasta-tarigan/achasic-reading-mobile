abstract class UsageTrackingRepository {
  Future<void> startTracking();
  Future<void> stopTracking();
  Future<Map<String, int>> getUsageData();
}
