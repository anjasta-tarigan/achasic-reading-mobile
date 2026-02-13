package com.example.reading_apps

import android.content.Intent
import android.net.TrafficStats
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        private const val CHANNEL =
            "com.example.reading_apps/usage"
    }

    private var trackingStartRx: Long = 0L
    private var trackingStartTx: Long = 0L
    private var trackingStartTime: Long = 0L

    override fun configureFlutterEngine(
        flutterEngine: FlutterEngine
    ) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "startTracking" -> {
                    startUsageTracking()
                    result.success(null)
                }
                "stopTracking" -> {
                    stopUsageTracking()
                    result.success(null)
                }
                "getUsageData" -> {
                    result.success(getUsageData())
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun startUsageTracking() {
        val uid = applicationInfo.uid
        trackingStartRx =
            TrafficStats.getUidRxBytes(uid)
        trackingStartTx =
            TrafficStats.getUidTxBytes(uid)
        trackingStartTime =
            System.currentTimeMillis()

        val intent = Intent(
            this,
            UsageTrackingService::class.java
        )
        if (Build.VERSION.SDK_INT >=
            Build.VERSION_CODES.O
        ) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    private fun stopUsageTracking() {
        val intent = Intent(
            this,
            UsageTrackingService::class.java
        )
        stopService(intent)
    }

    private fun getUsageData(): Map<String, Long> {
        val uid = applicationInfo.uid
        val currentRx =
            TrafficStats.getUidRxBytes(uid)
        val currentTx =
            TrafficStats.getUidTxBytes(uid)
        val elapsed =
            System.currentTimeMillis() -
                trackingStartTime

        return mapOf(
            "bytesReceived" to
                (currentRx - trackingStartRx),
            "bytesTransmitted" to
                (currentTx - trackingStartTx),
            "sessionDurationSec" to
                (elapsed / 1000)
        )
    }
}
