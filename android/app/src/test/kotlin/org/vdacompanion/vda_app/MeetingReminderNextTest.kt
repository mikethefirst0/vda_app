package org.vdacompanion.vda_app

import java.time.Instant
import java.util.TimeZone
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test

class MeetingReminderNextTest {
    private val utc = TimeZone.getTimeZone("UTC")
    private fun at(s: String) = Instant.parse(s).toEpochMilli()

    // 2026-12-28 is a Monday.
    @Test
    fun upcomingThisWeekUsesLeadBeforeStart() {
        assertEquals(
            at("2026-12-30T18:30:00Z"),
            nextMeetingReminderMillis(at("2026-12-28T09:00:00Z"), 3, 19 * 60, 30, utc),
        )
    }

    @Test
    fun laterTodayStaysToday() {
        assertEquals(
            at("2026-12-28T09:30:00Z"),
            nextMeetingReminderMillis(at("2026-12-28T09:00:00Z"), 1, 10 * 60, 30, utc),
        )
    }

    @Test
    fun zeroLeadLaterTodayStaysToday() {
        assertEquals(
            at("2026-12-28T10:00:00Z"),
            nextMeetingReminderMillis(at("2026-12-28T09:00:00Z"), 1, 10 * 60, 0, utc),
        )
    }

    @Test
    fun earlierTodayRollsToNextWeek() {
        assertEquals(
            at("2027-01-04T09:30:00Z"),
            nextMeetingReminderMillis(at("2026-12-28T10:00:00Z"), 1, 10 * 60, 30, utc),
        )
    }

    @Test
    fun exactBoundaryRollsToNextWeek() {
        assertEquals(
            at("2027-01-04T09:30:00Z"),
            nextMeetingReminderMillis(at("2026-12-28T09:30:00Z"), 1, 10 * 60, 30, utc),
        )
    }

    @Test
    fun leadCrossesMidnightIntoPreviousDay() {
        // Monday 00:15 meeting with a 30 minute lead reminds on Sunday 23:45.
        assertEquals(
            at("2026-12-27T23:45:00Z"),
            nextMeetingReminderMillis(at("2026-12-27T23:00:00Z"), 1, 15, 30, utc),
        )
    }

    @Test
    fun pastSundayReminderRollsToNextWeek() {
        assertEquals(
            at("2027-01-03T23:45:00Z"),
            nextMeetingReminderMillis(at("2026-12-27T23:50:00Z"), 1, 15, 30, utc),
        )
    }

    @Test
    fun sundayMapsToDaySeven() {
        assertEquals(
            at("2027-01-03T10:00:00Z"),
            nextMeetingReminderMillis(at("2026-12-28T10:00:00Z"), 7, 10 * 60, 0, utc),
        )
    }

    @Test
    fun invalidArgumentsAreRejected() {
        assertThrows(IllegalArgumentException::class.java) {
            nextMeetingReminderMillis(0, 0, 600, 30, utc)
        }
        assertThrows(IllegalArgumentException::class.java) {
            nextMeetingReminderMillis(0, 8, 600, 30, utc)
        }
        assertThrows(IllegalArgumentException::class.java) {
            nextMeetingReminderMillis(0, 1, 1440, 30, utc)
        }
        assertThrows(IllegalArgumentException::class.java) {
            nextMeetingReminderMillis(0, 1, 600, -1, utc)
        }
        assertThrows(IllegalArgumentException::class.java) {
            nextMeetingReminderMillis(0, 1, 600, 1440, utc)
        }
    }
}
