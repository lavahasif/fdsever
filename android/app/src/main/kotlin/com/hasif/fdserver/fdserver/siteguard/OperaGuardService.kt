package com.hasif.fdserver.fdserver.siteguard

import android.Manifest
import android.accessibilityservice.AccessibilityService
import android.app.ActivityManager
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.TypedValue
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.WindowManager
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.Button
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.content.ContextCompat
import com.hasif.fdserver.fdserver.MainActivity
import com.hasif.fdserver.fdserver.R
import com.hasif.fdserver.fdserver.focus_guard.FocusSensorMonitor
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Dedicated AccessibilityService for blocking user-configured websites inside Opera browsers.
 *
 * Works completely independently of the Flutter engine: reads configuration directly from
 * SharedPreferences via [SiteGuardPrefs] and renders a full-screen [WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY]
 * without requiring SYSTEM_ALERT_WINDOW.
 *
 * Privacy: Never logs, persists, or transmits browsing history or full URLs.
 */
class OperaGuardService : AccessibilityService() {

    private val mainHandler = Handler(Looper.getMainLooper())
    private var windowManager: WindowManager? = null
    private var overlayView: View? = null
    private var activeBlockedDomain: String? = null

    private var lastEvaluatedAtMs: Long = 0L
    private var lastBlockEventAtMs: Long = 0L
    private var blockCooldownUntilMs: Long = 0L
    private var pendingCheckRunnable: Runnable? = null
    private var pendingExitRunnable: Runnable? = null
    private var pendingDiversionRunnable: Runnable? = null

    // 10-minute continuous YouTube-in-browser killer (even when youtube.com is unblocked)
    private var ytWatchStartMs: Long = 0L
    private var ytLastSeenMs: Long = 0L
    private var ytBrowserPkg: String? = null
    private var ytWatcherRunning: Boolean = false

    private val ytWatcherRunnable = object : Runnable {
        override fun run() {
            if (!ytWatcherRunning) return
            if (!SiteGuardPrefs.isYoutubeAutoKillEnabled(this@OperaGuardService)) {
                stopYoutubeBrowserWatcher()
                return
            }

            val root = try { rootInActiveWindow } catch (_: Throwable) { null }
            val currentPkg = root?.packageName?.toString()
            val currentHost = if (root != null && currentPkg in SiteGuardPrefs.SUPPORTED_BROWSER_PACKAGES) {
                try { extractCurrentHost(root) } finally { safeRecycle(root) }
            } else {
                safeRecycle(root)
                null
            }

            val now = System.currentTimeMillis()
            val isOnYoutube = currentHost != null &&
                (currentHost == "youtube.com" || currentHost.endsWith(".youtube.com") || currentHost == "youtu.be")

            if (isOnYoutube) {
                ytLastSeenMs = now
                ytBrowserPkg = currentPkg
                val limitMs = SiteGuardPrefs.getYoutubeAutoKillMinutes(this@OperaGuardService) * 60_000L
                if (ytWatchStartMs > 0L && (now - ytWatchStartMs) >= limitMs) {
                    val targetPkg = ytBrowserPkg
                    stopYoutubeBrowserWatcher()
                    killBrowserYoutubeSession(targetPkg)
                    return
                }
            } else if (now - ytLastSeenMs > 60_000L) {
                // User left YouTube for over 1 minute -> reset continuous watch timer
                stopYoutubeBrowserWatcher()
                return
            }

            mainHandler.postDelayed(this, 5_000L)
        }
    }

    private fun startOrTouchYoutubeBrowserWatcher(browserPkg: String) {
        if (!SiteGuardPrefs.isYoutubeAutoKillEnabled(this)) return
        val now = System.currentTimeMillis()
        if (!ytWatcherRunning) {
            ytWatchStartMs = now
            ytLastSeenMs = now
            ytBrowserPkg = browserPkg
            ytWatcherRunning = true
            mainHandler.postDelayed(ytWatcherRunnable, 5_000L)
        } else {
            ytLastSeenMs = now
            ytBrowserPkg = browserPkg
        }
    }

    private fun stopYoutubeBrowserWatcher() {
        ytWatcherRunning = false
        ytWatchStartMs = 0L
        ytLastSeenMs = 0L
        ytBrowserPkg = null
        mainHandler.removeCallbacks(ytWatcherRunnable)
    }

