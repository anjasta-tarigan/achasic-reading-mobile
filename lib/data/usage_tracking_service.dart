import 'package:flutter/services.dart';
import 'package:reading_apps/core/constants.dart';
import 'package:reading_apps/domain/usage_tracking_repository.dart';

class UsageTrackingService implements UsageTrackingRepository {
  static const _channel = MethodChannel(kMethodChannel);

  @override
  Future<void> startTracking() async {
    try {
      await _channel.invokeMethod<void>('startTracking');
    } on PlatformException {
      // Graceful fallback when native side unavailable
    }
  }

  @override
  Future<void> stopTracking() async {
    try {
      await _channel.invokeMethod<void>('stopTracking');
    } on PlatformException {
      // Graceful fallback when native side unavailable
    }
  }

  @override
  Future<Map<String, int>> getUsageData() async {
    try {
      final result = await _channel.invokeMethod<Map<Object?, Object?>>(
        'getUsageData',
      );
      if (result == null) {
        return _emptyUsage();
      }
      return {
        'bytesReceived': (result['bytesReceived'] as int?) ?? 0,
        'bytesTransmitted': (result['bytesTransmitted'] as int?) ?? 0,
        'sessionDurationSec': (result['sessionDurationSec'] as int?) ?? 0,
      };
    } on PlatformException {
      return _emptyUsage();
    }
  }

  Map<String, int> _emptyUsage() {
    return {'bytesReceived': 0, 'bytesTransmitted': 0, 'sessionDurationSec': 0};
  }
}
