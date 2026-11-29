package com.hasif.fdserver.fdserver.siteguard

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Native SharedPreferences storage for SiteGuard.
 * Always readable directly by OperaGuardService, WorkManager, BootReceiver, and VpnService
 * even when the Flutter engine is completely terminated.
 *
 * Privacy guarantee: Never stores full URLs or browsing history. Only stores user-configured
 * blocklist domains, message/settings, aggregate daily block count, and service off-time gaps.
 */
object SiteGuardPrefs {

    private const val PREFS_NAME = "siteguard_native_prefs"

    private const val KEY_BLOCKLIST = "blocklist"
    private const val KEY_MESSAGE = "custom_message"
    private const val KEY_OVERLAY_ACTION = "overlay_action"
    private const val KEY_DIVERSION_MODE = "diversion_mode"
    private const val KEY_URL_FIELD_IDS = "url_field_ids"
    private const val KEY_SERVICE_DISABLED = "service_disabled_flag"
    private const val KEY_LAST_DISABLED_TS = "last_disabled_timestamp"
    private const val KEY_OFF_HISTORY_JSON = "off_history_json"
    private const val KEY_BLOCKS_TODAY_DATE = "blocks_today_date"
    private const val KEY_BLOCKS_TODAY_COUNT = "blocks_today_count"
    private const val KEY_ADVANCED_AUTO_REENABLE = "advanced_auto_reenable"
    private const val KEY_DNS_VPN_ENABLED = "dns_vpn_enabled"
    private const val KEY_CUSTOM_VIDEO_SOURCE = "custom_video_source"
    private const val KEY_CUSTOM_VIDEO_LABEL = "custom_video_label"
    private const val KEY_YT_AUTO_KILL_ENABLED = "yt_continuous_kill_enabled"
    private const val KEY_YT_AUTO_KILL_MINUTES = "yt_continuous_kill_minutes"

    const val DEFAULT_MESSAGE = "Stay focused. This website is blocked by SiteGuard to protect your time and peace of mind."
    const val ACTION_BACK = "back"
    const val ACTION_HOME = "home"

    const val DIVERSION_OVERLAY_ONLY = "overlay_only"
    const val DIVERSION_DHIKR = "dhikr"
    const val DIVERSION_MOTIVATION = "motivation"
    const val DIVERSION_CUSTOM_VIDEO = "custom_video"

    val SUPPORTED_BROWSER_PACKAGES = listOf(
        // Opera family
        "com.opera.browser",
        "com.opera.browser.beta",
        "com.opera.gx",
        "com.opera.mini.native",
        "com.opera.mini.native.beta",
        // Chrome family
        "com.android.chrome",
        "com.chrome.beta",
        "com.chrome.dev",
        "com.chrome.canary",
        // Samsung Internet
        "com.sec.android.app.sbrowser",
        "com.sec.android.app.sbrowser.beta",
        // Firefox family
        "org.mozilla.firefox",
        "org.mozilla.firefox_beta",
        "org.mozilla.focus",
        // Brave, Edge, DuckDuckGo, Vivaldi & others
        "com.brave.browser",
        "com.microsoft.emmx",
        "com.duckduckgo.mobile.android",
        "com.vivaldi.browser",
        "com.kiwibrowser.browser",
        "com.yandex.browser",
        "com.UCMobile.intl",
        "mark.via.gp",
        "com.mi.globalbrowser",
        "com.android.browser"
    )

    val OPERA_PACKAGES = SUPPORTED_BROWSER_PACKAGES