    private fun killBrowserYoutubeSession(browserPkg: String?) {
        SiteGuardPrefs.incrementBlocksToday(this)
        emitBlockedEvent("youtube.com (10m limit)", System.currentTimeMillis())

        // Immediately evict browser without asking and kill its background process
        performGlobalAction(GLOBAL_ACTION_HOME)
        mainHandler.postDelayed({
            performGlobalAction(GLOBAL_ACTION_HOME)
            try {
                val am = getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
                if (browserPkg != null) am?.killBackgroundProcesses(browserPkg)
                am?.killBackgroundProcesses("com.google.android.youtube")
            } catch (_: Throwable) {
            }
            if (!CustomVideoPlayerActivity.launch(this, "YouTube 10-Min Limit Reached")) {
                showOverlay(
                    "youtube.com",
                    "You watched YouTube continuously for 10 minutes. Session automatically stopped.",
                    SiteGuardPrefs.getDiversionMode(this)
                )
            }
        }, 250L)
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        isConnected.set(true)
        windowManager = getSystemService(Context.WINDOW_SERVICE) as? WindowManager

        SiteGuardNotificationHelper.ensureChannels(this)
        SiteGuardPrefs.recordServiceConnected(this)
        SiteGuardNotificationHelper.cancelServiceOffNotification(this)
        SiteGuardHealthWorker.schedule(this)

        emitServiceStatus(true)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        val pkg = event.packageName?.toString() ?: return

        // Pause all browser URL blocking & YouTube 10m watcher during Emergency Distress Bypass
        if (FocusSensorMonitor.getInstance(this).isEmergencyBypassActive()) {
            removeOverlay()
            stopYoutubeBrowserWatcher()
            return
        }

        // Never re-trigger while CustomVideoPlayerActivity is active or just closed
        if (CustomVideoPlayerActivity.isRunning.get() ||
            System.currentTimeMillis() < blockCooldownUntilMs
        ) {
            return
        }

        // If user has navigated outside supported browsers and overlay is showing, clean up overlay
        if (pkg !in SiteGuardPrefs.OPERA_PACKAGES) {
            if (overlayView != null && pkg != packageName) {
                removeOverlay()
            }
            return
        }

        // Debounce rapid Opera content events (150ms) to avoid heavy tree scans on every frame
        val now = System.currentTimeMillis()
        val elapsed = now - lastEvaluatedAtMs
        pendingCheckRunnable?.let { mainHandler.removeCallbacks(it) }

        if (elapsed >= DEBOUNCE_MS) {
            lastEvaluatedAtMs = now
            evaluateActiveOperaWindow()
        } else {
            val delay = DEBOUNCE_MS - elapsed
            val runnable = Runnable {
                lastEvaluatedAtMs = System.currentTimeMillis()
                evaluateActiveOperaWindow()
            }
            pendingCheckRunnable = runnable
            mainHandler.postDelayed(runnable, delay)
        }
    }

    override fun onInterrupt() {
        removeOverlay()
    }

    override fun onUnbind(intent: Intent?): Boolean {
        handleServiceStopped()
        return super.onUnbind(intent)
    }

    override fun onDestroy() {
        handleServiceStopped()
        super.onDestroy()
    }

    private fun handleServiceStopped() {
        pendingCheckRunnable?.let { mainHandler.removeCallbacks(it) }
        pendingCheckRunnable = null
        stopYoutubeBrowserWatcher()
        removeOverlay()

        if (isConnected.getAndSet(false)) {
            SiteGuardPrefs.recordServiceDisabled(this)
            emitServiceStatus(false)

            // Advanced mode: automatically re-enable if WRITE_SECURE_SETTINGS was granted via ADB
            if (SiteGuardPrefs.isAdvancedAutoReenable(this) && hasWriteSecureSettings(this)) {
                val reenabled = tryAutoReenableService(this)
                if (reenabled) {
                    return
                }
            }

            SiteGuardNotificationHelper.postServiceOffNotification(this)
        }
    }

