package com.hasif.fdserver.fdserver.siteguard

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class DomainMatcherTest {

    @Test
    fun normalizeHost_stripsSchemeWwwPortPathAndLowercases() {
        assertEquals(
            "example.com",
            DomainMatcher.normalizeHost("HTTPS://WWW.Example.COM:8080/watch?v=123#t=5")
        )
        assertEquals(
            "old.reddit.com",
            DomainMatcher.normalizeHost("http://old.reddit.com./r/all")
        )
        assertEquals(
            "news.ycombinator.com",
            DomainMatcher.normalizeHost("news.ycombinator.com")
        )
    }

    @Test
    fun normalizeHost_rejectsInternalSchemesAndSearchQueries() {
        assertNull(DomainMatcher.normalizeHost(""))
        assertNull(DomainMatcher.normalizeHost("opera://settings"))
        assertNull(DomainMatcher.normalizeHost("about:blank"))
        assertNull(DomainMatcher.normalizeHost("search query with spaces"))
        assertNull(DomainMatcher.normalizeHost("localhost"))
    }

    @Test
    fun isBlocked_matchesExactSubdomainAndWildcard() {
        val blocklist = listOf("reddit.com", "*.example.com", "m.tiktok.com")

        assertTrue(DomainMatcher.isBlocked("reddit.com", blocklist))
        assertTrue(DomainMatcher.isBlocked("https://www.reddit.com/r/android", blocklist))
        assertTrue(DomainMatcher.isBlocked("old.reddit.com", blocklist))
        assertTrue(DomainMatcher.isBlocked("example.com", blocklist))
        assertTrue(DomainMatcher.isBlocked("sub.deep.example.com", blocklist))
        assertTrue(DomainMatcher.isBlocked("m.tiktok.com", blocklist))
    }

    @Test
    fun isBlocked_doesNotMatchLookalikeSuffixes() {
        val blocklist = listOf("reddit.com", "*.example.com", "m.tiktok.com")

        assertFalse(DomainMatcher.isBlocked("notreddit.com", blocklist))
        assertFalse(DomainMatcher.isBlocked("fakeexample.com", blocklist))
        assertFalse(DomainMatcher.isBlocked("tiktok.com", blocklist))
    }

    @Test
    fun extractDomainFromText_handlesFallbackAddressBarText() {
        assertEquals(
            "youtube.com",
            DomainMatcher.extractDomainFromText("m.youtube.com/shorts/abc")?.removePrefix("m.")
        )
        assertEquals(
            "reddit.com",
            DomainMatcher.extractDomainFromText("https://www.reddit.com/r/programming")
        )
        assertNull(DomainMatcher.extractDomainFromText("Search or enter address"))
    }
}
