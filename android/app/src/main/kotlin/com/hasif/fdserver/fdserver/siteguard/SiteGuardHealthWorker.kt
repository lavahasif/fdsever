package com.hasif.fdserver.fdserver.siteguard

import android.content.Context
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.util.concurrent.TimeUnit

/**
 * Periodic 15-minute WorkManager health check that inspects Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES.
 * If OperaGuardService is disabled:
 *  - Records an off-time gap
 *  - Attempts automatic re-enable when Advanced Mode + WRITE_SECURE_SETTINGS are active
 *  - Otherwise posts the high-priority "Blocking is OFF. Tap to re-enable" notification
 */
class SiteGuardHealthWorker(
    appContext: Context,
    workerParams: WorkerParameters
) : Worker(appContext, workerParams) {

    override fun doWork(): Result {
        val ctx = applicationContext
        val isEnabled = OperaGuardService.isEnabledInSystemSettings(ctx)

        if (isEnabled) {
            SiteGuardPrefs.recordServiceConnected(ctx)
            SiteGuardNotificationHelper.cancelServiceOffNotification(ctx)
            return Result.success()
        }

        // Only warn if the user has configured at least one blocked domain or previously ran the service
        val hasBlocklist = SiteGuardPrefs.getBlocklist(ctx).isNotEmpty()
        if (!hasBlocklist && !SiteGuardPrefs.isServiceMarkedDisabled(ctx)) {
            return Result.success()
        }

        SiteGuardPrefs.recordServiceDisabled(ctx)

        if (SiteGuardPrefs.isAdvancedAutoReenable(ctx) &&
            OperaGuardService.hasWriteSecureSettings(ctx)
        ) {
            val reenabled = OperaGuardService.tryAutoReenableService(ctx)
            if (reenabled) {
                SiteGuardNotificationHelper.cancelServiceOffNotification(ctx)
                return Result.success()
            }
        }

        SiteGuardNotificationHelper.postServiceOffNotification(ctx)
        return Result.success()
    }

    companion object {
        private const val UNIQUE_WORK_NAME = "siteguard_accessibility_health_check"

        fun schedule(context: Context) {
            val request = PeriodicWorkRequestBuilder<SiteGuardHealthWorker>(
                15,
                TimeUnit.MINUTES
            ).build()

            WorkManager.getInstance(context.applicationContext).enqueueUniquePeriodicWork(
                UNIQUE_WORK_NAME,
                ExistingPeriodicWorkPolicy.KEEP,
                request
            )
        }
    }
}
