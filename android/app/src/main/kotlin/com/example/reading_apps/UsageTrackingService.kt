package com.example.reading_apps

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.net.TrafficStats
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

class UsageTrackingService : Service() {

    companion object {
        const val CHANNEL_ID = "baca_komik_usage"
        const val NOTIFICATION_ID = 1001

        var startRxBytes: Long = 0L
        var startTxBytes: Long = 0L
        var startTimeMs: Long = 0L
        var isTracking: Boolean = false
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
    }

    override fun onStartCommand(
        intent: Intent?,
        flags: Int,
        startId: Int
    ): Int {
        startRxBytes = TrafficStats.getUidRxBytes(
            applicationInfo.uid
        )
        startTxBytes = TrafficStats.getUidTxBytes(
            applicationInfo.uid
        )
        startTimeMs = System.currentTimeMillis()
        isTracking = true

        val notification = buildNotification(
            "Baca Komik aktif",
            "Memantau penggunaan data..."
        )
        startForeground(NOTIFICATION_ID, notification)

        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        isTracking = false
        super.onDestroy()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Usage Tracking",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Tracks data usage"
                setShowBadge(false)
            }
            val manager = getSystemService(
                NotificationManager::class.java
            )
            manager.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(
        title: String,
        text: String
    ): Notification {
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(title)
            .setContentText(text)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setOngoing(true)
            .setSilent(true)
            .setPriority(
                NotificationCompat.PRIORITY_LOW
            )
            .build()
    }

    fun getCurrentUsage(): Map<String, Long> {
        val uid = applicationInfo.uid
        val currentRx = TrafficStats.getUidRxBytes(uid)
        val currentTx = TrafficStats.getUidTxBytes(uid)
        val elapsed =
            System.currentTimeMillis() - startTimeMs

        return mapOf(
            "bytesReceived" to
                (currentRx - startRxBytes),
            "bytesTransmitted" to
                (currentTx - startTxBytes),
            "sessionDurationSec" to
                (elapsed / 1000)
        )
    }
}