    val DEFAULT_URL_FIELD_IDS = listOf(
        // Opera family
        "com.opera.browser:id/url_field",
        "com.opera.browser:id/url_bar",
        "com.opera.browser:id/search_box_text",
        "com.opera.browser.beta:id/url_field",
        "com.opera.browser.beta:id/url_bar",
        "com.opera.gx:id/url_field",
        "com.opera.gx:id/url_bar",
        "com.opera.mini.native:id/url_field",
        "com.opera.mini.native:id/url_bar",
        "com.opera.mini.native.beta:id/url_field",
        "com.opera.mini.native.beta:id/url_bar",
        // Chrome family
        "com.android.chrome:id/url_bar",
        "com.chrome.beta:id/url_bar",
        "com.chrome.dev:id/url_bar",
        "com.chrome.canary:id/url_bar",
        // Samsung Internet
        "com.sec.android.app.sbrowser:id/location_bar_edit_text",
        "com.sec.android.app.sbrowser.beta:id/location_bar_edit_text",
        // Firefox family
        "org.mozilla.firefox:id/mozac_browser_toolbar_url_view",
        "org.mozilla.firefox:id/url_bar_title",
        "org.mozilla.firefox_beta:id/mozac_browser_toolbar_url_view",
        "org.mozilla.focus:id/display_url",
        "org.mozilla.focus:id/mozac_browser_toolbar_url_view",
        // Brave, Edge, DuckDuckGo, Vivaldi & others
        "com.brave.browser:id/url_bar",
        "com.microsoft.emmx:id/url_bar",
        "com.duckduckgo.mobile.android:id/omnibarTextInput",
        "com.vivaldi.browser:id/url_bar",
        "com.kiwibrowser.browser:id/url_bar",
        "com.yandex.browser:id/bro_omnibar_address_title_text",
        "com.yandex.browser:id/url_bar",
        "com.UCMobile.intl:id/url_bar",
        "mark.via.gp:id/url_bar",
        "com.mi.globalbrowser:id/url_bar",
        "com.android.browser:id/url"
    )

    private fun prefs(context: Context): SharedPreferences {
        return context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }

    // ─── Blocklist ──────────────────────────────────────────────────────────

    fun getBlocklist(context: Context): List<String> {
        val set = prefs(context).getStringSet(KEY_BLOCKLIST, emptySet()) ?: emptySet()
        return set.toList().sorted()
    }

    fun setBlocklist(context: Context, domains: List<String>) {
        val normalized = domains.mapNotNull { DomainMatcher.normalizeRule(it) }.toSet()
        prefs(context).edit().putStringSet(KEY_BLOCKLIST, normalized).apply()
    }

    // ─── Custom Message ─────────────────────────────────────────────────────

    fun getMessage(context: Context): String {
        return prefs(context).getString(KEY_MESSAGE, DEFAULT_MESSAGE) ?: DEFAULT_MESSAGE
    }

    fun setMessage(context: Context, message: String) {
        val clean = message.trim().ifEmpty { DEFAULT_MESSAGE }
        prefs(context).edit().putString(KEY_MESSAGE, clean).apply()
    }

    // ─── Overlay Action ("back" | "home") ───────────────────────────────────

    fun getOverlayAction(context: Context): String {
        val action = prefs(context).getString(KEY_OVERLAY_ACTION, ACTION_BACK) ?: ACTION_BACK
        return if (action == ACTION_HOME) ACTION_HOME else ACTION_BACK
    }

    fun setOverlayAction(context: Context, action: String) {
        val valid = if (action == ACTION_HOME) ACTION_HOME else ACTION_BACK
        prefs(context).edit().putString(KEY_OVERLAY_ACTION, valid).apply()
    }

    // ─── Hybrid Diversion Mode ("overlay_only" | "dhikr" | "motivation" | "custom_video") ───

    fun getDiversionMode(context: Context): String {
        return when (prefs(context).getString(KEY_DIVERSION_MODE, DIVERSION_OVERLAY_ONLY)) {
            DIVERSION_DHIKR -> DIVERSION_DHIKR
            DIVERSION_MOTIVATION -> DIVERSION_MOTIVATION
            DIVERSION_CUSTOM_VIDEO -> DIVERSION_CUSTOM_VIDEO
            else -> DIVERSION_OVERLAY_ONLY
        }
    }