    private fun evaluateActiveOperaWindow() {
        val blocklist = SiteGuardPrefs.getBlocklist(this)
        val ytKillEnabled = SiteGuardPrefs.isYoutubeAutoKillEnabled(this)
        if (blocklist.isEmpty() && !ytKillEnabled) {
            removeOverlay()
            return
        }

        val root = try {
            rootInActiveWindow
        } catch (_: Throwable) {
            null
        } ?: return

        try {
            val rootPkg = root.packageName?.toString()
            if (rootPkg != null && rootPkg !in SiteGuardPrefs.OPERA_PACKAGES) {
                removeOverlay()
                return
            }

            var detectedHost = extractCurrentHost(root)
            if (detectedHost == null) {
                // Check other interactive application windows (e.g. when a browser popup/keyboard is focused)
                val windowList = try { windows } catch (_: Throwable) { null }
                if (windowList != null) {
                    for (win in windowList) {
                        val winRoot = try { win.root } catch (_: Throwable) { null } ?: continue
                        try {
                            val winPkg = winRoot.packageName?.toString()
                            if (winPkg in SiteGuardPrefs.OPERA_PACKAGES) {
                                detectedHost = extractCurrentHost(winRoot)
                                if (detectedHost != null) break
                            }
                        } finally {
                            safeRecycle(winRoot)
                        }
                    }
                }
            }
            if (detectedHost == null) {
                return
            }

            // Track 10-minute continuous YouTube watching even if youtube.com is NOT blocked
            if (ytKillEnabled && rootPkg != null &&
                (detectedHost == "youtube.com" || detectedHost.endsWith(".youtube.com") || detectedHost == "youtu.be")
            ) {
                startOrTouchYoutubeBrowserWatcher(rootPkg)
            }

            val matchedRule = DomainMatcher.findBlockedMatch(detectedHost, blocklist)
            if (matchedRule != null) {
                onBlockedDomainDetected(detectedHost)
            } else {
                // Current URL is allowed — dismiss overlay if still visible
                removeOverlay()
            }
        } finally {
            safeRecycle(root)
        }
    }

    /**
     * Extracts the currently visible domain/host from Opera's accessibility hierarchy.
     *
     * Primary strategy:
     *   Direct lookup via configurable view IDs (e.g., "com.opera.browser:id/url_field")
     *   which is O(1) and avoids scanning the page body.
     *
     * Fallback strategy:
     *   Opera frequently renames resource IDs across versions and across Opera / GX / Mini.
     *   When no configured view ID matches, we perform a bounded depth-first scan looking
     *   for EditText widgets (address bar) or short domain-like text near the top of the tree.
     *   We strictly cap depth and node count to keep latency and battery impact minimal.
     */
    private fun extractCurrentHost(root: AccessibilityNodeInfo): String? {
        // 1. Primary: configurable view ID lookup, prioritizing IDs for the active browser package
        val rootPkg = root.packageName?.toString()
        val allViewIds = (SiteGuardPrefs.getUrlFieldIds(this) + SiteGuardPrefs.DEFAULT_URL_FIELD_IDS).distinct()
        val viewIds = if (rootPkg != null) {
            val matchingPkg = allViewIds.filter { it.startsWith("$rootPkg:") }
            if (matchingPkg.isNotEmpty()) matchingPkg else allViewIds
        } else {
            allViewIds
        }

        for (viewId in viewIds) {
            val nodes = try {
                root.findAccessibilityNodeInfosByViewId(viewId)
            } catch (_: Throwable) {
                null
            } ?: continue

            try {
                for (node in nodes) {
                    val host = DomainMatcher.extractDomainFromText(node.text)
                        ?: DomainMatcher.extractDomainFromText(node.contentDescription)
                    if (host != null) {
                        return host
                    }
                }
            } finally {
                for (node in nodes) {
                    safeRecycle(node)
                }
            }
        }

        // 2. Fallback: bounded recursive scan prioritizing EditText / address bar nodes
        return scanTreeForUrl(root, depth = 0, visitedCounter = intArrayOf(0))
    }

    private fun scanTreeForUrl(
        node: AccessibilityNodeInfo,
        depth: Int,
        visitedCounter: IntArray
    ): String? {
        if (depth > MAX_SCAN_DEPTH || visitedCounter[0] >= MAX_SCAN_NODES) {
            return null
        }
        visitedCounter[0]++

        val className = node.className?.toString() ?: ""
        val viewId = node.viewIdResourceName?.lowercase() ?: ""
        val isLikelyAddressBar =
            className.contains("EditText", ignoreCase = true) ||
                viewId.contains("url") ||
                viewId.contains("address") ||
                viewId.contains("omnibox") ||
                viewId.contains("omnibar") ||
                viewId.contains("location_bar") ||
                viewId.contains("mozac_browser_toolbar") ||
                viewId.contains("display_url") ||
                viewId.contains("search_box")

        if (isLikelyAddressBar) {
            val host = DomainMatcher.extractDomainFromText(node.text)
                ?: DomainMatcher.extractDomainFromText(node.contentDescription)
            if (host != null) return host
        }

        val childCount = node.childCount
        for (i in 0 until childCount) {
            if (visitedCounter[0] >= MAX_SCAN_NODES) break
            val child = try {
                node.getChild(i)
            } catch (_: Throwable) {
                null
            } ?: continue

            try {
                val found = scanTreeForUrl(child, depth + 1, visitedCounter)
                if (found != null) return found
            } finally {
                safeRecycle(child)
            }
        }
        return null
    }

