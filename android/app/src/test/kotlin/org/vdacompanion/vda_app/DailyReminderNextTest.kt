package org.vdacompanion.vda_app

import java.time.Instant
import java.util.TimeZone
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test

class DailyReminderNextTest {
    private val utc = TimeZone.getTimeZone("UTC")
    private fun at(s: String) = Instant.parse(s).toEpochMilli()

    @Test
    fun laterTodayStaysToday() {
        assertEquals(at("2026-12-27T10:00:00Z"), nextReminderMillis(at("2026-12-27T09:00:00Z"), 600, utc))
    }

    @Test
    fun exactBoundaryRollsToTomorrow() {
        assertEquals(at("2026-12-28T10:00:00Z"), nextReminderMillis(at("2026-12-27T10:00:00Z"), 600, utc))
    }

    @Test
    fun pastTodayRollsToTomorrow() {
        assertEquals(at("2026-12-28T10:00:00Z"), nextReminderMillis(at("2026-12-27T10:01:00Z"), 600, utc))
    }

    @Test
    fun midnightRollover() {
        assertEquals(at("2026-12-28T00:30:00Z"), nextReminderMillis(at("2026-12-27T23:30:00Z"), 30, utc))
    }

    @Test
    fun invalidMinutesAreRejected() {
        assertThrows(IllegalArgumentException::class.java) { nextReminderMillis(0, -1, utc) }
        assertThrows(IllegalArgumentException::class.java) { nextReminderMillis(0, 1440, utc) }
    }
}
