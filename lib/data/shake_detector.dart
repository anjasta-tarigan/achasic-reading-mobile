import 'dart:async';
import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

class ShakeDetector {
  ShakeDetector({
    required this.onShake,
    this.shakeThreshold = 15.0,
    this.cooldownMs = 1500,
  });

  final VoidShakeCallback onShake;
  final double shakeThreshold;
  final int cooldownMs;

  StreamSubscription<AccelerometerEvent>? _sub;
  DateTime _lastShake = DateTime(2000);

  void start() {
    _sub = accelerometerEventStream(
      samplingPeriod: const Duration(milliseconds: 100),
    ).listen(_onAccelerometer);
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
  }

  void _onAccelerometer(AccelerometerEvent event) {
    final magnitude = sqrt(
      event.x * event.x + event.y * event.y + event.z * event.z,
    );

    // Subtract gravity (~9.8) to get net force
    final netForce = (magnitude - 9.8).abs();

    if (netForce < shakeThreshold) {
      return;
    }

    final now = DateTime.now();
    if (now.difference(_lastShake).inMilliseconds < cooldownMs) {
      return;
    }

    _lastShake = now;
    onShake();
  }
}

typedef VoidShakeCallback = void Function();