    private fun onBlockedDomainDetected(blockedDomain: String) {
        val now = System.currentTimeMillis()
        // Prevent recursive re-trigger while overlay is visible, video is playing, or inside cooldown
        if (overlayView != null || CustomVideoPlayerActivity.isRunning.get() || now < blockCooldownUntilMs) {
            return
        }

        // Set cooldown immediately so burst accessibility events cannot recursively re-enter
        blockCooldownUntilMs = now + 4_500L

        // Avoid double-counting rapid retries within 2 seconds for the same domain
        if (now - lastBlockEventAtMs > 2000L || activeBlockedDomain != blockedDomain) {
            lastBlockEventAtMs = now
            SiteGuardPrefs.incrementBlocksToday(this)
            emitBlockedEvent(blockedDomain, now)
        }

        activeBlockedDomain = blockedDomain
        val customMessage = SiteGuardPrefs.getMessage(this)
        val exitAction = SiteGuardPrefs.getOverlayAction(this)
        val diversionMode = SiteGuardPrefs.getDiversionMode(this)

        // Cancel any stale delayed actions from a previous block
        cancelPendingOverlayActions()

        // 1. Immediately cover browser with opaque full-screen overlay
        showOverlay(blockedDomain, customMessage, diversionMode)

        // 2. Evict the blocked page underneath.
        //    When auto-diverting to Custom Video / Dhikr / Motivation, always send HOME so the
        //    browser is cleanly backgrounded and cannot bounce back onto the blocked tab.
        val effectiveExit = if (diversionMode != SiteGuardPrefs.DIVERSION_OVERLAY_ONLY) {
            SiteGuardPrefs.ACTION_HOME
        } else {
            exitAction
        }
        val exitRunnable = Runnable { performExitAction(effectiveExit) }
        pendingExitRunnable = exitRunnable
        mainHandler.postDelayed(exitRunnable, 220L)

        // 3. Hybrid auto-diversion: optionally launch Custom Video, Dhikr, or Motivation/PDF
        if (diversionMode == SiteGuardPrefs.DIVERSION_CUSTOM_VIDEO) {
            val divRunnable = Runnable {
                blockCooldownUntilMs = System.currentTimeMillis() + 5_000L
                val launched = CustomVideoPlayerActivity.launch(this, "Blocked: $blockedDomain")
                if (launched) {
                    removeOverlay()
                }
            }
            pendingDiversionRunnable = divRunnable
            mainHandler.postDelayed(divRunnable, 500L)
        } else if (diversionMode == SiteGuardPrefs.DIVERSION_DHIKR ||
            diversionMode == SiteGuardPrefs.DIVERSION_MOTIVATION
        ) {
            val divRunnable = Runnable {
                blockCooldownUntilMs = System.currentTimeMillis() + 5_000L
                launchDiversionActivity(diversionMode, blockedDomain)
                removeOverlay()
            }
            pendingDiversionRunnable = divRunnable
            mainHandler.postDelayed(divRunnable, 650L)
        }
    }

    private fun cancelPendingOverlayActions() {
        pendingExitRunnable?.let { mainHandler.removeCallbacks(it) }
        pendingExitRunnable = null
        pendingDiversionRunnable?.let { mainHandler.removeCallbacks(it) }
        pendingDiversionRunnable = null
    }

    private fun performExitAction(action: String) {
        try {
            if (action == SiteGuardPrefs.ACTION_HOME) {
                performGlobalAction(GLOBAL_ACTION_HOME)
            } else {
                performGlobalAction(GLOBAL_ACTION_BACK)
            }
        } catch (_: Throwable) {
        }
    }