    fun setDiversionMode(context: Context, mode: String) {
        val valid = when (mode) {
            DIVERSION_DHIKR -> DIVERSION_DHIKR
            DIVERSION_MOTIVATION -> DIVERSION_MOTIVATION
            DIVERSION_CUSTOM_VIDEO -> DIVERSION_CUSTOM_VIDEO
            else -> DIVERSION_OVERLAY_ONLY
        }
        prefs(context).edit().putString(KEY_DIVERSION_MODE, valid).apply()
    }

    // ─── Configurable Opera URL View IDs ────────────────────────────────────

    fun getUrlFieldIds(context: Context): List<String> {
        val raw = prefs(context).getString(KEY_URL_FIELD_IDS, null) ?: return DEFAULT_URL_FIELD_IDS
        return try {
            val arr = JSONArray(raw)
            val list = mutableListOf<String>()
            for (i in 0 until arr.length()) {
                val id = arr.optString(i).trim()
                if (id.isNotEmpty()) list.add(id)
            }
            if (list.isEmpty()) DEFAULT_URL_FIELD_IDS else list
        } catch (_: Exception) {
            DEFAULT_URL_FIELD_IDS
        }
    }

    fun setUrlFieldIds(context: Context, ids: List<String>) {
        val clean = ids.map { it.trim() }.filter { it.isNotEmpty() }.distinct()
        val arr = JSONArray()
        (if (clean.isEmpty()) DEFAULT_URL_FIELD_IDS else clean).forEach { arr.put(it) }
        prefs(context).edit().putString(KEY_URL_FIELD_IDS, arr.toString()).apply()
    }

    // ─── Daily Block Count (No URLs Stored) ─────────────────────────────────

    private fun todayKey(): String {
        return SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
    }

    fun getBlocksToday(context: Context): Int {
        val p = prefs(context)
        val savedDate = p.getString(KEY_BLOCKS_TODAY_DATE, null)
        return if (savedDate == todayKey()) p.getInt(KEY_BLOCKS_TODAY_COUNT, 0) else 0
    }

    fun incrementBlocksToday(context: Context): Int {
        val p = prefs(context)
        val today = todayKey()
        val current = if (p.getString(KEY_BLOCKS_TODAY_DATE, null) == today) {
            p.getInt(KEY_BLOCKS_TODAY_COUNT, 0)
        } else {
            0
        }
        val next = current + 1
        p.edit()
            .putString(KEY_BLOCKS_TODAY_DATE, today)
            .putInt(KEY_BLOCKS_TODAY_COUNT, next)
            .apply()
        return next
    }

    // ─── Service Health & Off-Time History ──────────────────────────────────

    fun isServiceMarkedDisabled(context: Context): Boolean {
        return prefs(context).getBoolean(KEY_SERVICE_DISABLED, false)
    }

    fun recordServiceDisabled(context: Context, timestampMs: Long = System.currentTimeMillis()) {
        val p = prefs(context)
        val alreadyDisabled = p.getBoolean(KEY_SERVICE_DISABLED, false)
        if (!alreadyDisabled) {
            p.edit()
                .putBoolean(KEY_SERVICE_DISABLED, true)
                .putLong(KEY_LAST_DISABLED_TS, timestampMs)
                .apply()
        }
    }

    fun recordServiceConnected(context: Context, timestampMs: Long = System.currentTimeMillis()) {
        val p = prefs(context)
        val wasDisabled = p.getBoolean(KEY_SERVICE_DISABLED, false)
        val disabledAt = p.getLong(KEY_LAST_DISABLED_TS, 0L)
        if (wasDisabled && disabledAt > 0L && timestampMs >= disabledAt) {
            appendOffHistoryGap(context, disabledAt, timestampMs)
        }
        p.edit()
            .putBoolean(KEY_SERVICE_DISABLED, false)
            .remove(KEY_LAST_DISABLED_TS)
            .apply()
    }

