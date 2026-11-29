package com.hasif.fdserver.fdserver.siteguard

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.VpnService
import android.os.Build

/**
 * Restores SiteGuard's periodic WorkManager health check, posts the warning notification
 * if Accessibility is off after reboot, and restarts the optional DNS VPN if previously enabled.
 */
class SiteGuardBootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        if (action != Intent.ACTION_BOOT_COMPLETED &&
            action != "android.intent.action.QUICKBOOT_POWERON" &&
            action != Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            return
        }

        SiteGuardNotificationHelper.ensureChannels(context)
        SiteGuardHealthWorker.schedule(context)

        val isEnabled = OperaGuardService.isEnabledInSystemSettings(context)
        if (!isEnabled && SiteGuardPrefs.getBlocklist(context).isNotEmpty()) {
            SiteGuardPrefs.recordServiceDisabled(context)
            if (SiteGuardPrefs.isAdvancedAutoReenable(context) &&
                OperaGuardService.hasWriteSecureSettings(context)
            ) {
                if (!OperaGuardService.tryAutoReenableService(context)) {
                    SiteGuardNotificationHelper.postServiceOffNotification(context)
                }
            } else {
                SiteGuardNotificationHelper.postServiceOffNotification(context)
            }
        }

        // Restart optional DNS VPN shield if the user enabled it and consent is already granted
        if (SiteGuardPrefs.isDnsVpnEnabled(context) && VpnService.prepare(context) == null) {
            try {
                val vpnIntent = Intent(context, SiteGuardDnsVpnService::class.java).apply {
                    this.action = SiteGuardDnsVpnService.ACTION_START
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(vpnIntent)
                } else {
                    context.startService(vpnIntent)
                }
            } catch (_: Throwable) {
            }
        }
    }
}
