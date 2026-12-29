package org.vdacompanion.vda_app

import android.Manifest
import android.app.AlarmManager
import android.app.Application
import android.app.Notification
import android.app.NotificationManager
import android.content.Context
import org.junit.Before
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import android.content.Intent
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test
import org.robolectric.shadows.ShadowAlarmManager

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35])
class DailyReminderTest {
    private lateinit var app: Application
    private lateinit var nm: NotificationManager
    private lateinit var am: AlarmManager

    @Before
    fun setUp() {
        app = RuntimeEnvironment.getApplication()
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        nm = app.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        am = app.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        shadowOf(nm).setNotificationsEnabled(true)
        DailyReminder.configure(app, 0, -1)
        DailyReminder.configure(app, 1, -1)
        DailyReminder.configure(app, 2, -1)
    }

    private fun prefs() = app.getSharedPreferences("opora_times", Context.MODE_PRIVATE)
    private fun alarmSlots(): List<Int> =
        shadowOf(am).scheduledAlarms.map { a: ShadowAlarmManager.ScheduledAlarm ->
            shadowOf(a.operation).requestCode
        }.sorted() // scheduledAlarms is ordered by trigger time, which depends on the clock

    @Test
    fun configureStoresMinuteAndSchedulesAlarm() {
        DailyReminder.configure(app, 0, 600)
        assertEquals(600, prefs().getInt("slot0", -1))
        assertEquals(listOf(0), alarmSlots())
        val alarm = shadowOf(am).scheduledAlarms.single()
        assertTrue(alarm.triggerAtTime > System.currentTimeMillis())
    }

    @Test
    fun minusOneCancelsAlarmAndNotification() {
        DailyReminder.configure(app, 0, 600)
        DailyReminder.configure(app, 0, -1)
        assertEquals(-1, prefs().getInt("slot0", 0))
        assertTrue(alarmSlots().isEmpty())
        assertNull(shadowOf(nm).getNotification(320))
    }

    @Test
    fun configureSlotTwoStoresMinuteAndSchedulesAlarm() {
        DailyReminder.configure(app, 2, 1140)
        assertEquals(1140, prefs().getInt("slot2", -1))
        assertEquals(listOf(2), alarmSlots())
        val alarm = shadowOf(am).scheduledAlarms.single()
        assertTrue(alarm.triggerAtTime > System.currentTimeMillis())
    }

    @Test
    fun restoreReschedulesOnlyConfiguredSlots() {
        prefs().edit().putInt("slot0", 600).putInt("slot1", -1).commit()
        DailyReminder.restore(app)
        assertEquals(listOf(0), alarmSlots())
    }

    @Test
    fun restoreReschedulesEveningSummarySlot() {
        prefs().edit().putInt("slot0", 600).putInt("slot1", -1).putInt("slot2", 1140).commit()
        DailyReminder.restore(app)
        assertEquals(listOf(0, 2), alarmSlots())
    }

    @Test
    fun onReceivePostsReminderAndReschedules() {
        DailyReminder.configure(app, 0, 600)
        val intent = Intent(app, DailyReminder::class.java)
            .setAction("org.vdacompanion.vda_app.DAILY")
            .putExtra("slot", 0)
        DailyReminder().onReceive(app, intent)
        val n = shadowOf(nm).getNotification(320)
        assertNotNull(n)
        assertEquals("Время для себя", n.extras.getCharSequence(Notification.EXTRA_TITLE).toString())
        assertEquals(
            "Откройте приложение, когда будет удобно.",
            n.extras.getCharSequence(Notification.EXTRA_TEXT).toString(),
        )
        assertEquals(600, prefs().getInt("slot0", -1))
        assertEquals(listOf(0), alarmSlots())
    }

    @Test
    fun onReceiveWithOtherActionDoesNotNotify() {
        DailyReminder.configure(app, 0, 600)
        DailyReminder().onReceive(app, Intent(Intent.ACTION_BOOT_COMPLETED))
        assertNull(shadowOf(nm).getNotification(320))
        assertEquals(listOf(0), alarmSlots())
    }

    @Test
    fun onReceiveSlotTwoPostsReminderAndReschedules() {
        DailyReminder.configure(app, 2, 1140)
        val intent = Intent(app, DailyReminder::class.java)
            .setAction("org.vdacompanion.vda_app.DAILY")
            .putExtra("slot", 2)
        DailyReminder().onReceive(app, intent)
        val n = shadowOf(nm).getNotification(322)
        assertNotNull(n)
        assertEquals("Время для себя", n.extras.getCharSequence(Notification.EXTRA_TITLE).toString())
        assertEquals(
            "Откройте приложение, когда будет удобно.",
            n.extras.getCharSequence(Notification.EXTRA_TEXT).toString(),
        )
        assertEquals(1140, prefs().getInt("slot2", -1))
        assertEquals(listOf(2), alarmSlots())
    }

    @Test
    fun configureSlotThreeStoresMinuteAndSchedulesAlarm() {
        DailyReminder.configure(app, 3, 600)
        assertEquals(600, prefs().getInt("slot3", -1))
        assertEquals(listOf(3), alarmSlots())
        val alarm = shadowOf(am).scheduledAlarms.single()
        assertTrue(alarm.triggerAtTime > System.currentTimeMillis())
    }

    @Test
    fun configureRejectsUnknownSlots() {
        assertThrows(IllegalArgumentException::class.java) {
            DailyReminder.configure(app, 4, 600)
        }
        assertThrows(IllegalArgumentException::class.java) {
            DailyReminder.configure(app, -1, 600)
        }
        assertTrue(alarmSlots().isEmpty())
    }

    @Test
    fun onReceiveIgnoresUnknownSlot() {
        DailyReminder().onReceive(
            app,
            Intent(app, DailyReminder::class.java)
                .setAction("org.vdacompanion.vda_app.DAILY")
                .putExtra("slot", 4)
        )
        assertTrue(shadowOf(am).scheduledAlarms.isEmpty())
        assertNull(shadowOf(nm).getNotification(324))
    }
}
