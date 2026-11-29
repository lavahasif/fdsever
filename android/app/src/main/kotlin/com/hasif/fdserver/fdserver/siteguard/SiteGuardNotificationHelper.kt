package com.hasif.fdserver.fdserver.siteguard

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import com.hasif.fdserver.fdserver.R

/**
 * Manages SiteGuard's high-priority accessibility-disabled warning notifications
 * and foreground service channel for the optional DNS VPN layer.
 */
object SiteGuardNotificationHelper {

    const val ALERT_CHANNEL_ID = "siteguard_alerts"
    const val VPN_CHANNEL_ID = "siteguard_dns_vpn"
    const val SERVICE_OFF_NOTIFICATION_ID = 7401
    const val DNS_VPN_NOTIFICATION_ID = 7402

    fun ensureChannels(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return

            val alertChannel = NotificationChannel(
                ALERT_CHANNEL_ID,
                "SiteGuard Protection Alerts",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "High-priority alerts when Opera website blocking is turned off"
                enableVibration(true)
            }
            manager.createNotificationChannel(alertChannel)

            val vpnChannel = NotificationChannel(
                VPN_CHANNEL_ID,
                "SiteGuard Local DNS Shield",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Ongoing status notification for local on-device DNS website filtering"
                setShowBadge(false)
            }
            manager.createNotificationChannel(vpnChannel)
        }
    }

    fun hasNotificationPermission(context: Context): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
    }

    fun postServiceOffNotification(context: Context) {
        ensureChannels(context)
        if (!hasNotificationPermission(context)) return

        val settingsIntent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        val pendingIntent = PendingIntent.getActivity(
            context,
            SERVICE_OFF_NOTIFICATION_ID,
            settingsIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notification = NotificationCompat.Builder(context, ALERT_CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("Blocking is OFF. Tap to re-enable")
            .setContentText("SiteGuard Opera website protection was disabled. Tap to open Accessibility settings.")
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setOngoing(true)
            .setAutoCancel(false)
            .setContentIntent(pendingIntent)
            .build()

        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        try {
            manager.notify(SERVICE_OFF_NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
        }
    }

    fun cancelServiceOffNotification(context: Context) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        manager.cancel(SERVICE_OFF_NOTIFICATION_ID)
    }
}
