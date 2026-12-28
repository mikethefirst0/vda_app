package org.vdacompanion.vda_app

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import java.util.Locale

object TimerNotifier {
    private const val CHANNEL_STATUS = "timer_status"
    private const val CHANNEL_ALERTS = "timer_alerts"
    internal const val ONGOING_ID = 410
    private const val ALERT_ID = 411

    private fun manager(c: Context) =
        c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    private fun ensureChannels(c: Context) {
        if (Build.VERSION.SDK_INT < 26) return
        val nm = manager(c)
        // createNotificationChannel does not rename an existing channel.
        if (nm.getNotificationChannel(CHANNEL_STATUS)?.name?.toString() != "Таймер") {
            nm.deleteNotificationChannel(CHANNEL_STATUS)
        }
        val status = NotificationChannel(
            CHANNEL_STATUS,
            "Таймер",
            NotificationManager.IMPORTANCE_LOW
        ).apply {
            setSound(null, null)
            enableVibration(false)
            setShowBadge(false)
        }
        val alerts = NotificationChannel(
            CHANNEL_ALERTS,
            "Сигнал таймера",
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            setSound(null, null)
            enableVibration(false)
        }
        nm.createNotificationChannel(status)
        nm.createNotificationChannel(alerts)
    }

    fun allowed(c: Context): Boolean {
        if (Build.VERSION.SDK_INT >= 33 &&
            c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) return false
        val nm = manager(c)
        return Build.VERSION.SDK_INT < 24 || nm.areNotificationsEnabled()
    }

    private fun openIntent(c: Context): PendingIntent = PendingIntent.getActivity(
        c,
        0,
        Intent(c, MainActivity::class.java).addFlags(
            Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        ),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
    )

    private fun builder(c: Context, channel: String): Notification.Builder =
        if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(c, channel)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(c)
        }

    private fun timeText(ms: Long): String {
        val seconds = ms.coerceAtLeast(0L) / 1000L
        return String.format(Locale.US, "%02d:%02d", seconds / 60, seconds % 60)
    }

    /**
     * Builds the silent ongoing status notification (id [ONGOING_ID]). It does
     * not check whether notifications may be posted: the foreground service
     * must pass a notification to `startForeground` even when the user has not
     * allowed notifications.
     */
    fun status(c: Context, remainingMs: Long, totalMs: Long, running: Boolean, speaker: Int): Notification {
        ensureChannels(c)
        val remaining = remainingMs.coerceIn(0L, totalMs.coerceAtLeast(1000L))
        val b = builder(c, CHANNEL_STATUS)
            .setSmallIcon(R.drawable.ic_reminder)
            .setContentTitle(
                if (running) "Таймер • высказывание $speaker"
                else "Таймер • пауза"
            )
            .setContentIntent(openIntent(c))
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_STOPWATCH)
        if (Build.VERSION.SDK_INT < 26) {
            @Suppress("DEPRECATION")
            b.setPriority(Notification.PRIORITY_LOW)
        }
        if (running) {
            b.setContentText("Осталось ${timeText(remaining)}")
                .setWhen(System.currentTimeMillis() + remaining)
                .setShowWhen(true)
                .setUsesChronometer(true)
            if (Build.VERSION.SDK_INT >= 24) b.setChronometerCountDown(true)
        } else {
            b.setContentText("Пауза • осталось ${timeText(remaining)}")
                .setShowWhen(false)
        }
        return b.build()
    }

    fun show(c: Context, remainingMs: Long, totalMs: Long, running: Boolean, speaker: Int) {
        if (!allowed(c)) return
        val nm = manager(c)
        nm.cancel(ALERT_ID)
        try {
            nm.notify(ONGOING_ID, status(c, remainingMs, totalMs, running, speaker))
        } catch (_: SecurityException) {
        }
    }

    fun finish(c: Context, speaker: Int) {
        val nm = manager(c)
        nm.cancel(ONGOING_ID)
        if (!allowed(c)) return
        ensureChannels(c)
        val b = builder(c, CHANNEL_ALERTS)
            .setSmallIcon(R.drawable.ic_reminder)
            .setContentTitle("Время вышло")
            .setContentText("Высказывание $speaker завершено")
            .setContentIntent(openIntent(c))
            .setAutoCancel(true)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_STOPWATCH)
        if (Build.VERSION.SDK_INT < 26) {
            @Suppress("DEPRECATION")
            b.setPriority(Notification.PRIORITY_HIGH)
        }
        try {
            nm.notify(ALERT_ID, b.build())
        } catch (_: SecurityException) {
        }
    }

    fun clear(c: Context) {
        val nm = manager(c)
        nm.cancel(ONGOING_ID)
        nm.cancel(ALERT_ID)
    }
}
