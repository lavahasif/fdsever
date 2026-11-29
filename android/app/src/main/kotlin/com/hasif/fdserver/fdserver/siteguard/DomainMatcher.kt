package com.hasif.fdserver.fdserver.siteguard

import java.util.Locale

/**
 * Pure-Kotlin domain normalization and blocklist matcher with zero Android framework
 * dependencies so it can be unit-tested directly on the JVM.
 */
object DomainMatcher {

    // Matches a plausible domain or URL token inside address-bar text (e.g. "m.youtube.com/watch?v=1").
    // Used ONLY by the fallback AccessibilityNodeInfo scan when Opera updates its view IDs.
    private val URL_CANDIDATE_REGEX = Regex(
        pattern = """(?i)(?:https?://)?(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,24}(?::\d{1,5})?(?:/[^\s]*)?"""
    )

    private val HOST_LABEL_REGEX = Regex("""^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$""")

    /**
     * Normalizes an arbitrary URL or host string into a bare lowercase hostname:
     * - Trims whitespace & lowercases
     * - Strips scheme (http://, https://, etc.)
     * - Strips userinfo (user:pass@)
     * - Strips path, query, and fragment
     * - Strips port (:8080)
     * - Strips trailing dot and leading "www."
     * Returns null if the input does not resolve to a valid domain hostname.
     */
    fun normalizeHost(raw: String): String? {
        var value = raw.trim().lowercase(Locale.US)
        if (value.isEmpty() || value.contains(' ') || value.contains('\n') || value.contains('\t')) {
            return null
        }

        // Strip scheme if present (e.g. "https://", "http://", "opera://")
        val schemeIdx = value.indexOf("://")
        if (schemeIdx >= 0) {
            val scheme = value.substring(0, schemeIdx)
            if (scheme != "http" && scheme != "https") {
                return null // Ignore internal schemes like opera://, about:, file://
            }
            value = value.substring(schemeIdx + 3)
        } else if (value.startsWith("about:") || value.startsWith("opera:") || value.startsWith("chrome:") || value.startsWith("javascript:")) {
            return null
        }

        // Strip path, query, fragment
        val cutIndex = value.indexOfAny(charArrayOf('/', '?', '#'))
        if (cutIndex >= 0) {
            value = value.substring(0, cutIndex)
        }

        // Strip userinfo if present (user:pass@host)
        val atIdx = value.lastIndexOf('@')
        if (atIdx >= 0) {
            value = value.substring(atIdx + 1)
        }

        // Strip port if present
        val colonIdx = value.lastIndexOf(':')
        if (colonIdx >= 0) {
            val portPart = value.substring(colonIdx + 1)
            if (portPart.all { it.isDigit() }) {
                value = value.substring(0, colonIdx)
            } else {
                return null
            }
        }

        // Strip trailing dot (FQDN form)
        value = value.trimEnd('.')

        // Strip leading www.
        if (value.startsWith("www.")) {
            value = value.removePrefix("www.")
        }

        if (!isValidHostname(value)) return null
        return value
    }

    /**
     * Normalizes a user-configured blocklist rule.
     * Supports wildcard prefix "*.example.com" as well as plain domains "example.com".
     */
    fun normalizeRule(raw: String): String? {
        val trimmed = raw.trim().lowercase(Locale.US)
        if (trimmed.isEmpty()) return null
        val isWildcard = trimmed.startsWith("*.")
        val baseInput = if (isWildcard) trimmed.removePrefix("*.") else trimmed
        val host = normalizeHost(baseInput) ?: return null
        return if (isWildcard) "*.$host" else host
    }

    /**
     * Checks whether [rawUrlOrHost] matches any entry in [blocklist].
     * Matching semantics:
     * - Plain entry `d`: matches exact `host == d` or any subdomain `host.endsWith(".$d")`.
     * - Wildcard entry `*.d`: matches `host == d` or any subdomain `host.endsWith(".$d")`.
     * Returns the matched normalized domain (without wildcard prefix) if blocked, else null.
     */
    fun findBlockedMatch(rawUrlOrHost: String, blocklist: Collection<String>): String? {
        val host = normalizeHost(rawUrlOrHost) ?: return null
        for (rawRule in blocklist) {
            val normalizedRule = normalizeRule(rawRule) ?: continue
            val targetDomain = normalizedRule.removePrefix("*.")
            if (host == targetDomain || host.endsWith(".$targetDomain")) {
                return targetDomain
            }
        }
        return null
    }

    /**
     * Convenience boolean wrapper around [findBlockedMatch].
     */
    fun isBlocked(rawUrlOrHost: String, blocklist: Collection<String>): Boolean {
        return findBlockedMatch(rawUrlOrHost, blocklist) != null
    }

    /**
     * Fallback extractor used when Opera's address bar view ID is not found.
     * Scans a node's text for the first token that looks like a domain/URL and normalizes it.
     */
    fun extractDomainFromText(text: CharSequence?): String? {
        if (text.isNullOrBlank()) return null
        val str = text.toString().trim()
        // Fast path: the entire text is a single URL or domain
        normalizeHost(str)?.let { return it }

        // Secondary path: extract a domain-like token from mixed text
        val match = URL_CANDIDATE_REGEX.find(str) ?: return null
        return normalizeHost(match.value)
    }

    private fun isValidHostname(host: String): Boolean {
        if (host.isEmpty() || host.length > 253) return false
        val labels = host.split('.')
        if (labels.size < 2) return false
        val tld = labels.last()
        if (tld.length < 2 || !tld.all { it in 'a'..'z' }) return false
        return labels.all { it.isNotEmpty() && it.length <= 63 && HOST_LABEL_REGEX.matches(it) }
    }
}
