package org.vdacompanion.vda_app

import android.Manifest
import android.app.Application
import android.app.Notification
import android.app.NotificationManager
import android.content.Context
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.android.controller.ServiceController
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowPowerManager

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35])
class TimerForegroundServiceTest {
    private lateinit var app: Application
    private lateinit var nm: NotificationManager
    private var controller: ServiceController<TimerForegroundService>? = null

    @Before
    fun setUp() {
        app = RuntimeEnvironment.getApplication()
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        nm = app.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        shadowOf(nm).setNotificationsEnabled(true)
        TimerNotifier.clear(app)
        ShadowPowerManager.clearWakeLocks()
        TimerForegroundService.stop(app)
        drainQueues()
    }

    @After
    fun tearDown() {
        controller?.destroy()
        controller = null
        TimerForegroundService.stop(app)
        ShadowPowerManager.clearWakeLocks()
    }

    private fun drainQueues() {
        while (shadowOf(app).nextStartedService != null) {
            // drain services started by companion setup
        }
        while (shadowOf(app).nextStoppedService != null) {
            // drain services stopped by companion setup
        }
    }

    private fun startService(speaker: Int = 2): ServiceController<TimerForegroundService> {
        assertTrue(TimerForegroundService.start(app, 65_000, 180_000, speaker))
        val intent = shadowOf(app).nextStartedService
        assertNotNull("start intent", intent)
        return Robolectric.buildService(TimerForegroundService::class.java, intent)
            .create()
            .startCommand(0, 1)
    }

    private fun Notification.title() =
        extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()

    private fun Notification.text() =
        extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()

    @Test
    fun startPostsOngoingStatusNotificationAsForeground() {
        controller = startService(speaker = 2)
        val shadow = shadowOf(controller!!.get())
        assertEquals(TimerNotifier.ONGOING_ID, shadow.lastForegroundNotificationId)
        val n = shadow.lastForegroundNotification
        assertNotNull("foreground notification", n)
        assertEquals("Таймер • высказывание 2", n.title())
        assertEquals("Осталось 01:05", n.text())
        assertTrue(n.flags and Notification.FLAG_ONGOING_EVENT != 0)
        assertEquals("timer_status", n.channelId)
        assertTrue(TimerForegroundService.running)
    }

    @Test
    fun startIntentTargetsService() {
        TimerForegroundService.start(app, 65_000, 180_000, 2)
        val intent = shadowOf(app).nextStartedService
        assertNotNull(intent)
        assertEquals(TimerForegroundService::class.java.name, intent!!.component?.className)
    }

    @Test
    fun wakeLockIsHeldWhileRunningAndReleasedOnDestroy() {
        controller = startService()
        val lock = ShadowPowerManager.getLatestWakeLock()
        assertNotNull("wake lock", lock)
        assertTrue(lock!!.isHeld)
        controller!!.destroy()
        controller = null
        assertFalse(lock.isHeld)
        assertFalse(TimerForegroundService.running)
    }

    @Test
    fun stopLeavesForegroundSynchronouslyWhileServiceIsAlive() {
        controller = startService()
        val shadow = shadowOf(controller!!.get())
        TimerForegroundService.stop(app)
        // The foreground state is left right away so the paused status
        // notification posted by Dart next is not cancelled by a later
        // onDestroy.
        assertTrue(shadow.isForegroundStopped)
        assertTrue(shadow.isStoppedBySelf)
        assertFalse(TimerForegroundService.running)
    }

    @Test
    fun stopBeforeServiceIsCreatedStopsItThroughContext() {
        TimerForegroundService.stop(app)
        val stopped = shadowOf(app).nextStoppedService
        assertNotNull("stop intent", stopped)
        assertEquals(TimerForegroundService::class.java.name, stopped!!.component?.className)
        assertFalse(TimerForegroundService.running)
    }

    @Test
    fun updateRefreshesNotificationWhileRunning() {
        controller = startService(speaker = 1)
        TimerForegroundService.update(app, 180_000, 180_000, 2)
        val n = shadowOf(nm).getNotification(TimerNotifier.ONGOING_ID)
        assertNotNull("status notification", n)
        assertEquals("Таймер • высказывание 2", n!!.title())
        assertEquals("Осталось 03:00", n.text())
    }

    @Test
    fun updateWithoutRunningServiceDoesNothing() {
        TimerForegroundService.update(app, 65_000, 180_000, 2)
        assertNull(shadowOf(nm).getNotification(TimerNotifier.ONGOING_ID))
    }

    @Test
    fun statusBuildsWithoutNotificationPermission() {
        shadowOf(app).denyPermissions(Manifest.permission.POST_NOTIFICATIONS)
        val n = TimerNotifier.status(app, 65_000, 180_000, true, 3)
        assertEquals("Таймер • высказывание 3", n.title())
        assertEquals("Осталось 01:05", n.text())
        TimerNotifier.show(app, 65_000, 180_000, true, 3)
        assertNull(shadowOf(nm).getNotification(TimerNotifier.ONGOING_ID))
    }
}
