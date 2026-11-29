package com.hasif.fdserver.fdserver.siteguard

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.net.VpnService
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.ActivityCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Platform channel bridge exposing SiteGuard native capabilities to Flutter:
 * - MethodChannel: "siteguard/native"
 * - EventChannel:  "siteguard/events"
 */
class SiteGuardBridge(private val activity: Activity) {

    companion object {
        const val METHOD_CHANNEL = "siteguard/native"
        const val EVENT_CHANNEL = "siteguard/events"
        const val REQUEST_CODE_DNS_VPN = 7410
        const val REQUEST_CODE_NOTIFICATIONS = 7411
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private var methodChannel: MethodChannel? = null
    private var eventSink: EventChannel.EventSink? = null
    private var pendingVpnResult: MethodChannel.Result? = null
    private var pendingNotifResult: MethodChannel.Result? = null
    private var pendingDiversionArgs: Map<String, String>? = null

    fun attach(flutterEngine: FlutterEngine) {
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        SiteGuardNotificationHelper.ensureChannels(activity)
        SiteGuardHealthWorker.schedule(activity)

        EventChannel(messenger, EVENT_CHANNEL).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
                OperaGuardService.eventListener = { payload ->
                    mainHandler.post {
                        eventSink?.success(payload)
                    }
                }
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
                OperaGuardService.eventListener = null
            }
        })

        methodChannel = MethodChannel(messenger, METHOD_CHANNEL).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "setBlocklist" -> {
                        val list = call.argument<List<String>>("domains") ?: emptyList()
                        SiteGuardPrefs.setBlocklist(activity, list)
                        result.success(SiteGuardPrefs.getBlocklist(activity))
                    }
                    "getBlocklist" -> {
                        result.success(SiteGuardPrefs.getBlocklist(activity))
                    }
                    "setMessage" -> {
                        val msg = call.argument<String>("message") ?: ""
                        SiteGuardPrefs.setMessage(activity, msg)
                        result.success(SiteGuardPrefs.getMessage(activity))
                    }
                    "getMessage" -> {
                        result.success(SiteGuardPrefs.getMessage(activity))
                    }
                    "isServiceEnabled" -> {
                        val enabled = OperaGuardService.isRunning() ||
                            OperaGuardService.isEnabledInSystemSettings(activity)
                        result.success(enabled)
                    }
                    "openAccessibilitySettings" -> {
                        try {
                            val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            activity.startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("OPEN_SETTINGS_ERROR", e.message, null)
                        }
                    }
                    "openAppDetailsSettings" -> {
                        try {
                            val intent = Intent(
                                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                Uri.parse("package:${activity.packageName}")
                            ).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            activity.startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("OPEN_APP_INFO_ERROR", e.message, null)
                        }
                    }
                    "isOperaInstalled" -> {
                        result.success(getInstalledOperaPackages())
                    }
                    "isBatteryOptimizationIgnored" -> {
                        val pm = activity.getSystemService(Context.POWER_SERVICE) as PowerManager
                        result.success(pm.isIgnoringBatteryOptimizations(activity.packageName))
                    }
                    "requestIgnoreBatteryOptimization" -> {
                        try {
                            val pm = activity.getSystemService(Context.POWER_SERVICE) as PowerManager
                            if (!pm.isIgnoringBatteryOptimizations(activity.packageName)) {
                                val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                                    data = Uri.parse("package:${activity.packageName}")
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                activity.startActivity(intent)
                            }
                            result.success(true)
                        } catch (e: Exception) {
                            try {
                                val fallback = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).apply {
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                activity.startActivity(fallback)
                                result.success(true)
                            } catch (e2: Exception) {
                                result.error("BATTERY_OPT_ERROR", e2.message, null)
                            }
                        }
                    }
                    "hasNotificationPermission" -> {
                        result.success(SiteGuardNotificationHelper.hasNotificationPermission(activity))
                    }
                    "requestNotificationPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            if (SiteGuardNotificationHelper.hasNotificationPermission(activity)) {
                                result.success(true)
                            } else {
                                pendingNotifResult = result
                                ActivityCompat.requestPermissions(
                                    activity,
                                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                    REQUEST_CODE_NOTIFICATIONS
                                )
                            }
                        } else {
                            result.success(true)
                        }
                    }
                    "hasWriteSecureSettings" -> {
                        result.success(OperaGuardService.hasWriteSecureSettings(activity))
                    }
                    "getAdvancedAutoReenable" -> {
                        result.success(SiteGuardPrefs.isAdvancedAutoReenable(activity))
                    }
                    "setAdvancedAutoReenable" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        SiteGuardPrefs.setAdvancedAutoReenable(activity, enabled)
                        result.success(true)
                    }
                    "getOffHistory" -> {
                        result.success(SiteGuardPrefs.getOffHistory(activity))
                    }
                    "getBlocksToday" -> {
                        result.success(SiteGuardPrefs.getBlocksToday(activity))
                    }
                    "setOverlayAction" -> {
                        val action = call.argument<String>("action") ?: SiteGuardPrefs.ACTION_BACK
                        SiteGuardPrefs.setOverlayAction(activity, action)
                        result.success(SiteGuardPrefs.getOverlayAction(activity))
                    }
                    "getOverlayAction" -> {
                        result.success(SiteGuardPrefs.getOverlayAction(activity))
                    }
                    "setDiversionMode" -> {
                        val mode = call.argument<String>("mode") ?: SiteGuardPrefs.DIVERSION_OVERLAY_ONLY
                        SiteGuardPrefs.setDiversionMode(activity, mode)
                        result.success(SiteGuardPrefs.getDiversionMode(activity))
                    }
                    "getDiversionMode" -> {
                        result.success(SiteGuardPrefs.getDiversionMode(activity))
                    }
                    "getUrlFieldIds" -> {
                        result.success(SiteGuardPrefs.getUrlFieldIds(activity))
                    }
                    "setUrlFieldIds" -> {
                        val ids = call.argument<List<String>>("ids") ?: emptyList()
                        SiteGuardPrefs.setUrlFieldIds(activity, ids)
                        result.success(SiteGuardPrefs.getUrlFieldIds(activity))
                    }
                    "isDnsVpnEnabled" -> {
                        result.success(SiteGuardDnsVpnService.isRunning.get())
                    }
                    "setDnsVpnEnabled" -> {
                        val enable = call.argument<Boolean>("enabled") ?: false
                        if (!enable) {
                            stopDnsVpn()
                            result.success(false)
                        } else {
                            val prepareIntent = VpnService.prepare(activity)
                            if (prepareIntent != null) {
                                pendingVpnResult = result
                                activity.startActivityForResult(prepareIntent, REQUEST_CODE_DNS_VPN)
                            } else {
                                startDnsVpn()
                                result.success(true)
                            }
                        }
                    }
                    "getPackageName" -> {
                        result.success(activity.packageName)
                    }
                    "consumePendingDiversion" -> {
                        val pending = pendingDiversionArgs
                        pendingDiversionArgs = null
                        result.success(pending)
                    }
                    "getCustomVideoConfig" -> {
                        result.success(
                            mapOf(
                                "source" to SiteGuardPrefs.getCustomVideoSource(activity),
                                "label" to SiteGuardPrefs.getCustomVideoLabel(activity)
                            )
                        )
                    }
                    "setCustomVideoConfig" -> {
                        val source = call.argument<String>("source") ?: ""
                        val label = call.argument<String>("label") ?: ""
                        SiteGuardPrefs.setCustomVideoSource(activity, source, label)
                        result.success(true)
                    }
                    "playCustomVideo" -> {
                        val reason = call.argument<String>("reason") ?: "Custom Video Preview"
                        val explicitSource = call.argument<String>("source")
                        val isPreview = call.argument<Boolean>("isPreview") ?: false
                        val launched = CustomVideoPlayerActivity.launch(
                            activity,
                            reason,
                            explicitSource,
                            isPreview
                        )
                        result.success(launched)
                    }
                    "isYoutubeAutoKillEnabled" -> {
                        result.success(SiteGuardPrefs.isYoutubeAutoKillEnabled(activity))
                    }
                    "setYoutubeAutoKillEnabled" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: true
                        SiteGuardPrefs.setYoutubeAutoKillEnabled(activity, enabled)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        }

        // Flush any diversion intent received before Flutter attached
        pendingDiversionArgs?.let { args ->
            mainHandler.post {
                methodChannel?.invokeMethod("onDiversionRequested", args)
            }
        }
    }

    fun handleDiversionIntent(intent: Intent?): Boolean {
        if (intent?.action != OperaGuardService.ACTION_SITEGUARD_DIVERT) return false
        val mode = intent.getStringExtra(OperaGuardService.EXTRA_DIVERSION_MODE)
            ?: SiteGuardPrefs.DIVERSION_DHIKR
        val domain = intent.getStringExtra(OperaGuardService.EXTRA_BLOCKED_DOMAIN) ?: ""
        val args = mapOf("mode" to mode, "domain" to domain)
        if (methodChannel != null) {
            mainHandler.post {
                methodChannel?.invokeMethod("onDiversionRequested", args)
            }
        } else {
            pendingDiversionArgs = args
        }
        return true
    }

    fun handleActivityResult(requestCode: Int, resultCode: Int): Boolean {
        if (requestCode != REQUEST_CODE_DNS_VPN) return false
        val pending = pendingVpnResult
        pendingVpnResult = null
        if (resultCode == Activity.RESULT_OK) {
            startDnsVpn()
            pending?.success(true)
        } else {
            SiteGuardPrefs.setDnsVpnEnabled(activity, false)
            pending?.success(false)
        }
        return true
    }

    fun handlePermissionsResult(
        requestCode: Int,
        grantResults: IntArray
    ): Boolean {
        if (requestCode != REQUEST_CODE_NOTIFICATIONS) return false
        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        pendingNotifResult?.success(granted)
        pendingNotifResult = null
        return true
    }

    private fun startDnsVpn() {
        val intent = Intent(activity, SiteGuardDnsVpnService::class.java).apply {
            action = SiteGuardDnsVpnService.ACTION_START
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            activity.startForegroundService(intent)
        } else {
            activity.startService(intent)
        }
    }

    private fun stopDnsVpn() {
        val intent = Intent(activity, SiteGuardDnsVpnService::class.java).apply {
            action = SiteGuardDnsVpnService.ACTION_STOP
        }
        activity.startService(intent)
    }

    private fun getInstalledOperaPackages(): List<String> {
        val pm = activity.packageManager
        return SiteGuardPrefs.OPERA_PACKAGES.filter { pkg ->
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    pm.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0))
                } else {
                    @Suppress("DEPRECATION")
                    pm.getPackageInfo(pkg, 0)
                }
                true
            } catch (_: PackageManager.NameNotFoundException) {
                false
            }
        }
    }
}
