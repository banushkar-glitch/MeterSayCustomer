package com.example.metersay_app

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL_NAME = "com.metersay.customer/active_ride"
        private const val NOTIFICATION_CHANNEL_ID = "metersay_active_ride_channel"
        private const val NOTIFICATION_CHANNEL_NAME = "Active Ride Updates"
        private const val NOTIFICATION_ID = 41001
        private const val REQUEST_CODE_POST_NOTIFICATIONS = 41002
        private const val EXTRA_FROM_NOTIFICATION = "metersay_from_notification"
        private const val EXTRA_RIDE_ID = "metersay_active_ride_id"
    }

    private var activeRideChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        ensureNotificationChannel()

        activeRideChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME
        )

        activeRideChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "moveToBackground" -> {
                    val moved = moveTaskToBack(true)
                    result.success(moved)
                }
                "requestNotificationPermission" -> {
                    result.success(requestPostNotificationsIfNeeded())
                }
                "showOrUpdateRideNotification" -> {
                    val rideId = call.argument<Int>("rideId") ?: 0
                    val title = call.argument<String>("title") ?: "MeterSay"
                    val body = call.argument<String>("body") ?: "Your ride is active."
                    val statusLabel = call.argument<String>("statusLabel") ?: ""
                    showOrUpdateOngoingNotification(rideId, title, body, statusLabel)
                    result.success(true)
                }
                "cancelRideNotification" -> {
                    cancelOngoingNotification()
                    result.success(true)
                }
                "consumeNotificationLaunch" -> {
                    result.success(extractAndClearLaunchPayload(intent))
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val payload = extractAndClearLaunchPayload(intent)
        if (payload["fromNotification"] == true) {
            activeRideChannel?.invokeMethod("onNotificationTapped", payload)
        }
    }

    private fun extractAndClearLaunchPayload(targetIntent: Intent?): Map<String, Any?> {
        if (targetIntent == null) {
            return mapOf("fromNotification" to false, "rideId" to null)
        }
        val fromNotification = targetIntent.getBooleanExtra(EXTRA_FROM_NOTIFICATION, false)
        val rideId = if (targetIntent.hasExtra(EXTRA_RIDE_ID)) {
            targetIntent.getIntExtra(EXTRA_RIDE_ID, -1).takeIf { it > 0 }
        } else {
            null
        }
        if (fromNotification) {
            targetIntent.removeExtra(EXTRA_FROM_NOTIFICATION)
            targetIntent.removeExtra(EXTRA_RIDE_ID)
        }
        return mapOf(
            "fromNotification" to fromNotification,
            "rideId" to rideId
        )
    }

    private fun requestPostNotificationsIfNeeded(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return true
        }
        val granted = checkSelfPermission(
            Manifest.permission.POST_NOTIFICATIONS
        ) == PackageManager.PERMISSION_GRANTED
        if (!granted) {
            requestPermissions(
                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                REQUEST_CODE_POST_NOTIFICATIONS
            )
        }
        return granted
    }

    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val existing = manager.getNotificationChannel(NOTIFICATION_CHANNEL_ID)
            if (existing == null) {
                val channel = NotificationChannel(
                    NOTIFICATION_CHANNEL_ID,
                    NOTIFICATION_CHANNEL_NAME,
                    NotificationManager.IMPORTANCE_DEFAULT
                ).apply {
                    description = "Ongoing status updates for your active MeterSay ride"
                    setShowBadge(false)
                }
                manager.createNotificationChannel(channel)
            }
        }
    }

    private fun showOrUpdateOngoingNotification(
        rideId: Int,
        title: String,
        body: String,
        statusLabel: String
    ) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = checkSelfPermission(
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) {
                return
            }
        }

        ensureNotificationChannel()

        val launchIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(EXTRA_FROM_NOTIFICATION, true)
            if (rideId > 0) {
                putExtra(EXTRA_RIDE_ID, rideId)
            }
        }

        val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pendingIntent = PendingIntent.getActivity(this, 0, launchIntent, pendingFlags)

        val expandedText = buildString {
            append(body)
            if (rideId > 0) {
                append("\nRide ID: $rideId")
            }
            if (statusLabel.isNotBlank()) {
                append("\nStatus: $statusLabel")
            }
        }

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, NOTIFICATION_CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        builder
            .setSmallIcon(applicationInfo.icon)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(expandedText))
            .setOngoing(true)
            .setAutoCancel(false)
            .setOnlyAlertOnce(true)
            .setContentIntent(pendingIntent)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            builder.setCategory(Notification.CATEGORY_STATUS)
            builder.setVisibility(Notification.VISIBILITY_PUBLIC)
        }

        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(NOTIFICATION_ID, builder.build())
    }

    private fun cancelOngoingNotification() {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.cancel(NOTIFICATION_ID)
    }
}