    private fun appendOffHistoryGap(context: Context, fromMs: Long, toMs: Long) {
        val p = prefs(context)
        val existing = try {
            JSONArray(p.getString(KEY_OFF_HISTORY_JSON, "[]") ?: "[]")
        } catch (_: Exception) {
            JSONArray()
        }
        val entry = JSONObject().apply {
            put("from", fromMs)
            put("to", toMs)
        }
        existing.put(entry)

        // Cap stored history to most recent 100 entries
        val trimmed = JSONArray()
        val startIdx = maxOf(0, existing.length() - 100)
        for (i in startIdx until existing.length()) {
            trimmed.put(existing.get(i))
        }
        p.edit().putString(KEY_OFF_HISTORY_JSON, trimmed.toString()).apply()
    }

    fun getOffHistory(context: Context): List<Map<String, Long>> {
        val p = prefs(context)
        val result = mutableListOf<Map<String, Long>>()
        try {
            val arr = JSONArray(p.getString(KEY_OFF_HISTORY_JSON, "[]") ?: "[]")
            for (i in 0 until arr.length()) {
                val obj = arr.optJSONObject(i) ?: continue
                val from = obj.optLong("from", 0L)
                val to = obj.optLong("to", 0L)
                if (from > 0L && to >= from) {
                    result.add(mapOf("from" to from, "to" to to))
                }
            }
        } catch (_: Exception) {
        }

        // If currently disabled, include the ongoing gap with to = 0
        if (p.getBoolean(KEY_SERVICE_DISABLED, false)) {
            val disabledAt = p.getLong(KEY_LAST_DISABLED_TS, 0L)
            if (disabledAt > 0L) {
                result.add(mapOf("from" to disabledAt, "to" to 0L))
            }
        }
        return result.reversed() // Most recent first
    }

    // ─── Advanced Mode & Optional DNS VPN ───────────────────────────────────

    fun isAdvancedAutoReenable(context: Context): Boolean {
        return prefs(context).getBoolean(KEY_ADVANCED_AUTO_REENABLE, false)
    }

    fun setAdvancedAutoReenable(context: Context, enabled: Boolean) {
        prefs(context).edit().putBoolean(KEY_ADVANCED_AUTO_REENABLE, enabled).apply()
    }

    fun isDnsVpnEnabled(context: Context): Boolean {
        return prefs(context).getBoolean(KEY_DNS_VPN_ENABLED, false)
    }

    fun setDnsVpnEnabled(context: Context, enabled: Boolean) {
        prefs(context).edit().putBoolean(KEY_DNS_VPN_ENABLED, enabled).apply()
    }

    // ─── Custom Video Diversion & YouTube 10-Min Continuous Kill ────────────

    fun getCustomVideoSource(context: Context): String {
        return prefs(context).getString(KEY_CUSTOM_VIDEO_SOURCE, "") ?: ""
    }

    fun getCustomVideoLabel(context: Context): String {
        return prefs(context).getString(KEY_CUSTOM_VIDEO_LABEL, "") ?: ""
    }

    fun setCustomVideoSource(context: Context, source: String, label: String = "") {
        val cleanSource = source.trim()
        val cleanLabel = label.trim().ifEmpty { cleanSource }
        prefs(context).edit()
            .putString(KEY_CUSTOM_VIDEO_SOURCE, cleanSource)
            .putString(KEY_CUSTOM_VIDEO_LABEL, cleanLabel)
            .apply()
    }

    fun isYoutubeAutoKillEnabled(context: Context): Boolean {
        return prefs(context).getBoolean(KEY_YT_AUTO_KILL_ENABLED, true)
    }

    fun setYoutubeAutoKillEnabled(context: Context, enabled: Boolean) {
        prefs(context).edit().putBoolean(KEY_YT_AUTO_KILL_ENABLED, enabled).apply()
    }

    fun getYoutubeAutoKillMinutes(context: Context): Int {
        return prefs(context).getInt(KEY_YT_AUTO_KILL_MINUTES, 10).coerceIn(1, 120)
    }
}