    private fun launchDiversionActivity(mode: String, blockedDomain: String) {
        try {
            val intent = Intent(this, MainActivity::class.java).apply {
                action = ACTION_SITEGUARD_DIVERT
                putExtra(EXTRA_DIVERSION_MODE, mode)
                putExtra(EXTRA_BLOCKED_DOMAIN, blockedDomain)
                addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP
                )
            }
            val pending = PendingIntent.getActivity(
                this,
                7420,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            pending.send()
        } catch (_: Throwable) {
            try {
                val fallback = Intent(this, MainActivity::class.java).apply {
                    action = ACTION_SITEGUARD_DIVERT
                    putExtra(EXTRA_DIVERSION_MODE, mode)
                    putExtra(EXTRA_BLOCKED_DOMAIN, blockedDomain)
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                }
                startActivity(fallback)
            } catch (_: Throwable) {
            }
        }
    }

    private fun showOverlay(domain: String, message: String, diversionMode: String) {
        val wm = windowManager ?: return
        if (overlayView != null) return // Guard against adding overlay twice

        val dp = { value: Int ->
            TypedValue.applyDimension(
                TypedValue.COMPLEX_UNIT_DIP,
                value.toFloat(),
                resources.displayMetrics
            ).toInt()
        }

        // Root intercepts hardware Back key so user cannot dismiss straight back into blocked page
        val root = object : FrameLayout(this) {
            override fun dispatchKeyEvent(event: KeyEvent?): Boolean {
                if (event?.keyCode == KeyEvent.KEYCODE_BACK && event.action == KeyEvent.ACTION_UP) {
                    performExitAction(SiteGuardPrefs.getOverlayAction(this@OperaGuardService))
                    removeOverlay()
                    return true
                }
                return super.dispatchKeyEvent(event)
            }
        }.apply {
            setBackgroundColor(Color.parseColor("#F5090D0C"))
            isFocusable = true
            isFocusableInTouchMode = true
            isClickable = true
            setPadding(dp(24), dp(48), dp(24), dp(36))
        }

        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(24), dp(32), dp(24), dp(28))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#111B18"))
                cornerRadius = dp(24).toFloat()
                setStroke(dp(1), Color.parseColor("#10B981"))
            }
        }

        val icon = ImageView(this).apply {
            setImageResource(R.mipmap.ic_launcher)
            layoutParams = LinearLayout.LayoutParams(dp(64), dp(64)).apply {
                bottomMargin = dp(16)
            }
        }

        val titleView = TextView(this).apply {
            text = "Site Blocked"
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 24f)
            setTypeface(null, Typeface.BOLD)
            gravity = Gravity.CENTER
        }

        val domainBadge = TextView(this).apply {
            text = domain
            setTextColor(Color.parseColor("#FCA5A5"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 13f)
            setTypeface(null, Typeface.BOLD)
            gravity = Gravity.CENTER
            setPadding(dp(14), dp(6), dp(14), dp(6))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#3F1215"))
                cornerRadius = dp(999).toFloat()
                setStroke(dp(1), Color.parseColor("#EF4444"))
            }
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                topMargin = dp(12)
                bottomMargin = dp(20)
            }
        }

        val messageView = TextView(this).apply {
            text = message
            setTextColor(Color.parseColor("#E4E4E7"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 16f)
            gravity = Gravity.CENTER
            setLineSpacing(dp(4).toFloat(), 1.1f)
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = dp(28)
            }
        }

        val divertLabel = when (diversionMode) {
            SiteGuardPrefs.DIVERSION_MOTIVATION -> "Open Motivation & PDF Guide"
            SiteGuardPrefs.DIVERSION_CUSTOM_VIDEO -> "Play Custom Video"
            else -> "Open Dhikr & Prayer Reset"
        }

        val divertButton = Button(this).apply {
            text = divertLabel
            isAllCaps = false
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 15f)
            setTypeface(null, Typeface.BOLD)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#059669"))
                cornerRadius = dp(14).toFloat()
            }
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                dp(50)
            ).apply {
                bottomMargin = dp(12)
            }
            setOnClickListener {
                if (diversionMode == SiteGuardPrefs.DIVERSION_CUSTOM_VIDEO &&
                    CustomVideoPlayerActivity.launch(this@OperaGuardService, "Blocked: $domain")
                ) {
                    removeOverlay()
                    return@setOnClickListener
                }
                val targetMode = if (diversionMode == SiteGuardPrefs.DIVERSION_MOTIVATION) {
                    SiteGuardPrefs.DIVERSION_MOTIVATION
                } else {
                    SiteGuardPrefs.DIVERSION_DHIKR
                }
                launchDiversionActivity(targetMode, domain)
                removeOverlay()
            }
        }

        val goBackButton = Button(this).apply {
            text = "Go Back"
            isAllCaps = false
            setTextColor(Color.parseColor("#E4E4E7"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 14f)
            setTypeface(null, Typeface.BOLD)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#27272A"))
                cornerRadius = dp(14).toFloat()
                setStroke(dp(1), Color.parseColor("#3F3F46"))
            }
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                dp(48)
            )
            setOnClickListener {
                blockCooldownUntilMs = System.currentTimeMillis() + 3_500L
                performExitAction(SiteGuardPrefs.getOverlayAction(this@OperaGuardService))
                removeOverlay()
            }
        }

        card.addView(icon)
        card.addView(titleView)
        card.addView(domainBadge)
        card.addView(messageView)
        card.addView(divertButton)
        card.addView(goBackButton)

        val cardParams = FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.WRAP_CONTENT,
            Gravity.CENTER
        )
        root.addView(card, cardParams)

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_FULLSCREEN,
            PixelFormat.TRANSLUCENT
        )

        try {
            wm.addView(root, params)
            overlayView = root
            root.requestFocus()
        } catch (_: Throwable) {
            overlayView = null
        }
    }

    private fun removeOverlay() {
        cancelPendingOverlayActions()
        val view = overlayView ?: return
        overlayView = null
        activeBlockedDomain = null
        try {
            windowManager?.removeViewImmediate(view)
        } catch (_: Throwable) {
            try {
                windowManager?.removeView(view)
            } catch (_: Throwable) {
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun safeRecycle(node: AccessibilityNodeInfo?) {
        if (node == null) return
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            try {
                node.recycle()
            } catch (_: Throwable) {
            }
        }
    }

    companion object {
        private const val DEBOUNCE_MS = 150L
        private const val MAX_SCAN_DEPTH = 12
        private const val MAX_SCAN_NODES = 120

        const val ACTION_SITEGUARD_DIVERT = "com.hasif.fdserver.SITEGUARD_DIVERT"
        const val EXTRA_DIVERSION_MODE = "diversion_mode"
        const val EXTRA_BLOCKED_DOMAIN = "blocked_domain"

        private val isConnected = AtomicBoolean(false)

        @Volatile
        var eventListener: ((Map<String, Any>) -> Unit)? = null

        fun isRunning(): Boolean = isConnected.get()

        fun componentName(context: Context): String {
            return ComponentName(context, OperaGuardService::class.java).flattenToString()
        }

        fun isEnabledInSystemSettings(context: Context): Boolean {
            return try {
                val enabledServices = Settings.Secure.getString(
                    context.contentResolver,
                    Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
                ) ?: return false
                val expectedFull = componentName(context)
                val expectedShort = "${context.packageName}/.siteguard.OperaGuardService"
                enabledServices.split(':').any {
                    it.equals(expectedFull, ignoreCase = true) ||
                        it.equals(expectedShort, ignoreCase = true)
                }
            } catch (_: Throwable) {
                false
            }
        }

        fun hasWriteSecureSettings(context: Context): Boolean {
            return ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.WRITE_SECURE_SETTINGS
            ) == PackageManager.PERMISSION_GRANTED
        }

        /**
         * Advanced Mode: re-enables OperaGuardService using WRITE_SECURE_SETTINGS
         * (only works if the user explicitly granted the permission via ADB).
         */
        fun tryAutoReenableService(context: Context): Boolean {
            if (!hasWriteSecureSettings(context)) return false
            return try {
                val resolver = context.contentResolver
                val existing = Settings.Secure.getString(
                    resolver,
                    Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
                ).orEmpty()
                val target = componentName(context)
                val parts = existing.split(':').filter { it.isNotBlank() }.toMutableList()
                if (parts.none { it.equals(target, ignoreCase = true) }) {
                    parts.add(target)
                }
                Settings.Secure.putString(
                    resolver,
                    Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
                    parts.joinToString(":")
                )
                Settings.Secure.putInt(resolver, Settings.Secure.ACCESSIBILITY_ENABLED, 1)
                true
            } catch (_: Throwable) {
                false
            }
        }

        private fun emitServiceStatus(enabled: Boolean) {
            eventListener?.invoke(
                mapOf(
                    "type" to "service_status",
                    "enabled" to enabled,
                    "timestamp" to System.currentTimeMillis()
                )
            )
        }

        fun emitBlockedEvent(domain: String, timestamp: Long) {
            eventListener?.invoke(
                mapOf(
                    "type" to "blocked",
                    "domain" to domain,
                    "timestamp" to timestamp
                )
            )
        }
    }
}
