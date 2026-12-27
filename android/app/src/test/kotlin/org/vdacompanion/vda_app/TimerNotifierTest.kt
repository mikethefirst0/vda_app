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
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35])
class TimerNotifierTest {
    private lateinit var app: Application
    private lateinit var nm: NotificationManager

    @Before
    fun setUp() {
        app = RuntimeEnvironment.getApplication()
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        nm = app.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        shadowOf(nm).setNotificationsEnabled(true)
        TimerNotifier.clear(app)
    }

    private fun get(id: Int): Notification? = shadowOf(nm).getNotification(id)
    private fun Notification.title() = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()
    private fun Notification.text() = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()

    @Test
    fun showRunningStatus() {
        TimerNotifier.show(app, 65_000, 180_000, true, 2)
        val n = assertNotNullAndGet(410)
        assertEquals("Таймер • высказывание 2", n.title())
        assertEquals("Осталось 01:05", n.text())
        assertTrue(n.flags and Notification.FLAG_ONGOING_EVENT != 0)
        assertEquals("timer_status", n.channelId)
        val channel = nm.getNotificationChannel("timer_status")
        assertEquals("Таймер", channel.name.toString())
        assertEquals(NotificationManager.IMPORTANCE_LOW, channel.importance)
    }

    @Test
    fun showPausedStatus() {
        TimerNotifier.show(app, 65_000, 180_000, false, 2)
        val n = assertNotNullAndGet(410)
        assertEquals("Таймер • пауза", n.title())
        assertEquals("Пауза • осталось 01:05", n.text())
        assertTrue(n.flags and Notification.FLAG_ONGOING_EVENT != 0)
    }

    @Test
    fun finishPostsAlertAndClearsOngoing() {
        TimerNotifier.show(app, 65_000, 180_000, true, 2)
        TimerNotifier.finish(app, 2)
        assertNull(get(410))
        val n = assertNotNullAndGet(411)
        assertEquals("Время вышло", n.title())
        assertEquals("Высказывание 2 завершено", n.text())
        assertTrue(n.flags and Notification.FLAG_AUTO_CANCEL != 0)
        val channel = nm.getNotificationChannel("timer_alerts")
        assertEquals("Сигнал таймера", channel.name.toString())
        assertEquals(NotificationManager.IMPORTANCE_HIGH, channel.importance)
    }

    @Test
    fun clearCancelsBoth() {
        TimerNotifier.show(app, 65_000, 180_000, true, 2)
        TimerNotifier.finish(app, 2)
        TimerNotifier.clear(app)
        assertNull(get(410))
        assertNull(get(411))
    }

    private fun assertNotNullAndGet(id: Int): Notification {
        val n = get(id)
        assertNotNull("notification $id", n)
        return n!!
    }
}
