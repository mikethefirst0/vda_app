package org.vdacompanion.vda_app

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone

/**
 * First reminder moment (epoch millis) for a weekly meeting.
 *
 * [day] is the ISO weekday (1 = Monday … 7 = Sunday), [minute] is minutes
 * since midnight and [lead] is how many minutes before the start the reminder
 * fires. A moment that is already past (or exactly now) rolls over by a week.
 */
internal fun nextMeetingReminderMillis(
    nowMillis: Long,
    day: Int,
    minute: Int,
    lead: Int,
    timeZone: TimeZone = TimeZone.getDefault(),
): Long {
    require(day in 1..7 && minute in 0..1439 && lead in 0..1439)
    val cal = Calendar.getInstance(timeZone).apply {
        timeInMillis = nowMillis
        set(Calendar.HOUR_OF_DAY, minute / 60)
        set(Calendar.MINUTE, minute % 60)
        set(Calendar.SECOND, 0)
        set(Calendar.MILLISECOND, 0)
        val targetDow = if (day == 7) Calendar.SUNDAY else day + 1
        val delta = (targetDow - get(Calendar.DAY_OF_WEEK) + 7) % 7
        add(Calendar.DATE, delta)
        add(Calendar.MINUTE, -lead)
        while (timeInMillis <= nowMillis) add(Calendar.DATE, 7)
    }
    return cal.timeInMillis
}

/**
 * Weekly meeting reminders. Plans live in the encrypted Flutter vault; this
 * receiver keeps only the scheduling copy (day, minute, lead, title) in
 * app-private preferences so alarms survive a reboot. The copy is not backed
 * up because `allowBackup` is disabled in the manifest.
 */
class MeetingReminder : BroadcastReceiver() {
    companion object {
        private const val CHANNEL = "meeting_reminders"
        private const val ACTION = "org.vdacompanion.vda_app.MEETING"
        private const val PREFS = "opora_meetings"
        private const val NOTIFICATION_ID = 500
        private const val TAG_PREFIX = "meeting:"

        private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        private fun manager(c: Context) = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        private fun alarmManager(c: Context) = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        private fun pendingIntent(c: Context, id: String): PendingIntent =
            PendingIntent.getBroadcast(
                c,
                id.hashCode(),
                Intent(c, MeetingReminder::class.java).setAction(ACTION).putExtra("id", id),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

        fun allowed(c: Context): Boolean {
            if (Build.VERSION.SDK_INT >= 33 &&
                c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
            ) return false
            val nm = manager(c)
            if (Build.VERSION.SDK_INT >= 24 && !nm.areNotificationsEnabled()) return false
            if (Build.VERSION.SDK_INT >= 26 &&
                nm.getNotificationChannel(CHANNEL)?.importance == NotificationManager.IMPORTANCE_NONE
            ) return false
            return true
        }

        fun configure(c: Context, id: String, day: Int, minute: Int, lead: Int, title: String) {
            if (lead < 0) {
                cancel(c, id)
                return
            }
            require(day in 1..7 && minute in 0..1439 && lead in 0..1439)
            val entry = JSONObject()
                .put("day", day)
                .put("minute", minute)
                .put("lead", lead)
                .put("title", title)
                .toString()
            prefs(c).edit().putString(id, entry).apply()
            val next = nextMeetingReminderMillis(System.currentTimeMillis(), day, minute, lead)
            alarmManager(c).setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next, pendingIntent(c, id))
        }

        fun cancel(c: Context, id: String) {
            alarmManager(c).cancel(pendingIntent(c, id))
            manager(c).cancel(TAG_PREFIX + id, NOTIFICATION_ID)
            prefs(c).edit().remove(id).apply()
        }

        fun cancelAll(c: Context) {
            for (id in prefs(c).all.keys.toList()) cancel(c, id)
        }

        fun restore(c: Context) {
            for ((id, raw) in prefs(c).all) {
                val json = parse(raw as? String) ?: continue
                val day = json.optInt("day", -1)
                val minute = json.optInt("minute", -1)
                val lead = json.optInt("lead", -1)
                val title = json.optString("title", "")
                if (day !in 1..7 || minute !in 0..1439 || lead !in 0..1439) continue
                configure(c, id, day, minute, lead, title)
            }
        }

        private fun parse(raw: String?): JSONObject? =
            try { if (raw == null) null else JSONObject(raw) } catch (_: Exception) { null }

        private fun timeLabel(minute: Int): String =
            String.format(Locale.ROOT, "%02d:%02d", minute / 60, minute % 60)
    }

    override fun onReceive(c: Context, intent: Intent) {
        if (intent.action != ACTION) {
            restore(c)
            return
        }
        val id = intent.getStringExtra("id") ?: return
        val json = parse(prefs(c).getString(id, null)) ?: return
        val day = json.optInt("day", -1)
        val minute = json.optInt("minute", -1)
        val lead = json.optInt("lead", -1)
        val title = json.optString("title", "")
        if (day !in 1..7 || minute !in 0..1439 || lead !in 0..1439) return
        // Schedule the next week before anything can fail below.
        configure(c, id, day, minute, lead, title)
        if (!allowed(c)) return
        val nm = manager(c)
        val open = PendingIntent.getActivity(
            c,
            id.hashCode(),
            Intent(c, MainActivity::class.java).addFlags(
                Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            ),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            val channel = NotificationChannel(CHANNEL, "Собрания", NotificationManager.IMPORTANCE_DEFAULT)
            channel.description = "Напоминания о ваших собраниях"
            nm.createNotificationChannel(channel)
            Notification.Builder(c, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(c)
        }
        val text = if (title.isBlank()) timeLabel(minute) else "$title • ${timeLabel(minute)}"
        val notification = builder.setSmallIcon(R.drawable.ic_reminder)
            .setContentTitle("Скоро собрание")
            .setContentText(text)
            .setCategory(Notification.CATEGORY_EVENT)
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            .setOnlyAlertOnce(true)
            .setAutoCancel(true)
            .setContentIntent(open)
            .build()
        try {
            nm.notify(TAG_PREFIX + id, NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
            return
        }
    }
}
