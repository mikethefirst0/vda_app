package org.vdacompanion.vda_app

import android.Manifest
import android.app.AlarmManager
import android.app.Application
import android.app.Notification
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowAlarmManager

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35])
class MeetingReminderTest {
    private lateinit var app: Application
    private lateinit var nm: NotificationManager
    private lateinit var am: AlarmManager
    private val id = "meetingplan:42"

    @Before
    fun setUp() {
        app = RuntimeEnvironment.getApplication()
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        nm = app.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        am = app.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        shadowOf(nm).setNotificationsEnabled(true)
        prefs().edit().clear().commit()
    }

    private fun prefs() = app.getSharedPreferences("opora_meetings", Context.MODE_PRIVATE)

    private fun alarmCodes(): List<Int> =
        shadowOf(am).scheduledAlarms.map { a: ShadowAlarmManager.ScheduledAlarm ->
            shadowOf(a.operation).requestCode
        }

    @Test
    fun configureStoresEntryAndSchedulesAlarm() {
        MeetingReminder.configure(app, id, 3, 19 * 60, 30, "Вечерняя группа")
        val raw = prefs().getString(id, null)
        assertNotNull(raw)
        val stored = JSONObject(raw!!)
        assertEquals(3, stored.getInt("day"))
        assertEquals(19 * 60, stored.getInt("minute"))
        assertEquals(30, stored.getInt("lead"))
        assertEquals("Вечерняя группа", stored.getString("title"))
        assertEquals(listOf(id.hashCode()), alarmCodes())
        assertTrue(shadowOf(am).scheduledAlarms.single().triggerAtTime > System.currentTimeMillis())
    }

    @Test
    fun negativeLeadCancelsExistingEntry() {
        MeetingReminder.configure(app, id, 3, 19 * 60, 30, "Вечерняя группа")
        MeetingReminder.configure(app, id, 3, 19 * 60, -1, "Вечерняя группа")
        assertNull(prefs().getString(id, null))
        assertTrue(alarmCodes().isEmpty())
    }

    @Test
    fun cancelRemovesEntryAlarmAndNotification() {
        MeetingReminder.configure(app, id, 1, 10 * 60, 30, "Утренняя группа")
        MeetingReminder().onReceive(app, alarmIntent(id))
        assertNotNull(shadowOf(nm).getNotification("meeting:$id", 500))
        MeetingReminder.cancel(app, id)
        assertNull(prefs().getString(id, null))
        assertTrue(alarmCodes().isEmpty())
        assertNull(shadowOf(nm).getNotification("meeting:$id", 500))
    }

    @Test
    fun onReceivePostsNotificationAndReschedules() {
        MeetingReminder.configure(app, id, 1, 10 * 60, 30, "Утренняя группа")
        MeetingReminder().onReceive(app, alarmIntent(id))
        val n = shadowOf(nm).getNotification("meeting:$id", 500)
        assertNotNull(n)
        assertEquals(
            "Скоро собрание",
            n.extras.getCharSequence(Notification.EXTRA_TITLE).toString(),
        )
        assertEquals(
            "Утренняя группа • 10:00",
            n.extras.getCharSequence(Notification.EXTRA_TEXT).toString(),
        )
        assertEquals(listOf(id.hashCode()), alarmCodes())
        assertNotNull(prefs().getString(id, null))
    }

    @Test
    fun onReceiveWithoutPermissionReschedulesWithoutNotify() {
        MeetingReminder.configure(app, id, 1, 10 * 60, 30, "Утренняя группа")
        shadowOf(nm).setNotificationsEnabled(false)
        MeetingReminder().onReceive(app, alarmIntent(id))
        assertNull(shadowOf(nm).getNotification("meeting:$id", 500))
        assertEquals(listOf(id.hashCode()), alarmCodes())
    }

    @Test
    fun onReceiveWithOtherActionRestoresWithoutNotification() {
        MeetingReminder.configure(app, id, 1, 10 * 60, 30, "Утренняя группа")
        MeetingReminder().onReceive(app, Intent(Intent.ACTION_BOOT_COMPLETED))
        assertNull(shadowOf(nm).getNotification("meeting:$id", 500))
        assertEquals(listOf(id.hashCode()), alarmCodes())
    }

    @Test
    fun onReceiveIgnoresUnknownId() {
        MeetingReminder().onReceive(app, alarmIntent("meetingplan:missing"))
        assertTrue(alarmCodes().isEmpty())
        assertNull(shadowOf(nm).getNotification("meeting:meetingplan:missing", 500))
    }

    @Test
    fun restoreReschedulesStoredEntries() {
        val other = "meetingplan:43"
        prefs().edit()
            .putString(id, """{"day":3,"minute":1140,"lead":30,"title":"Группа А"}""")
            .putString(other, """{"day":7,"minute":600,"lead":0,"title":"Группа Б"}""")
            .putString("meetingplan:broken", "not json")
            .commit()
        MeetingReminder.restore(app)
        assertEquals(setOf(id.hashCode(), other.hashCode()), alarmCodes().toSet())
    }

    @Test
    fun cancelAllRemovesEveryEntry() {
        val other = "meetingplan:43"
        MeetingReminder.configure(app, id, 1, 10 * 60, 30, "Утренняя группа")
        MeetingReminder.configure(app, other, 5, 19 * 60, 15, "Пятничная группа")
        MeetingReminder().onReceive(app, alarmIntent(id))
        MeetingReminder.cancelAll(app)
        assertTrue(prefs().all.isEmpty())
        assertTrue(alarmCodes().isEmpty())
        assertNull(shadowOf(nm).getNotification("meeting:$id", 500))
        assertFalse(prefs().contains(id))
    }

    private fun alarmIntent(recordId: String): Intent =
        Intent(app, MeetingReminder::class.java)
            .setAction("org.vdacompanion.vda_app.MEETING")
            .putExtra("id", recordId)
}
